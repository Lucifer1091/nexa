import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  // Friday, 15 March 2024, 14:38:27.123456 (local time).
  final friday = DateTime(2024, 3, 15, 14, 38, 27, 123, 456);

  group('DateTimeGetters', () {
    test('clone is equal but not identical and keeps UTC mode', () {
      final utc = DateTime.utc(2024, 3, 15, 1, 2, 3, 4, 5);
      expect(friday.clone, friday);
      expect(identical(friday.clone, friday), isFalse);
      expect(utc.clone, utc);
      expect(utc.clone.isUtc, isTrue);
    });

    final cases = <String, (DateTime, DateTime)>{
      'startOfYear': (friday.startOfYear, DateTime(2024)),
      'startOfMonth': (friday.startOfMonth, DateTime(2024, 3)),
      'startOfWeek': (friday.startOfWeek, DateTime(2024, 3, 11)),
      'startOfWeek on Monday': (
        DateTime(2024, 3, 11, 9).startOfWeek,
        DateTime(2024, 3, 11),
      ),
      'startOfWeek on Sunday': (
        DateTime(2024, 3, 17, 23).startOfWeek,
        DateTime(2024, 3, 11),
      ),
      'startOfLastWeek': (friday.startOfLastWeek, DateTime(2024, 3, 4)),
      'startOfDay': (friday.startOfDay, DateTime(2024, 3, 15)),
      'startOfHour': (friday.startOfHour, DateTime(2024, 3, 15, 14)),
      'endOfYear': (
        friday.endOfYear,
        DateTime(2024, 12, 31, 23, 59, 59, 999, 999),
      ),
      'endOfMonth': (
        friday.endOfMonth,
        DateTime(2024, 3, 31, 23, 59, 59, 999, 999),
      ),
      'endOfMonth in leap February': (
        DateTime(2024, 2, 10).endOfMonth,
        DateTime(2024, 2, 29, 23, 59, 59, 999, 999),
      ),
      'endOfMonth in December': (
        DateTime(2023, 12, 5).endOfMonth,
        DateTime(2023, 12, 31, 23, 59, 59, 999, 999),
      ),
      'endOfWeek': (
        friday.endOfWeek,
        DateTime(2024, 3, 17, 23, 59, 59, 999, 999),
      ),
      'endOfNextWeek': (
        friday.endOfNextWeek,
        DateTime(2024, 3, 24, 23, 59, 59, 999, 999),
      ),
      'endOfDay': (
        friday.endOfDay,
        DateTime(2024, 3, 15, 23, 59, 59, 999, 999),
      ),
      'endOfHour': (
        friday.endOfHour,
        DateTime(2024, 3, 15, 14, 59, 59, 999, 999),
      ),
      'nextYear': (
        friday.nextYear,
        DateTime(2025, 3, 15, 14, 38, 27, 123, 456),
      ),
      'previousYear': (
        friday.previousYear,
        DateTime(2023, 3, 15, 14, 38, 27, 123, 456),
      ),
      'nextMonth': (
        friday.nextMonth,
        DateTime(2024, 4, 15, 14, 38, 27, 123, 456),
      ),
      'nextMonth across year end': (
        DateTime(2024, 12, 15).nextMonth,
        DateTime(2025, 1, 15),
      ),
      'previousMonth': (
        friday.previousMonth,
        DateTime(2024, 2, 15, 14, 38, 27, 123, 456),
      ),
      'previousMonth across year start': (
        DateTime(2024, 1, 15).previousMonth,
        DateTime(2023, 12, 15),
      ),
      'nextWeek': (
        friday.nextWeek,
        DateTime(2024, 3, 22, 14, 38, 27, 123, 456),
      ),
      'previousWeek': (
        friday.previousWeek,
        DateTime(2024, 3, 8, 14, 38, 27, 123, 456),
      ),
      'nextDay': (friday.nextDay, DateTime(2024, 3, 16, 14, 38, 27, 123, 456)),
      'nextDay across month end': (
        DateTime(2024, 2, 29).nextDay,
        DateTime(2024, 3, 1),
      ),
      'previousDay': (
        friday.previousDay,
        DateTime(2024, 3, 14, 14, 38, 27, 123, 456),
      ),
    };
    cases.forEach((name, pair) {
      test(name, () => expect(pair.$1, pair.$2));
    });

    test('UTC values stay UTC', () {
      final utc = DateTime.utc(2024, 3, 15, 14, 38);
      expect(utc.startOfDay, DateTime.utc(2024, 3, 15));
      expect(utc.startOfYear, DateTime.utc(2024));
      expect(utc.startOfMonth, DateTime.utc(2024, 3));
      expect(utc.endOfMonth, DateTime.utc(2024, 3, 31, 23, 59, 59, 999, 999));
      expect(utc.nextDay.isUtc, isTrue);
    });

    test('utc and local represent the same moment', () {
      expect(friday.utc.isUtc, isTrue);
      expect(friday.utc.isAtSameMomentAs(friday), isTrue);
      final utc = DateTime.utc(2024, 3, 15, 12);
      expect(utc.local.isUtc, isFalse);
      expect(utc.local.isAtSameMomentAs(utc), isTrue);
    });
  });

  group('DateTimeSetters', () {
    test('copyWith replaces only the given fields', () {
      expect(
        friday.copyWith(year: 2020, day: 1),
        DateTime(2020, 3, 1, 14, 38, 27, 123, 456),
      );
      expect(friday.copyWith(), friday);
      expect(
        DateTime.utc(2024, 3, 15).copyWith(hour: 5),
        DateTime.utc(2024, 3, 15, 5),
      );
    });

    test('only keeps just the given fields', () {
      expect(friday.only(), DateTime(2024));
      expect(friday.only(month: 5, hour: 3), DateTime(2024, 5, 1, 3));
      expect(friday.only(year: 2000, day: 9), DateTime(2000, 1, 9));
      expect(DateTime.utc(2024, 3, 15).only(month: 2), DateTime.utc(2024, 2));
    });

    final setterCases = <String, (DateTime, DateTime)>{
      'setYear': (
        friday.setYear(2030),
        DateTime(2030, 3, 15, 14, 38, 27, 123, 456),
      ),
      'setYear with all parts': (
        friday.setYear(2030, 1, 2, 3, 4, 5, 6, 7),
        DateTime(2030, 1, 2, 3, 4, 5, 6, 7),
      ),
      'setMonth': (
        friday.setMonth(7),
        DateTime(2024, 7, 15, 14, 38, 27, 123, 456),
      ),
      'setMonth with all parts': (
        friday.setMonth(7, 1, 2, 3, 4, 5, 6),
        DateTime(2024, 7, 1, 2, 3, 4, 5, 6),
      ),
      'setDay': (friday.setDay(1), DateTime(2024, 3, 1, 14, 38, 27, 123, 456)),
      'setDay with all parts': (
        friday.setDay(1, 2, 3, 4, 5, 6),
        DateTime(2024, 3, 1, 2, 3, 4, 5, 6),
      ),
      'setHour': (
        friday.setHour(1),
        DateTime(2024, 3, 15, 1, 38, 27, 123, 456),
      ),
      'setHour with all parts': (
        friday.setHour(1, 2, 3, 4, 5),
        DateTime(2024, 3, 15, 1, 2, 3, 4, 5),
      ),
      'setMinute': (
        friday.setMinute(1),
        DateTime(2024, 3, 15, 14, 1, 27, 123, 456),
      ),
      'setMinute with all parts': (
        friday.setMinute(1, 2, 3, 4),
        DateTime(2024, 3, 15, 14, 1, 2, 3, 4),
      ),
      'setSecond': (
        friday.setSecond(1),
        DateTime(2024, 3, 15, 14, 38, 1, 123, 456),
      ),
      'setSecond with all parts': (
        friday.setSecond(1, 2, 3),
        DateTime(2024, 3, 15, 14, 38, 1, 2, 3),
      ),
      'setMillisecond': (
        friday.setMillisecond(1),
        DateTime(2024, 3, 15, 14, 38, 27, 1, 456),
      ),
      'setMillisecond with micros': (
        friday.setMillisecond(1, 2),
        DateTime(2024, 3, 15, 14, 38, 27, 1, 2),
      ),
      'setMicrosecond': (
        friday.setMicrosecond(1),
        DateTime(2024, 3, 15, 14, 38, 27, 123, 1),
      ),
      'truncateTime': (friday.truncateTime(), DateTime(2024, 3, 15)),
      'truncateMicros': (
        friday.truncateMicros(),
        DateTime(2024, 3, 15, 14, 38, 27, 123),
      ),
      'truncateMillis': (
        friday.truncateMillis(),
        DateTime(2024, 3, 15, 14, 38, 27),
      ),
      'truncateSeconds': (
        friday.truncateSeconds(),
        DateTime(2024, 3, 15, 14, 38),
      ),
      'truncateMinutes': (friday.truncateMinutes(), DateTime(2024, 3, 15, 14)),
    };
    setterCases.forEach((name, pair) {
      test(name, () => expect(pair.$1, pair.$2));
    });

    test('setters preserve UTC mode', () {
      final utc = DateTime.utc(2024, 3, 15, 14, 38, 27, 123, 456);
      for (final value in [
        utc.setYear(2020),
        utc.setMonth(1),
        utc.setDay(1),
        utc.setHour(1),
        utc.setMinute(1),
        utc.setSecond(1),
        utc.setMillisecond(1),
        utc.setMicrosecond(1),
        utc.truncateTime(),
        utc.truncateMicros(),
        utc.truncateMillis(),
        utc.truncateSeconds(),
        utc.truncateMinutes(),
        utc.nearestQuarter(),
        utc.nearestHalfHour(),
      ]) {
        expect(value.isUtc, isTrue, reason: '$value');
      }
    });

    test('nextWeekday returns the following occurrence', () {
      expect(
        friday.nextWeekday(DateTime.monday).truncateTime(),
        DateTime(2024, 3, 18),
      );
      expect(
        friday.nextWeekday(DateTime.saturday).truncateTime(),
        DateTime(2024, 3, 16),
      );
      // Same weekday -> one week later.
      expect(
        friday.nextWeekday(DateTime.friday).truncateTime(),
        DateTime(2024, 3, 22),
      );
    });

    test('lastWeekday returns the preceding occurrence', () {
      expect(
        friday.lastWeekday(DateTime.monday).truncateTime(),
        DateTime(2024, 3, 11),
      );
      expect(
        friday.lastWeekday(DateTime.thursday).truncateTime(),
        DateTime(2024, 3, 14),
      );
      expect(
        friday.lastWeekday(DateTime.friday).truncateTime(),
        DateTime(2024, 3, 8),
      );
    });

    final rounding = <(DateTime, DateTime, DateTime)>[
      // input, nearest quarter, nearest half hour
      (
        DateTime(2024, 6, 23, 14, 38),
        DateTime(2024, 6, 23, 14, 45),
        DateTime(2024, 6, 23, 14, 30),
      ),
      (
        DateTime(2024, 6, 23, 14, 37),
        DateTime(2024, 6, 23, 14, 30),
        DateTime(2024, 6, 23, 14, 30),
      ),
      (
        DateTime(2024, 6, 23, 14, 46),
        DateTime(2024, 6, 23, 14, 45),
        DateTime(2024, 6, 23, 15),
      ),
      (
        DateTime(2024, 6, 23, 14),
        DateTime(2024, 6, 23, 14),
        DateTime(2024, 6, 23, 14),
      ),
      (
        DateTime(2024, 6, 23, 23, 53),
        DateTime(2024, 6, 24),
        DateTime(2024, 6, 24),
      ),
    ];
    for (final (input, quarter, half) in rounding) {
      test('nearestQuarter/nearestHalfHour of $input', () {
        expect(input.nearestQuarter(), quarter);
        expect(input.nearestHalfHour(), half);
      });
    }
  });
}
