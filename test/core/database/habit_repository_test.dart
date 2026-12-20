import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/core/database/app_database.dart';
import 'package:habitos/core/utilities/weekday_mask.dart';
import 'package:habitos/features/habits/data/habit_repository.dart';
import 'package:habitos/models/habit_enums.dart';

void main() {
  late AppDatabase db;
  late HabitRepository repo;
  final fixedNow = DateTime.utc(2026, 12, 19, 10, 0, 0, 123);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = HabitRepository(db, clock: () => fixedNow);
  });

  tearDown(() async {
    await db.close();
  });

  HabitDraft build({
    String name = 'Read',
    TrackingType tracking = TrackingType.manual,
    HabitType type = HabitType.build,
    String startDate = '2026-12-01',
    double? min,
    double? standard,
    double? extended,
  }) {
    return HabitDraft(
      name: name,
      habitType: type,
      trackingType: tracking,
      startDate: startDate,
      minimumTarget: min,
      standardTarget: standard,
      extendedTarget: extended,
    );
  }

  group('database setup', () {
    test('foreign key enforcement is switched on', () async {
      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(row.read<int>('foreign_keys'), 1);
    });

    test('rejects a log that points at a missing habit', () async {
      await expectLater(
        db.into(db.habitLogs).insert(
              HabitLogsCompanion.insert(
                id: 'log-1',
                habitId: 'missing',
                localDate: '2026-12-19',
                status: LogStatus.completed,
                source: LogSource.manual,
                createdAt: fixedNow,
                updatedAt: fixedNow,
              ),
            ),
        throwsA(anything),
      );
    });

    test('timestamps keep UTC millisecond precision', () async {
      final id = await repo.createHabit(build());
      final habit = await repo.getHabit(id);
      expect(habit!.createdAt, fixedNow);
      expect(habit.createdAt.isUtc, isTrue);
      expect(habit.createdAt.millisecond, 123);
    });
  });

  group('CHECK constraints stay in sync with the enums', () {
    test('every enum value can be stored', () async {
      for (final tracking in TrackingType.values) {
        await repo.createHabit(build(name: 'T-${tracking.name}', tracking: tracking));
      }
      for (final rule in CompletionRule.values) {
        await repo.createHabit(
          HabitDraft(
            name: 'R-${rule.name}',
            habitType: HabitType.build,
            startDate: '2026-12-01',
            completionRule: rule,
          ),
        );
      }
      await repo.createHabit(build(name: 'Q', type: HabitType.quit));

      final schedules = <ScheduleDraft>[
        const ScheduleDraft.daily(),
        const ScheduleDraft.selectedWeekdays(21),
        const ScheduleDraft.weeklyTarget(3),
        const ScheduleDraft.interval(2),
      ];
      for (final schedule in schedules) {
        await repo.createHabit(
          build(name: 'S-${schedule.frequencyType.name}'),
          schedule: schedule,
        );
      }

      final habitId = await repo.createHabit(
        build(name: 'Logs', tracking: TrackingType.quantity),
      );
      var day = 1;
      for (final status in LogStatus.values) {
        for (final source in LogSource.values) {
          await repo.addLog(
            habitId: habitId,
            localDate: '2026-12-${(day++).toString().padLeft(2, '0')}',
            status: status,
            source: source,
          );
        }
      }
      for (final level in CompletionLevel.values) {
        await repo.addLog(
          habitId: habitId,
          localDate: '2026-12-20',
          status: LogStatus.completed,
          source: LogSource.manual,
          level: level,
        );
      }
    });

    test('rejects an unknown status written with raw SQL', () async {
      final id = await repo.createHabit(build());
      await expectLater(
        db.customStatement(
          "INSERT INTO habit_logs (id, habit_id, local_date, status, source, created_at, updated_at) "
          "VALUES ('l1', ?, '2026-12-19', 'bogus', 'manual', 0, 0)",
          [id],
        ),
        throwsA(anything),
      );
    });

    test('rejects targets that are out of order', () async {
      await expectLater(
        repo.createHabit(
          build(tracking: TrackingType.quantity, min: 10, standard: 5),
        ),
        throwsA(anything),
      );
    });
  });

  group('createHabit', () {
    test('build habit gets a daily schedule starting on its start date',
        () async {
      final id = await repo.createHabit(build());
      final schedule = await repo.scheduleOn(id, '2026-12-01');
      expect(schedule, isNotNull);
      expect(schedule!.frequencyType, FrequencyType.daily);
      expect(schedule.endDate, isNull);
    });

    test('quit habit gets no schedule and cannot be given one', () async {
      final id = await repo.createHabit(build(type: HabitType.quit));
      expect(await db.select(db.habitSchedules).get(), isEmpty);
      expect(await repo.getHabit(id), isNotNull);
      await expectLater(
        repo.createHabit(
          build(type: HabitType.quit),
          schedule: const ScheduleDraft.daily(),
        ),
        throwsA(isA<HabitRepositoryException>()),
      );
    });

    test('rejects blank names and impossible start dates', () async {
      await expectLater(
        repo.createHabit(build(name: '   ')),
        throwsA(isA<HabitRepositoryException>()),
      );
      await expectLater(
        repo.createHabit(build(startDate: '2026-02-30')),
        throwsFormatException,
      );
    });

    test('rolls back the habit when its schedule is invalid', () async {
      await expectLater(
        repo.createHabit(
          build(),
          schedule: const ScheduleDraft.selectedWeekdays(0),
        ),
        throwsA(anything),
      );
      expect(await db.select(db.habits).get(), isEmpty);
    });

    test('manual habits default to manual confirmation', () async {
      final id = await repo.createHabit(build());
      expect(
        (await repo.getHabit(id))!.completionRule,
        CompletionRule.manualConfirmation,
      );
    });
  });

  group('changeSchedule', () {
    late String habitId;

    setUp(() async {
      habitId = await repo.createHabit(build());
      await repo.changeSchedule(
        habitId,
        ScheduleDraft.selectedWeekdays(maskFromWeekdays([1, 3, 5])),
        effectiveFrom: '2026-12-15',
      );
    });

    test('closes the old schedule the day before the new one starts',
        () async {
      final before = await repo.scheduleOn(habitId, '2026-12-14');
      final onDay = await repo.scheduleOn(habitId, '2026-12-15');
      final later = await repo.scheduleOn(habitId, '2026-12-30');

      expect(before!.frequencyType, FrequencyType.daily);
      expect(before.endDate, '2026-12-14');
      expect(onDay!.frequencyType, FrequencyType.selectedWeekdays);
      expect(later!.id, onDay.id);
      expect(await db.select(db.habitSchedules).get(), hasLength(2));
    });

    test('has no schedule before the habit started', () async {
      expect(await repo.scheduleOn(habitId, '2026-11-30'), isNull);
    });

    test('changing twice on the same day edits in place', () async {
      await repo.changeSchedule(
        habitId,
        const ScheduleDraft.weeklyTarget(3),
        effectiveFrom: '2026-12-15',
      );
      expect(await db.select(db.habitSchedules).get(), hasLength(2));
      final current = await repo.scheduleOn(habitId, '2026-12-15');
      expect(current!.frequencyType, FrequencyType.weeklyTarget);
      expect(current.targetPerWeek, 3);
    });

    test('refuses to start before the current schedule', () async {
      await expectLater(
        repo.changeSchedule(
          habitId,
          const ScheduleDraft.daily(),
          effectiveFrom: '2026-12-10',
        ),
        throwsA(isA<HabitRepositoryException>()),
      );
    });
  });

  group('logs', () {
    test('manual habits allow one log per day', () async {
      final id = await repo.createHabit(build());
      await repo.addLog(
        habitId: id,
        localDate: '2026-12-19',
        status: LogStatus.completed,
        source: LogSource.manual,
      );
      await expectLater(
        repo.addLog(
          habitId: id,
          localDate: '2026-12-19',
          status: LogStatus.completed,
          source: LogSource.manual,
        ),
        throwsA(isA<HabitRepositoryException>()),
      );
      await repo.addLog(
        habitId: id,
        localDate: '2026-12-20',
        status: LogStatus.completed,
        source: LogSource.manual,
      );
      expect(await repo.logsOn(id, '2026-12-19'), hasLength(1));
    });

    test('quantity habits allow several logs per day', () async {
      final id = await repo.createHabit(build(tracking: TrackingType.quantity));
      for (var i = 0; i < 2; i++) {
        await repo.addLog(
          habitId: id,
          localDate: '2026-12-19',
          status: LogStatus.partial,
          source: LogSource.manual,
          actualValue: 2,
        );
      }
      expect(await repo.logsOn(id, '2026-12-19'), hasLength(2));
    });

    test('quit habits cannot have logs', () async {
      final id = await repo.createHabit(build(type: HabitType.quit));
      await expectLater(
        repo.addLog(
          habitId: id,
          localDate: '2026-12-19',
          status: LogStatus.completed,
          source: LogSource.manual,
        ),
        throwsA(isA<HabitRepositoryException>()),
      );
    });

    test('deleteLog removes only that log', () async {
      final id = await repo.createHabit(build(tracking: TrackingType.quantity));
      final first = await repo.addLog(
        habitId: id,
        localDate: '2026-12-19',
        status: LogStatus.partial,
        source: LogSource.manual,
      );
      await repo.addLog(
        habitId: id,
        localDate: '2026-12-19',
        status: LogStatus.partial,
        source: LogSource.manual,
      );
      expect(await repo.deleteLog(first), isTrue);
      expect(await repo.logsOn(id, '2026-12-19'), hasLength(1));
    });
  });

  group('archive and delete', () {
    test('archiving hides the habit but keeps its history', () async {
      final id = await repo.createHabit(build());
      await repo.addLog(
        habitId: id,
        localDate: '2026-12-19',
        status: LogStatus.completed,
        source: LogSource.manual,
      );
      await repo.archiveHabit(id);

      expect(await repo.watchActiveHabits().first, isEmpty);
      expect((await repo.getHabit(id))!.archivedAt, isNotNull);
      expect(await repo.logsOn(id, '2026-12-19'), hasLength(1));

      await repo.unarchiveHabit(id);
      expect(await repo.watchActiveHabits().first, hasLength(1));
    });

    test('deleting a habit removes its schedules and logs', () async {
      final id = await repo.createHabit(build());
      await repo.addLog(
        habitId: id,
        localDate: '2026-12-19',
        status: LogStatus.completed,
        source: LogSource.manual,
      );
      expect(await repo.deleteHabit(id), isTrue);

      expect(await db.select(db.habits).get(), isEmpty);
      expect(await db.select(db.habitSchedules).get(), isEmpty);
      expect(await db.select(db.habitLogs).get(), isEmpty);
      expect(await repo.deleteHabit(id), isFalse);
    });
  });
}
