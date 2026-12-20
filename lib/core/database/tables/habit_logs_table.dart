import 'package:drift/drift.dart';
import 'package:habitos/core/database/converters.dart';
import 'package:habitos/core/database/tables/habits_table.dart';
import 'package:habitos/models/habit_enums.dart';

/// Actual activity. Missed days are never stored; they are derived from the
/// schedule and the absence of logs.
@DataClassName('HabitLog')
@TableIndex(name: 'idx_habit_logs_habit_date', columns: {#habitId, #localDate})
class HabitLogs extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();

  /// The local calendar day this log counts for (ISO 'YYYY-MM-DD').
  TextColumn get localDate => text()();
  TextColumn get status => text().map(const DbEnumConverter(LogStatus.values))();
  RealColumn get actualValue => real().nullable()();

  /// Target in force when the log was written (snapshot).
  RealColumn get targetValue => real().nullable()();

  /// Unit in force when the log was written (snapshot).
  TextColumn get unit => text().nullable()();

  /// Which target tier was reached, snapshotted at logging time.
  TextColumn get level => text()
      .map(const DbEnumConverter(CompletionLevel.values))
      .nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get source =>
      text().map(const DbEnumConverter(LogSource.values))();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (status IN ('completed', 'partial', 'skipped'))",
        "CHECK (source IN ('manual', 'timer', 'checklist'))",
        "CHECK (level IS NULL OR level IN ('minimum', 'standard', 'extended'))",
        "CHECK (local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
        "CHECK (actual_value IS NULL OR actual_value >= 0)",
        "CHECK (target_value IS NULL OR target_value >= 0)",
      ];
}
