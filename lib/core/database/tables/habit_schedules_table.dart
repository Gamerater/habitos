import 'package:drift/drift.dart';
import 'package:habitos/core/database/converters.dart';
import 'package:habitos/core/database/tables/habits_table.dart';
import 'package:habitos/models/habit_enums.dart';

/// Versioned schedules. A habit's schedule on a given day is the row whose
/// [startDate]..[endDate] range contains that day, so changing a schedule
/// never rewrites how past days are judged.
@DataClassName('HabitSchedule')
class HabitSchedules extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  TextColumn get frequencyType =>
      text().map(const DbEnumConverter(FrequencyType.values))();

  /// Bit 0 = Monday ... bit 6 = Sunday. See weekday_mask.dart.
  IntColumn get weekdaysMask => integer().nullable()();
  IntColumn get targetPerWeek => integer().nullable()();
  IntColumn get intervalDays => integer().nullable()();
  TextColumn get startDate => text()();

  /// Inclusive last day of this schedule; null means still current.
  TextColumn get endDate => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {habitId, startDate},
      ];

  @override
  List<String> get customConstraints => [
        "CHECK (frequency_type IN ('daily', 'selected_weekdays', 'weekly_target', 'interval'))",
        "CHECK (weekdays_mask IS NULL OR (weekdays_mask BETWEEN 0 AND 127))",
        "CHECK (frequency_type <> 'selected_weekdays' OR (weekdays_mask IS NOT NULL AND weekdays_mask BETWEEN 1 AND 127))",
        "CHECK (frequency_type <> 'weekly_target' OR (target_per_week IS NOT NULL AND target_per_week BETWEEN 1 AND 7))",
        "CHECK (frequency_type <> 'interval' OR (interval_days IS NOT NULL AND interval_days >= 1))",
        "CHECK (start_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
        "CHECK (end_date IS NULL OR end_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
        "CHECK (end_date IS NULL OR end_date >= start_date)",
      ];
}
