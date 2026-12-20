import 'package:habitos/models/db_enum.dart';

/// Whether the user wants to build a habit or quit one.
enum HabitType implements DbEnum {
  build('build'),
  quit('quit');

  const HabitType(this.dbValue);
  @override
  final String dbValue;
}

/// How progress on a build habit is recorded.
enum TrackingType implements DbEnum {
  manual('manual'),
  quantity('quantity'),
  countdown('countdown'),
  stopwatch('stopwatch'),
  checklist('checklist');

  const TrackingType(this.dbValue);
  @override
  final String dbValue;
}

/// What counts as "done" for a day.
enum CompletionRule implements DbEnum {
  standardTarget('standard_target'),
  minimumTarget('minimum_target'),
  manualConfirmation('manual_confirmation');

  const CompletionRule(this.dbValue);
  @override
  final String dbValue;
}

enum FrequencyType implements DbEnum {
  daily('daily'),
  selectedWeekdays('selected_weekdays'),
  weeklyTarget('weekly_target'),
  interval('interval');

  const FrequencyType(this.dbValue);
  @override
  final String dbValue;
}

enum LogStatus implements DbEnum {
  completed('completed'),
  partial('partial'),
  skipped('skipped');

  const LogStatus(this.dbValue);
  @override
  final String dbValue;
}

enum LogSource implements DbEnum {
  manual('manual'),
  timer('timer'),
  checklist('checklist');

  const LogSource(this.dbValue);
  @override
  final String dbValue;
}

/// Which target tier a log reached, recorded when the log is written so it
/// stays correct even if the habit's targets are edited later.
enum CompletionLevel implements DbEnum {
  minimum('minimum'),
  standard('standard'),
  extended('extended');

  const CompletionLevel(this.dbValue);
  @override
  final String dbValue;
}
