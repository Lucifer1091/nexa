import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  // Friday, 15 March 2024.
  final friday = DateTime(2024, 3, 15, 14, 30);
  const DateTime? none = null;

  group('null handling', () {
    test('every check is false for null', () {
      expect(none.isNull, isTrue);
      expect(none.isNotNull, isFalse);
      expect(friday.isNull, isFalse);
      expect(friday.isNotNull, isTrue);
      for (final value in [
        none.IsTimeZero,
        none.isLeapYear,
        none.isWeekend,
        none.isAm,
        none.isPm,
        none.isMorning,
        none.isAfternoon,
        none.isEvening,
        none.isNight,
        none.isAfter(friday),
        none.isBefore(friday),
        none.isAfterOrEqualTo(friday),
        none.isBeforeOrEqualTo(friday),
        none.isBetween(friday, friday),
        none.isBeforeDate(friday),
        none.isAfterDate(friday),
        none.isSameDate(friday),
        none.isSameTime(friday),
        none.isSameDateAndTime(friday),
        none.isSameWeek(friday),
        none.isSameMonth(friday),
        none.isSameYear(friday),
        none.equals(friday),
        friday.equals(null),
        DateValidators(friday).isAfter(null),
        DateValidators(friday).isBefore(null),
        friday.isBetween(null, friday),
        friday.isSameMonth(null),
        none.isMonday,
        none.isFirstDayOfMonth,
        none.isLastDayOfMonth,
        none.isUTC,
        none.isToday,
        none.isNextWeek,
        none.isLastWeek,
        none.isPast,
        none.isFuture,
        none.isInPreviousMonth,
        none.isInNextMonth,
        none.isInPreviousYear,
        none.isInNextYear,
        none.isInJanuary,
        none.hasDurationPassed(Duration.zero),
      ]) {
        expect(value, isFalse);
      }
      // isWorkday is documented as "not a weekend", so null is not a weekend.
      expect(none.isWorkday, isTrue);
    });
  });

  test('IsTimeZero', () {
    expect(DateTime(2024, 3, 15).IsTimeZero, isTrue);
    expect(DateTime(2024, 3, 15, 0, 0, 0, 0, 1).IsTimeZero, isFalse);
    expect(friday.IsTimeZero, isFalse);
  });

  test('isLeapYear', () {
    final cases = {
      2024: true,
      2023: false,
      1900: false,
      2000: true,
      2100: false,
    };
    cases.forEach((year, expected) {
      expect(DateTime(year).isLeapYear, expected, reason: '$year');
    });
  });

  test('weekday checks', () {
    // 11..17 March 2024 is Monday..Sunday.
    final getters = <bool Function(DateTime)>[
      (d) => d.isMonday,
      (d) => d.isTuesday,
      (d) => d.isWednesday,
      (d) => d.isThursday,
      (d) => d.isFriday,
      (d) => d.isSaturday,
      (d) => d.isSunday,
    ];
    for (var day = 0; day < 7; day++) {
      final date = DateTime(2024, 3, 11 + day);
      for (var g = 0; g < 7; g++) {
        expect(getters[g](date), g == day, reason: '$date getter $g');
      }
      expect(date.isWeekend, day >= 5, reason: '$date');
      expect(date.isWorkday, day < 5, reason: '$date');
    }
  });

  test('time of day windows', () {
    // hour: (am, pm, morning, afternoon, evening, night)
    final cases = <int, (bool, bool, bool, bool, bool, bool)>{
      0: (true, false, false, false, false, true),
      4: (true, false, false, false, false, true),
      5: (true, false, true, false, false, false),
      11: (true, false, true, false, false, false),
      12: (false, true, false, true, false, false),
      16: (false, true, false, true, false, false),
      17: (false, true, false, false, true, false),
      20: (false, true, false, false, true, false),
      21: (false, true, false, false, false, true),
      23: (false, true, false, false, false, true),
    };
    cases.forEach((hour, e) {
      final d = DateTime(2024, 3, 15, hour, 59);
      expect(
        (d.isAm, d.isPm, d.isMorning, d.isAfternoon, d.isEvening, d.isNight),
        e,
        reason: 'hour $hour',
      );
    });
  });

  group('comparisons', () {
    final earlier = DateTime(2024, 3, 15, 10);
    final later = DateTime(2024, 3, 15, 12);

    test('isAfter / isBefore / OrEqualTo', () {
      expect(DateValidators(later).isAfter(earlier), isTrue);
      expect(DateValidators(earlier).isAfter(later), isFalse);
      expect(DateValidators(earlier).isBefore(later), isTrue);
      expect(DateValidators(later).isBefore(earlier), isFalse);
      expect(earlier.isAfterOrEqualTo(earlier), isTrue);
      expect(later.isAfterOrEqualTo(earlier), isTrue);
      expect(earlier.isAfterOrEqualTo(later), isFalse);
      expect(earlier.isBeforeOrEqualTo(earlier), isTrue);
      expect(earlier.isBeforeOrEqualTo(later), isTrue);
      expect(later.isBeforeOrEqualTo(earlier), isFalse);
    });

    test('equals compares moments across time zones', () {
      expect(earlier.equals(earlier.toUtc()), isTrue);
      expect(earlier.equals(later), isFalse);
    });

    test('isBetween in either order, inclusive or not', () {
      final mid = DateTime(2024, 3, 15, 11);
      expect(mid.isBetween(earlier, later), isTrue);
      expect(mid.isBetween(later, earlier), isTrue);
      expect(earlier.isBetween(earlier, later), isTrue);
      expect(earlier.isBetween(earlier, later, inclusive: false), isFalse);
      expect(mid.isBetween(earlier, later, inclusive: false), isTrue);
      expect(DateTime(2024, 3, 16).isBetween(earlier, later), isFalse);
    });

    test('isBeforeDate / isAfterDate ignore the time of day', () {
      final lateEvening = DateTime(2024, 3, 15, 23, 59);
      final earlyNextDay = DateTime(2024, 3, 16, 0, 1);
      expect(lateEvening.isBeforeDate(earlyNextDay), isTrue);
      expect(earlyNextDay.isAfterDate(lateEvening), isTrue);
      expect(earlier.isBeforeDate(later), isFalse);
      expect(later.isAfterDate(earlier), isFalse);
    });

    test('isSameDate compares calendar dates of local values', () {
      expect(
        DateTime(2024, 3, 15, 0, 30).isSameDate(DateTime(2024, 3, 15, 23, 30)),
        isTrue,
      );
      expect(
        DateTime(2024, 3, 15, 23, 59).isSameDate(DateTime(2024, 3, 16)),
        isFalse,
      );
      expect(
        DateTime.utc(2024, 3, 15, 1).isSameDate(DateTime.utc(2024, 3, 15, 22)),
        isTrue,
      );
    });

    test('isSameTime / isSameDateAndTime compare hour and minute', () {
      final a = DateTime(2024, 3, 15, 10, 20, 5);
      expect(a.isSameTime(DateTime(2020, 1, 1, 10, 20, 59)), isTrue);
      expect(a.isSameTime(DateTime(2024, 3, 15, 10, 21)), isFalse);
      expect(a.isSameDateAndTime(DateTime(2024, 3, 15, 10, 20)), isTrue);
      expect(a.isSameDateAndTime(DateTime(2024, 3, 16, 10, 20)), isFalse);
    });

    test('isSameWeek uses ISO weeks', () {
      final monday = DateTime(2024, 3, 11);
      final sunday = DateTime(2024, 3, 17, 23);
      expect(monday.isSameWeek(sunday), isTrue);
      expect(sunday.isSameWeek(DateTime(2024, 3, 18)), isFalse);
      // ISO week 1 of 2025 starts on Monday 30 December 2024.
      expect(DateTime(2024, 12, 30).isSameWeek(DateTime(2025, 1, 1)), isTrue);
      // Same week number (11), different years.
      expect(friday.isSameWeek(DateTime(2023, 3, 17)), isFalse);
    });

    test('isSameMonth / isSameYear', () {
      expect(friday.isSameMonth(DateTime(2024, 3, 1)), isTrue);
      expect(friday.isSameMonth(DateTime(2023, 3, 15)), isFalse);
      expect(friday.isSameYear(DateTime(2024, 12, 31)), isTrue);
      expect(friday.isSameYear(DateTime(2025)), isFalse);
    });
  });

  test('first and last day of month', () {
    expect(DateTime(2024, 3, 1, 15).isFirstDayOfMonth, isTrue);
    expect(DateTime(2024, 3, 2).isFirstDayOfMonth, isFalse);
    expect(DateTime(2024, 2, 29, 10).isLastDayOfMonth, isTrue);
    expect(DateTime(2023, 2, 28, 23).isLastDayOfMonth, isTrue);
    expect(DateTime(2024, 2, 28).isLastDayOfMonth, isFalse);
  });

  test('isUTC', () {
    expect(DateTime.utc(2024).isUTC, isTrue);
    expect(DateTime(2024).isUTC, isFalse);
  });

  test('month checks', () {
    final getters = <bool Function(DateTime)>[
      (d) => d.isInJanuary,
      (d) => d.isInFebruary,
      (d) => d.isInMarch,
      (d) => d.isInApril,
      (d) => d.isInMay,
      (d) => d.isInJune,
      (d) => d.isInJuly,
      (d) => d.isInAugust,
      (d) => d.isInSeptember,
      (d) => d.isInOctober,
      (d) => d.isInNovember,
      (d) => d.isInDecember,
    ];
    for (var month = 1; month <= 12; month++) {
      final date = DateTime(2024, month, 10);
      for (var g = 0; g < 12; g++) {
        expect(getters[g](date), g + 1 == month, reason: '$date getter $g');
      }
    }
  });

  group('relative to now', () {
    final now = DateTime.now();

    test('today / yesterday / tomorrow', () {
      expect(now.isToday, isTrue);
      expect(now.addDays(1).isTomorrow, isTrue);
      expect(now.addDays(-1).isYesterday, isTrue);
      expect(now.addDays(1).isToday, isFalse);
      expect(now.isTomorrow, isFalse);
      expect(now.isYesterday, isFalse);
    });

    test('next week / last week', () {
      final thisMonday = now.startOfWeek;
      expect(thisMonday.addDays(7).isNextWeek, isTrue);
      expect(thisMonday.addDays(13).isNextWeek, isTrue);
      expect(thisMonday.addDays(14).isNextWeek, isFalse);
      expect(thisMonday.isNextWeek, isFalse);
      expect(thisMonday.addDays(-5).isLastWeek, isTrue);
      expect(thisMonday.addDays(-7).isLastWeek, isTrue);
      expect(thisMonday.addDays(-8).isLastWeek, isFalse);
      expect(thisMonday.isLastWeek, isFalse);
    });

    test('past / future', () {
      expect(DateTime(2000).isPast, isTrue);
      expect(DateTime(2000).isFuture, isFalse);
      expect(DateTime(3000).isFuture, isTrue);
      expect(DateTime(3000).isPast, isFalse);
    });

    test('previous / next month and year', () {
      final firstOfMonth = DateTime(now.year, now.month);
      expect(firstOfMonth.addMonths(-1).addDays(3).isInPreviousMonth, isTrue);
      expect(firstOfMonth.isInPreviousMonth, isFalse);
      expect(firstOfMonth.addMonths(1).addDays(3).isInNextMonth, isTrue);
      expect(firstOfMonth.isInNextMonth, isFalse);
      expect(DateTime(now.year - 1, 6).isInPreviousYear, isTrue);
      expect(DateTime(now.year, 6).isInPreviousYear, isFalse);
      expect(DateTime(now.year + 1, 6).isInNextYear, isTrue);
      expect(DateTime(now.year, 6).isInNextYear, isFalse);
    });

    test('hasDurationPassed', () {
      final anHourAgo = now.subtract(const Duration(hours: 1));
      expect(anHourAgo.hasDurationPassed(const Duration(minutes: 30)), isTrue);
      expect(anHourAgo.hasDurationPassed(const Duration(hours: 2)), isFalse);
    });
  });
}
