import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Regression tests for calendar arithmetic and parsing.
///
/// The dates sit around the 2024 US daylight saving changes (March 10 and
/// November 3). They hold in every time zone, and failed in DST zones while
/// day steps were 24-hour durations. Run with `TZ=America/New_York` to cover
/// the DST path.
void main() {
  group('day steps keep the calendar day and time across DST', () {
    final cases = <String, (DateTime, DateTime)>{
      'subtractDays': (
        DateTime(2024, 3, 11, 0, 30).subtractDays(1),
        DateTime(2024, 3, 10, 0, 30),
      ),
      'previousWeek': (
        DateTime(2024, 3, 12, 0, 30).previousWeek,
        DateTime(2024, 3, 5, 0, 30),
      ),
      'nextDay': (
        DateTime(2024, 3, 9, 23, 30).nextDay,
        DateTime(2024, 3, 10, 23, 30),
      ),
      'startOfWeek late on the fall-back Sunday': (
        DateTime(2024, 11, 3, 23, 30).startOfWeek,
        DateTime(2024, 10, 28),
      ),
      'endOfWeek late on the Monday before spring-forward': (
        DateTime(2024, 3, 4, 23, 30).endOfWeek,
        DateTime(2024, 3, 10, 23, 59, 59, 999, 999),
      ),
      'nextWeekday keeps the time': (
        DateTime(2024, 3, 9, 12).nextWeekday(DateTime.monday),
        DateTime(2024, 3, 11, 12),
      ),
      'lastWeekday keeps the time': (
        DateTime(2024, 3, 11, 12).lastWeekday(DateTime.saturday),
        DateTime(2024, 3, 9, 12),
      ),
      'addWorkingDays keeps the time': (
        DateTime(2024, 3, 8, 12).addWorkingDays(1),
        DateTime(2024, 3, 11, 12),
      ),
      'roundToMinutes on the spring-forward day': (
        DateTime(2024, 3, 10, 3, 7).roundToMinutes(15),
        DateTime(2024, 3, 10, 3),
      ),
    };
    cases.forEach((name, pair) {
      test(name, () => expect(pair.$1, pair.$2));
    });

    test('to() steps whole days by calendar', () {
      expect(DateTime(2024, 3, 9).to(DateTime(2024, 3, 12)).toList(), [
        DateTime(2024, 3, 9),
        DateTime(2024, 3, 10),
        DateTime(2024, 3, 11),
        DateTime(2024, 3, 12),
      ]);
      expect(DateTime(2024, 3, 12).to(DateTime(2024, 3, 10)).toList(), [
        DateTime(2024, 3, 12),
        DateTime(2024, 3, 11),
        DateTime(2024, 3, 10),
      ]);
    });

    test('to() with a sub-day step still adds exact durations', () {
      expect(
        DateTime.utc(2024)
            .to(DateTime.utc(2024, 1, 1, 1), by: const Duration(minutes: 30)),
        [
          DateTime.utc(2024),
          DateTime.utc(2024, 1, 1, 0, 30),
          DateTime.utc(2024, 1, 1, 1),
        ],
      );
    });
  });

  group('working days', () {
    test('negative counts move backwards', () {
      // Monday 2024-03-11 back one working day is Friday 2024-03-08.
      expect(
        DateTime(2024, 3, 11, 9).addWorkingDays(-1),
        DateTime(2024, 3, 8, 9),
      );
      expect(
        DateTime(2024, 3, 8, 9).subtractWorkingDays(-1),
        DateTime(2024, 3, 11, 9),
      );
      expect(DateTime(2024, 3, 8).addWorkingDays(0), DateTime(2024, 3, 8));
    });
  });

  group('month and year steps clamp the day', () {
    test('nextMonth, previousMonth, nextYear, previousYear', () {
      expect(DateTime(2024, 1, 31).nextMonth, DateTime(2024, 2, 29));
      expect(DateTime(2024, 3, 31).previousMonth, DateTime(2024, 2, 29));
      expect(DateTime(2024, 2, 29).nextYear, DateTime(2025, 2, 28));
      expect(DateTime(2024, 2, 29).previousYear, DateTime(2023, 2, 28));
      expect(DateTime.utc(2024, 1, 31).nextMonth.isUtc, isTrue);
    });
  });

  group('toAge', () {
    test('goes up on the birthday, not before', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final birthdayToday = today.subtractYears(26);
      final birthdayTomorrow = today.nextDay.subtractYears(26);
      expect(birthdayToday.toAge, 26);
      expect(birthdayTomorrow.toAge, 25);
    });
  });

  group('parsing', () {
    test('everything isDate accepts can be parsed', () {
      for (final input in ['31/12/2024', '29-02-2024', '1.1.24']) {
        expect(input.isDate, isTrue, reason: input);
        expect(input.toDateTime(), isNotNull, reason: input);
      }
      expect('31/12/2024'.toDateTime(), DateTime(2024, 12, 31));
      expect('31/12/2024'.toDateTime(utc: true), DateTime.utc(2024, 12, 31));
      expect('1.1.24'.toDateTime(), DateTime(2024));
    });

    test('an explicit format falls back to the generic formats', () {
      expect(
        '2024-01-10T12:00:00Z'.toDateTime(format: 'dd/MM/yyyy', utc: true),
        DateTime.utc(2024, 1, 10, 12),
      );
      expect(
        '15/01/2024 18:45'.toDateTime(format: 'dd/MM/yyyy HH:mm'),
        DateTime(2024, 1, 15, 18, 45),
      );
      expect('not a date'.toDateTime(format: 'dd/MM/yyyy'), isNull);
    });
  });

  group('validators', () {
    test('isSameMonth compares calendar fields of UTC and local values', () {
      expect(
        DateTime.utc(2024, 5, 10).isSameMonth(DateTime(2024, 5, 20)),
        true,
      );
      expect(DateTime.utc(2024, 5, 10).isSameMonth(DateTime(2024, 6)), false);
      expect(DateTime(2024, 5).isSameMonth(null), isFalse);
    });

    test('isTimeZero', () {
      expect(DateTime(2024, 3, 15).isTimeZero, isTrue);
      expect(DateTime(2024, 3, 15, 0, 0, 1).isTimeZero, isFalse);
    });
  });

  group('format', () {
    tearDown(() => Intl.defaultLocale = null);

    test('uses Intl.defaultLocale when no locale is given', () async {
      await initializeDateFormatting('de');
      Intl.defaultLocale = 'de';
      expect(DateTime(2024).format(pattern: 'MMMM'), 'Januar');
      expect(
        DateTime(2024).format(pattern: 'MMMM', locale: 'en_US'),
        'January',
      );
    });

    test('month and weekday names follow the locale', () async {
      await initializeDateFormatting('de');
      expect(3.toMonth(locale: 'de'), 'März');
      expect(
        DateTime(2024, 3).toMonth(style: MyDateNameStyle.short, locale: 'de'),
        'Mär',
      );
      expect(DateTime(2024, 6, 20).toWeekday(locale: 'de'), 'Donnerstag');
      expect(1.toWeekday(style: MyDateNameStyle.short, locale: 'de'), 'Mo');
      Intl.defaultLocale = 'de';
      expect(1.toMonth(), 'Januar');
    });

    test('month names use the standalone form', () async {
      // Russian has different month forms on their own ("март") and inside
      // a date ("15 марта").
      await initializeDateFormatting('ru');
      expect(3.toMonth(locale: 'ru'), 'март');
    });
  });

  group('weekNumber and daysInMonth', () {
    test('weekNumber matches the ISO Thursday rule for 2000-2030', () {
      // ISO week of a date = week of its Thursday within the Thursday's year.
      for (
        var d = DateTime.utc(2000);
        d.isBefore(DateTime.utc(2031));
        d = d.add(const Duration(days: 1))
      ) {
        final thursday = d.add(Duration(days: DateTime.thursday - d.weekday));
        final expected = (thursday.dayOfYear - 1) ~/ 7 + 1;
        expect(d.weekNumber, expected, reason: '$d');
      }
    });

    test('daysInMonth handles December and century leap years', () {
      expect(DateTime(2024, 12, 31).daysInMonth, 31);
      expect(DateTime(2000, 2).daysInMonth, 29);
      expect(DateTime(2100, 2).daysInMonth, 28);
      expect(DateTime.utc(2024, 4).daysInMonth, 30);
    });
  });

  group('checks against now use the local day for UTC values', () {
    // Local 00:30 and 23:30 fall on another UTC day in most time zones (the
    // day before east of UTC, the day after west of it). Run in several
    // TZ settings to cover both sides.
    final now = DateTime.now();
    DateTime utcAt(int dayOffset, int hour, int minute) => DateTime(
      now.year,
      now.month,
      now.day + dayOffset,
      hour,
      minute,
    ).toUtc();

    test('isToday, isYesterday, isTomorrow', () {
      for (final (hour, minute) in [(0, 30), (23, 30)]) {
        expect(utcAt(0, hour, minute).isToday, isTrue, reason: '$hour:$minute');
        expect(utcAt(-1, hour, minute).isYesterday, isTrue);
        expect(utcAt(1, hour, minute).isTomorrow, isTrue);
        expect(utcAt(1, hour, minute).isToday, isFalse);
        expect(utcAt(-1, hour, minute).isToday, isFalse);
      }
    });

    test('previous and next month and year', () {
      final firstOfMonth = DateTime(now.year, now.month, 1, 0, 30).toUtc();
      final endOfLastMonth = DateTime(now.year, now.month, 0, 23, 30).toUtc();
      final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 30).toUtc();
      expect(firstOfMonth.isInPreviousMonth, isFalse);
      expect(endOfLastMonth.isInPreviousMonth, isTrue);
      expect(endOfMonth.isInNextMonth, isFalse);

      final firstOfYear = DateTime(now.year, 1, 1, 0, 30).toUtc();
      final endOfYear = DateTime(now.year, 12, 31, 23, 30).toUtc();
      expect(firstOfYear.isInPreviousYear, isFalse);
      expect(
        DateTime(now.year - 1, 12, 31, 23, 30).toUtc().isInPreviousYear,
        isTrue,
      );
      expect(endOfYear.isInNextYear, isFalse);
    });

    test('toHuman shows the local day and time', () {
      final local = DateTime(now.year, now.month, now.day, 23, 30);
      expect(
        local.toUtc().toHuman(clock: now),
        'Today at ${DateFormat.jm().format(local)}',
      );
    });
  });

  group('toHuman across daylight saving', () {
    test('counts calendar days, not 24-hour periods', () {
      // 10 March 2024 is 23 hours long in New York.
      final saturday = DateTime(2024, 3, 9, 23, 30);
      final sunday = DateTime(2024, 3, 10, 23, 30);
      final monday = DateTime(2024, 3, 11, 0, 15);
      expect(sunday.toHuman(clock: saturday), startsWith('Tomorrow at'));
      expect(monday.toHuman(clock: sunday), startsWith('Tomorrow at'));
      expect(saturday.toHuman(clock: monday), startsWith('Last Saturday at'));
    });

    test('formats in the given locale', () async {
      await initializeDateFormatting('de');
      final monday = DateTime(2024, 3, 11, 9);
      expect(
        DateTime(2024, 3, 14, 16, 30).toHuman(locale: 'de', clock: monday),
        'Donnerstag at 16:30',
      );
    });
  });
}
