import 'package:drift/drift.dart';
import 'package:habitos/core/database/app_database.dart';
import 'package:habitos/core/utilities/local_date.dart';
import 'package:habitos/models/habit_enums.dart';
import 'package:uuid/uuid.dart';

const int maxHabitNameLength = 100;

/// Thrown when a request breaks a HabitOS rule (as opposed to a raw database
/// error). The message is safe to show to the user after UI-level wording.
class HabitRepositoryException implements Exception {
  const HabitRepositoryException(this.message);

  final String message;

  @override
  String toString() => 'HabitRepositoryException: $message';
}

/// Everything needed to create a habit. The repository supplies the id and
/// timestamps.
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.habitType,
    required this.startDate,
    this.trackingType = TrackingType.manual,
    this.completionRule,
    this.description,
    this.icon,
    this.color,
    this.unit,
    this.minimumTarget,
    this.standardTarget,
    this.extendedTarget,
    this.cue,
    this.preferredTime,
    this.sortOrder = 0,
  });

  final String name;
  final HabitType habitType;

  /// First local day the habit counts, `YYYY-MM-DD`.
  final String startDate;
  final TrackingType trackingType;

  /// Defaults to manual confirmation for manual habits, otherwise the
  /// standard target.
  final CompletionRule? completionRule;
  final String? description;
  final String? icon;
  final String? color;
  final String? unit;
  final double? minimumTarget;
  final double? standardTarget;
  final double? extendedTarget;
  final String? cue;
  final String? preferredTime;
  final int sortOrder;
}

/// A schedule definition, without ids or dates.
class ScheduleDraft {
  const ScheduleDraft.daily()
      : frequencyType = FrequencyType.daily,
        weekdaysMask = null,
        targetPerWeek = null,
        intervalDays = null;

  const ScheduleDraft.selectedWeekdays(int mask)
      : frequencyType = FrequencyType.selectedWeekdays,
        weekdaysMask = mask,
        targetPerWeek = null,
        intervalDays = null;

  const ScheduleDraft.weeklyTarget(int timesPerWeek)
      : frequencyType = FrequencyType.weeklyTarget,
        weekdaysMask = null,
        targetPerWeek = timesPerWeek,
        intervalDays = null;

  const ScheduleDraft.interval(int days)
      : frequencyType = FrequencyType.interval,
        weekdaysMask = null,
        targetPerWeek = null,
        intervalDays = days;

  final FrequencyType frequencyType;
  final int? weekdaysMask;
  final int? targetPerWeek;
  final int? intervalDays;
}

/// Reads and writes habits, their schedules and their logs.
///
/// Rules enforced here (the database cannot express them):
/// - Only build habits have schedules and logs.
/// - Schedules never overlap: adding one closes the previous one the day
///   before, in the same transaction.
/// - A manual-tracking habit has at most one log per day.
/// All related writes run in a single transaction.
class HabitRepository {
  HabitRepository(
    this._db, {
    DateTime Function()? clock,
    String Function()? idGenerator,
  })  : _clock = clock ?? DateTime.now,
        _newId = idGenerator ?? (() => const Uuid().v4());

  final AppDatabase _db;
  final DateTime Function() _clock;
  final String Function() _newId;

  DateTime _now() => _clock().toUtc();

  // ---------------------------------------------------------------- habits

  /// Creates a habit and, for build habits, its first schedule (daily unless
  /// [schedule] says otherwise). Returns the new habit id.
  Future<String> createHabit(
    HabitDraft draft, {
    ScheduleDraft? schedule,
  }) async {
    final name = draft.name.trim();
    if (name.isEmpty) {
      throw const HabitRepositoryException('A habit needs a name.');
    }
    if (name.length > maxHabitNameLength) {
      throw const HabitRepositoryException(
        'A habit name can be at most $maxHabitNameLength characters.',
      );
    }
    parseLocalDate(draft.startDate); // Throws FormatException if invalid.
    if (draft.habitType == HabitType.quit && schedule != null) {
      throw const HabitRepositoryException(
        'Quit habits are tracked continuously and have no schedule.',
      );
    }

    final id = _newId();
    final now = _now();
    final rule = draft.completionRule ??
        (draft.trackingType == TrackingType.manual
            ? CompletionRule.manualConfirmation
            : CompletionRule.standardTarget);

    await _db.transaction(() async {
      await _db.into(_db.habits).insert(
            HabitsCompanion.insert(
              id: id,
              name: name,
              habitType: draft.habitType,
              trackingType: draft.trackingType,
              completionRule: rule,
              startDate: draft.startDate,
              createdAt: now,
              updatedAt: now,
              description: Value(draft.description),
              icon: Value(draft.icon),
              color: Value(draft.color),
              unit: Value(draft.unit),
              minimumTarget: Value(draft.minimumTarget),
              standardTarget: Value(draft.standardTarget),
              extendedTarget: Value(draft.extendedTarget),
              cue: Value(draft.cue),
              preferredTime: Value(draft.preferredTime),
              sortOrder: Value(draft.sortOrder),
            ),
          );
      if (draft.habitType == HabitType.build) {
        await _insertSchedule(
          habitId: id,
          draft: schedule ?? const ScheduleDraft.daily(),
          startDate: draft.startDate,
          now: now,
        );
      }
    });
    return id;
  }

  /// Active (non-archived) habits in display order.
  Stream<List<Habit>> watchActiveHabits() {
    final query = _db.select(_db.habits)
      ..where((h) => h.archivedAt.isNull())
      ..orderBy([
        (h) => OrderingTerm.asc(h.sortOrder),
        (h) => OrderingTerm.asc(h.createdAt),
      ]);
    return query.watch();
  }

  Future<Habit?> getHabit(String habitId) {
    final query = _db.select(_db.habits)..where((h) => h.id.equals(habitId));
    return query.getSingleOrNull();
  }

  /// Hides a habit but keeps all of its history.
  Future<void> archiveHabit(String habitId) => _setArchivedAt(habitId, _now());

  Future<void> unarchiveHabit(String habitId) => _setArchivedAt(habitId, null);

  Future<void> _setArchivedAt(String habitId, DateTime? archivedAt) async {
    await (_db.update(_db.habits)..where((h) => h.id.equals(habitId))).write(
      HabitsCompanion(
        archivedAt: Value(archivedAt),
        updatedAt: Value(_now()),
      ),
    );
  }

  /// Permanently deletes a habit and, through cascading foreign keys, all of
  /// its schedules and logs. Returns false if the habit did not exist.
  Future<bool> deleteHabit(String habitId) async {
    final deleted =
        await (_db.delete(_db.habits)..where((h) => h.id.equals(habitId))).go();
    return deleted > 0;
  }

  // ------------------------------------------------------------- schedules

  /// Makes [draft] the habit's schedule from [effectiveFrom] onwards.
  ///
  /// The schedule in force before it is closed on the previous day, so days
  /// before [effectiveFrom] keep being judged by the old schedule. Changing
  /// the schedule twice on the same day edits that day's schedule in place.
  Future<void> changeSchedule(
    String habitId,
    ScheduleDraft draft, {
    required String effectiveFrom,
  }) async {
    parseLocalDate(effectiveFrom);
    await _db.transaction(() async {
      final habit = await _requireBuildHabit(habitId);
      if (effectiveFrom.compareTo(habit.startDate) < 0) {
        throw const HabitRepositoryException(
          'A schedule cannot start before the habit does.',
        );
      }

      final latestQuery = _db.select(_db.habitSchedules)
        ..where((s) => s.habitId.equals(habitId))
        ..orderBy([(s) => OrderingTerm.desc(s.startDate)])
        ..limit(1);
      final latest = await latestQuery.getSingleOrNull();
      final now = _now();

      if (latest != null && effectiveFrom.compareTo(latest.startDate) < 0) {
        throw const HabitRepositoryException(
          'A new schedule cannot start before the current one.',
        );
      }

      if (latest != null && latest.startDate == effectiveFrom) {
        await (_db.update(_db.habitSchedules)
              ..where((s) => s.id.equals(latest.id)))
            .write(
          HabitSchedulesCompanion(
            frequencyType: Value(draft.frequencyType),
            weekdaysMask: Value(draft.weekdaysMask),
            targetPerWeek: Value(draft.targetPerWeek),
            intervalDays: Value(draft.intervalDays),
            updatedAt: Value(now),
          ),
        );
        return;
      }

      if (latest != null) {
        final end = latest.endDate;
        if (end == null || end.compareTo(effectiveFrom) >= 0) {
          await (_db.update(_db.habitSchedules)
                ..where((s) => s.id.equals(latest.id)))
              .write(
            HabitSchedulesCompanion(
              endDate: Value(addDaysToLocalDate(effectiveFrom, -1)),
              updatedAt: Value(now),
            ),
          );
        }
      }
      await _insertSchedule(
        habitId: habitId,
        draft: draft,
        startDate: effectiveFrom,
        now: now,
      );
    });
  }

  /// The schedule in force for [habitId] on [localDate], or null if the habit
  /// had not started yet or had no schedule that day.
  Future<HabitSchedule?> scheduleOn(String habitId, String localDate) {
    final query = _db.select(_db.habitSchedules)
      ..where(
        (s) =>
            s.habitId.equals(habitId) &
            s.startDate.isSmallerOrEqualValue(localDate) &
            (s.endDate.isNull() | s.endDate.isBiggerOrEqualValue(localDate)),
      )
      ..orderBy([(s) => OrderingTerm.desc(s.startDate)])
      ..limit(1);
    return query.getSingleOrNull();
  }

  Future<void> _insertSchedule({
    required String habitId,
    required ScheduleDraft draft,
    required String startDate,
    required DateTime now,
  }) async {
    await _db.into(_db.habitSchedules).insert(
          HabitSchedulesCompanion.insert(
            id: _newId(),
            habitId: habitId,
            frequencyType: draft.frequencyType,
            startDate: startDate,
            createdAt: now,
            updatedAt: now,
            weekdaysMask: Value(draft.weekdaysMask),
            targetPerWeek: Value(draft.targetPerWeek),
            intervalDays: Value(draft.intervalDays),
          ),
        );
  }

  // ------------------------------------------------------------------ logs

  /// Records activity for [habitId] on [localDate]. Returns the new log id.
  ///
  /// Manual-tracking habits allow only one log per day; other tracking types
  /// allow several (for example a habit completed in parts).
  Future<String> addLog({
    required String habitId,
    required String localDate,
    required LogStatus status,
    required LogSource source,
    double? actualValue,
    double? targetValue,
    String? unit,
    CompletionLevel? level,
    String? notes,
  }) async {
    parseLocalDate(localDate);
    final id = _newId();
    await _db.transaction(() async {
      final habit = await _requireBuildHabit(habitId);
      if (habit.trackingType == TrackingType.manual) {
        final existing = await logsOn(habitId, localDate);
        if (existing.isNotEmpty) {
          throw const HabitRepositoryException(
            'This habit already has a log for that day.',
          );
        }
      }
      final now = _now();
      await _db.into(_db.habitLogs).insert(
            HabitLogsCompanion.insert(
              id: id,
              habitId: habitId,
              localDate: localDate,
              status: status,
              source: source,
              createdAt: now,
              updatedAt: now,
              actualValue: Value(actualValue),
              targetValue: Value(targetValue),
              unit: Value(unit),
              level: Value(level),
              notes: Value(notes),
            ),
          );
    });
    return id;
  }

  Future<List<HabitLog>> logsOn(String habitId, String localDate) {
    final query = _db.select(_db.habitLogs)
      ..where((l) => l.habitId.equals(habitId) & l.localDate.equals(localDate))
      ..orderBy([(l) => OrderingTerm.asc(l.createdAt)]);
    return query.get();
  }

  Future<bool> deleteLog(String logId) async {
    final deleted =
        await (_db.delete(_db.habitLogs)..where((l) => l.id.equals(logId)))
            .go();
    return deleted > 0;
  }

  // --------------------------------------------------------------- helpers

  Future<Habit> _requireBuildHabit(String habitId) async {
    final habit = await getHabit(habitId);
    if (habit == null) {
      throw HabitRepositoryException('Habit $habitId does not exist.');
    }
    if (habit.habitType != HabitType.build) {
      throw const HabitRepositoryException(
        'Only build habits have schedules and logs.',
      );
    }
    return habit;
  }
}
