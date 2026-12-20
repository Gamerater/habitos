/// Helpers for "local calendar dates": ISO `YYYY-MM-DD` strings naming the day
/// an entry counts for, independent of time zone.
///
/// Rules:
/// - A date string never changes meaning when the device time zone changes.
/// - Date arithmetic uses calendar fields, never "add 24 hours", so daylight
///   saving transitions cannot skip or repeat a day.
/// - ISO dates sort correctly as plain strings, so `a.compareTo(b)` works.
library;

final RegExp _localDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Formats the calendar fields of [date] as `YYYY-MM-DD` (no zone conversion).
String formatLocalDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Parses `YYYY-MM-DD`. Throws [FormatException] for malformed or impossible
/// dates such as `2026-02-30`.
///
/// The result is a calendar-date carrier (midnight UTC), not an instant.
DateTime parseLocalDate(String value) {
  final match = _localDatePattern.firstMatch(value);
  if (match == null) {
    throw FormatException('Expected a date like 2026-12-19', value);
  }
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime.utc(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    throw FormatException('Not a real calendar date', value);
  }
  return date;
}

bool isValidLocalDate(String value) {
  try {
    parseLocalDate(value);
    return true;
  } on FormatException {
    return false;
  }
}

/// Returns the date [days] calendar days after [value] (negative goes back).
String addDaysToLocalDate(String value, int days) {
  final date = parseLocalDate(value);
  return formatLocalDate(DateTime.utc(date.year, date.month, date.day + days));
}

/// Weekday of a local date: 1 = Monday ... 7 = Sunday.
int weekdayOfLocalDate(String value) => parseLocalDate(value).weekday;

/// The local calendar day an [instant] counts for.
///
/// [dayStartOffset] shifts the day boundary later than midnight (for example
/// `Duration(hours: 4)` makes 01:30 count for the previous day). It defaults
/// to midnight. Every code path that assigns a log to a day must go through
/// this function so a "day starts at" setting can be added in one place.
String localDateFor(
  DateTime instant, {
  Duration dayStartOffset = Duration.zero,
}) {
  return formatLocalDate(instant.toLocal().subtract(dayStartOffset));
}
