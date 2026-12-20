/// Weekday bitmasks used by schedules and reminders.
///
/// Bit 0 = Monday ... bit 6 = Sunday, matching [DateTime.monday] (1) through
/// [DateTime.sunday] (7).
library;

const int allWeekdaysMask = 0x7F;

int weekdayBit(int weekday) {
  RangeError.checkValueInInterval(
    weekday,
    DateTime.monday,
    DateTime.sunday,
    'weekday',
  );
  return 1 << (weekday - 1);
}

int maskFromWeekdays(Iterable<int> weekdays) =>
    weekdays.fold<int>(0, (int mask, int day) => mask | weekdayBit(day));

bool maskIncludes(int mask, int weekday) => (mask & weekdayBit(weekday)) != 0;

List<int> weekdaysInMask(int mask) => [
      for (var day = DateTime.monday; day <= DateTime.sunday; day++)
        if (maskIncludes(mask, day)) day,
    ];
