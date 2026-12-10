import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  // Friday, 15 March 2024, 14:38:27.123456 (local time).
  final friday = DateTime(2024, 3, 15, 14, 38, 27, 123, 456);

  group('DateTimeGetters', () {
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
  });

  group('DateTimeSetters', () {
    final setterCases = <String, (DateTime, DateTime)>{
      'truncateSeconds': (
        friday.truncateSeconds(),
        DateTime(2024, 3, 15, 14, 38),
      ),
    };
    setterCases.forEach((name, pair) {
      test(name, () => expect(pair.$1, pair.$2));
    });

    test('setters preserve UTC mode', () {
      final utc = DateTime.utc(2024, 3, 15, 14, 38, 27, 123, 456);
      for (final value in [
        utc.truncateSeconds(),
        utc.roundToMinutes(15),
        utc.roundToMinutes(30),
      ]) {
        expect(value.isUtc, isTrue, reason: '$value');
      }
    });

    test('nextWeekday returns the following occurrence', () {
      expect(
        friday.nextWeekday(DateTime.monday).startOfDay,
        DateTime(2024, 3, 18),
      );
      expect(
        friday.nextWeekday(DateTime.saturday).startOfDay,
        DateTime(2024, 3, 16),
      );
      // Same weekday -> one week later.
      expect(
        friday.nextWeekday(DateTime.friday).startOfDay,
        DateTime(2024, 3, 22),
      );
    });

    test('lastWeekday returns the preceding occurrence', () {
      expect(
        friday.lastWeekday(DateTime.monday).startOfDay,
        DateTime(2024, 3, 11),
      );
      expect(
        friday.lastWeekday(DateTime.thursday).startOfDay,
        DateTime(2024, 3, 14),
      );
      expect(
        friday.lastWeekday(DateTime.friday).startOfDay,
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
      test('roundToMinutes(15/30) of $input', () {
        expect(input.roundToMinutes(15), quarter);
        expect(input.roundToMinutes(30), half);
      });
    }
  });
}
