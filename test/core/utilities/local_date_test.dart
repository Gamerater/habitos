import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/core/utilities/local_date.dart';
import 'package:habitos/core/utilities/weekday_mask.dart';

void main() {
  group('formatLocalDate / parseLocalDate', () {
    test('formats with zero padding', () {
      expect(formatLocalDate(DateTime(2026, 3, 5)), '2026-03-05');
    });

    test('round-trips a valid date', () {
      expect(formatLocalDate(parseLocalDate('2026-12-19')), '2026-12-19');
    });

    test('accepts 29 Feb only in leap years', () {
      expect(isValidLocalDate('2028-02-29'), isTrue);
      expect(isValidLocalDate('2027-02-29'), isFalse);
    });

    test('rejects malformed and impossible dates', () {
      for (final bad in ['', '2026-2-3', '2026-02-30', '2026-13-01', 'abc']) {
        expect(isValidLocalDate(bad), isFalse, reason: bad);
      }
      expect(() => parseLocalDate('2026-02-30'), throwsFormatException);
    });
  });

  group('addDaysToLocalDate', () {
    test('crosses month and year boundaries', () {
      expect(addDaysToLocalDate('2026-12-31', 1), '2027-01-01');
      expect(addDaysToLocalDate('2027-03-01', -1), '2027-02-28');
      expect(addDaysToLocalDate('2028-03-01', -1), '2028-02-29');
    });

    test('is calendar based across daylight-saving dates', () {
      // US spring-forward and fall-back dates; day lengths are not 24 hours.
      expect(addDaysToLocalDate('2026-03-08', 1), '2026-03-09');
      expect(addDaysToLocalDate('2026-11-01', 1), '2026-11-02');
      expect(addDaysToLocalDate('2026-03-08', 30), '2026-04-07');
    });
  });

  test('weekdayOfLocalDate returns 1 = Monday ... 7 = Sunday', () {
    expect(weekdayOfLocalDate('2026-12-19'), DateTime.saturday);
    expect(weekdayOfLocalDate('2026-12-21'), DateTime.monday);
  });

  group('localDateFor', () {
    test('uses midnight as the boundary by default', () {
      expect(localDateFor(DateTime(2026, 12, 19, 23, 59, 59)), '2026-12-19');
      expect(localDateFor(DateTime(2026, 12, 20, 0, 0)), '2026-12-20');
    });

    test('honours a later day-start offset', () {
      const offset = Duration(hours: 4);
      expect(
        localDateFor(DateTime(2026, 12, 20, 3, 59), dayStartOffset: offset),
        '2026-12-19',
      );
      expect(
        localDateFor(DateTime(2026, 12, 20, 4, 0), dayStartOffset: offset),
        '2026-12-20',
      );
    });
  });

  group('weekday masks', () {
    test('Monday is bit 0 and Sunday is bit 6', () {
      expect(weekdayBit(DateTime.monday), 1);
      expect(weekdayBit(DateTime.sunday), 64);
    });

    test('builds, queries and expands masks', () {
      final mask = maskFromWeekdays([1, 3, 5]);
      expect(mask, 21);
      expect(maskIncludes(mask, DateTime.wednesday), isTrue);
      expect(maskIncludes(mask, DateTime.tuesday), isFalse);
      expect(weekdaysInMask(mask), [1, 3, 5]);
      expect(maskFromWeekdays([1, 2, 3, 4, 5, 6, 7]), allWeekdaysMask);
    });

    test('rejects invalid weekdays', () {
      expect(() => weekdayBit(0), throwsRangeError);
      expect(() => weekdayBit(8), throwsRangeError);
    });
  });
}
