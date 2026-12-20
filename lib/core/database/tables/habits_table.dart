import 'package:drift/drift.dart';
import 'package:habitos/core/database/converters.dart';
import 'package:habitos/models/habit_enums.dart';

/// All habits, both build and quit. See docs/DATABASE_SCHEMA.md.
///
/// Targets for timer habits are stored in seconds (unit = 'seconds').
@DataClassName('Habit')
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  TextColumn get habitType =>
      text().map(const DbEnumConverter(HabitType.values))();
  TextColumn get trackingType =>
      text().map(const DbEnumConverter(TrackingType.values))();
  TextColumn get unit => text().nullable()();
  RealColumn get minimumTarget => real().nullable()();
  RealColumn get standardTarget => real().nullable()();
  RealColumn get extendedTarget => real().nullable()();
  TextColumn get completionRule =>
      text().map(const DbEnumConverter(CompletionRule.values))();

  /// The trigger or cue, e.g. "after brushing my teeth".
  TextColumn get cue => text().nullable()();

  /// Preferred time of day as local 'HH:MM'.
  TextColumn get preferredTime => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// First local calendar day this habit counts (ISO 'YYYY-MM-DD').
  TextColumn get startDate => text()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
  IntColumn get archivedAt =>
      integer().map(const UtcMillisConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  // The enum lists below must match lib/models/habit_enums.dart.
  // test/core/database/habit_repository_test.dart fails if they drift apart.
  @override
  List<String> get customConstraints => [
        "CHECK (length(trim(name)) > 0)",
        "CHECK (habit_type IN ('build', 'quit'))",
        "CHECK (tracking_type IN ('manual', 'quantity', 'countdown', 'stopwatch', 'checklist'))",
        "CHECK (completion_rule IN ('standard_target', 'minimum_target', 'manual_confirmation'))",
        "CHECK (minimum_target IS NULL OR minimum_target >= 0)",
        "CHECK (standard_target IS NULL OR standard_target >= 0)",
        "CHECK (extended_target IS NULL OR extended_target >= 0)",
        "CHECK (minimum_target IS NULL OR standard_target IS NULL OR minimum_target <= standard_target)",
        "CHECK (standard_target IS NULL OR extended_target IS NULL OR standard_target <= extended_target)",
        "CHECK (start_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
        "CHECK (preferred_time IS NULL OR preferred_time GLOB '[0-2][0-9]:[0-5][0-9]')",
      ];
}
