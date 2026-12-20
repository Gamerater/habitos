import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:habitos/core/database/converters.dart';
import 'package:habitos/core/database/tables/app_settings_table.dart';
import 'package:habitos/core/database/tables/habit_logs_table.dart';
import 'package:habitos/core/database/tables/habit_schedules_table.dart';
import 'package:habitos/core/database/tables/habits_table.dart';
import 'package:habitos/models/habit_enums.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Habits, HabitSchedules, HabitLogs, AppSettings])
class AppDatabase extends _$AppDatabase {
  /// Tests pass `NativeDatabase.memory()`; the app uses [AppDatabase.open].
  AppDatabase(super.executor);

  /// Opens the on-device database in the app's private support directory.
  factory AppDatabase.open() => AppDatabase(
        driftDatabase(
          name: 'habitos',
          native: DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
          ),
        ),
      );

  /// Schema history (see docs/DATABASE_SCHEMA.md):
  /// 1 = habits, habit_schedules, habit_logs
  /// 2 = app_settings
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) => m.createAll(),
        onUpgrade: (Migrator m, int from, int to) async {
          // v1 -> v2: add app_settings. This only adds a table, so using the
          // current table definition is safe. The first migration that changes
          // an EXISTING table must switch to drift_dev's generated
          // stepByStep() helper instead (see TD-011).
          if (from < 2) {
            await m.createTable(appSettings);
          }
        },
        beforeOpen: (details) async {
          // SQLite ignores foreign keys unless this is switched on for every
          // connection. Without it, deleting a habit would orphan its history.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
