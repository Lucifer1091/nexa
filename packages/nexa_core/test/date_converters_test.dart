import 'package:intl/intl.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  final friday = DateTime(2024, 3, 15, 14, 5, 7, 123);

  group('MyDateConverters', () {
    test('format with default and custom patterns', () {
      expect(friday.format(), 'Mar 15, 2024 02:05 PM');
      expect(
        friday.format(pattern: MyDateFormats.defaultDateTime),
        '2024-03-15 14:05:07',
      );
      expect(friday.format(pattern: MyDateFormats.defaultDate), '2024-03-15');
      expect(friday.format(pattern: MyDateFormats.fullDay), 'Friday');
      expect(
        friday.format(pattern: MyDateFormats.fullDate),
        'Fri Mar 15, 2024',
      );
      expect(friday.format(pattern: MyDateFormats.monthYear), 'March, 2024');
      expect(friday.format(pattern: MyDateFormats.time24), '14:05:07');
    });

    test('toMonth', () {
      const english = [
        'January', 'February', 'March', 'April', 'May', 'June', //
        'July', 'August', 'September', 'October', 'November', 'December',
      ];
      for (var m = 1; m <= 12; m++) {
        final d = DateTime(2024, m, 1);
        expect(d.toMonth(), english[m - 1]);
        expect(
          d.toMonth(style: MyDateNameStyle.short),
          english[m - 1].substring(0, 3),
        );
        expect(d.toMonth(style: MyDateNameStyle.narrow), english[m - 1][0]);
      }
    });

    test('toWeekday', () {
      final thursday = DateTime(2024, 6, 20);
      expect(thursday.toWeekday(), 'Thursday');
      expect(thursday.toWeekday(style: MyDateNameStyle.short), 'Thu');
      expect(thursday.toWeekday(style: MyDateNameStyle.narrow), 'T');
      expect(DateTime(2024, 6, 23).toWeekday(), 'Sunday');
      expect(DateTime(2024, 6, 17).toWeekday(), 'Monday');
    });

    test('greeting', () {
      final cases = {
        0: 'Good Night',
        4: 'Good Night',
        5: 'Good Morning',
        11: 'Good Morning',
        12: 'Good Afternoon',
        16: 'Good Afternoon',
        17: 'Good Evening',
        20: 'Good Evening',
        21: 'Good Night',
      };
      cases.forEach((hour, expected) {
        expect(
          DateTime(2024, 3, 15, hour, 30).greeting(),
          expected,
          reason: 'hour $hour',
        );
      });
    });

    test('totalMinutes', () {
      expect(friday.totalMinutes, 14 * 60 + 5);
      expect(DateTime(2024).totalMinutes, 0);
    });

    test('weekNumber follows ISO 8601', () {
      final cases = <DateTime, int>{
        DateTime(2024, 1, 1): 1,
        DateTime(2024, 3, 15): 11,
        DateTime(2024, 12, 29): 52,
        DateTime(2024, 12, 30): 1,
        DateTime(2021, 1, 1): 53,
        DateTime(2021, 1, 3): 53,
        DateTime(2021, 1, 4): 1,
        DateTime(2020, 12, 31): 53,
        DateTime(2023, 1, 1): 52,
      };
      cases.forEach((date, week) {
        expect(date.weekNumber, week, reason: '$date');
      });
    });

    test('timestamp is seconds since epoch', () {
      expect(DateTime.utc(2024).timestamp, 1704067200);
      expect(DateTime.utc(1970, 1, 1, 0, 0, 1, 999).timestamp, 1);
    });

    test('daysInMonth', () {
      final expected = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
      for (var m = 1; m <= 12; m++) {
        expect(DateTime(2024, m, 10).daysInMonth, expected[m - 1]);
      }
      expect(DateTime(2023, 2).daysInMonth, 28);
      expect(DateTime(1900, 2).daysInMonth, 28);
    });

    test('dayOfYear', () {
      final cases = <DateTime, int>{
        DateTime(2024): 1,
        DateTime(2024, 2, 1): 32,
        DateTime(2024, 3, 1): 61,
        DateTime(2023, 3, 1): 60,
        DateTime(2024, 12, 31, 23, 59): 366,
        DateTime(2023, 12, 31): 365,
        DateTime.utc(2024, 3, 1): 61,
        DateTime.utc(2024, 12, 31, 23): 366,
      };
      cases.forEach((date, day) {
        expect(date.dayOfYear, day, reason: '$date');
      });
    });

    test('hour12', () {
      final cases = {0: 12, 1: 1, 11: 11, 12: 12, 13: 1, 23: 11};
      cases.forEach((hour, expected) {
        expect(DateTime(2024, 1, 1, hour).hour12, expected);
      });
    });

    test('quarter', () {
      const expected = [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4];
      for (var m = 1; m <= 12; m++) {
        expect(DateTime(2024, m).quarter, expected[m - 1]);
      }
    });

    test('timeZoneFormatted', () {
      final utc = DateTime.utc(2024);
      expect(utc.timeZoneFormatted(), '+00:00');
      expect(utc.timeZoneFormatted(false), '+0000');
      expect(friday.timeZoneFormatted(), matches(RegExp(r'^[+-]\d{2}:\d{2}$')));
    });

    test('asUtc keeps the clock fields', () {
      expect(friday.asUtc, DateTime.utc(2024, 3, 15, 14, 5, 7, 123));
      expect(
        DateTime(2024, 1, 2, 3, 4, 5, 6, 7).asUtc,
        DateTime.utc(2024, 1, 2, 3, 4, 5, 6, 7),
      );
    });

    test('fromNow and toAge are relative to now', () {
      expect(DateTime(2000).fromNow().isNegative, isTrue);
      expect(DateTime(3000).fromNow().isNegative, isFalse);

      final now = DateTime.now();
      expect(now.subtract(const Duration(days: 365 * 20 + 10)).toAge, 20);
      expect(now.subtract(const Duration(days: 300)).toAge, 0);
    });

    test('timeAgo matches MyTimeAgo.format', () {
      final clock = DateTime(2026, 12, 5, 12);
      final threeHoursAgo = DateTime(2026, 12, 5, 9);

      expect(threeHoursAgo.timeAgo(clock: clock), 'about 3 hours ago');
      expect(
        DateTime(2026, 12, 3, 12).timeAgo(clock: clock),
        'about 2 days ago',
      );
      expect(
        threeHoursAgo.timeAgo(clock: clock, locale: 'de'),
        'vor etwa 3 Stunden',
      );
      expect(
        DateTime(2026, 12, 5, 15).timeAgo(clock: clock),
        'about 3 hours from now',
      );
      expect(
        threeHoursAgo.timeAgo(clock: clock, locale: 'fr'),
        MyTimeAgo.format(threeHoursAgo, clock: clock, locale: 'fr'),
      );
    });

    test('toHuman describes days around the clock', () {
      final monday = DateTime(2024, 3, 11, 9); // a Monday
      String human(DateTime d) => d.toHuman(clock: monday);
      String at(DateTime d) => DateFormat.jm().format(d);
      final cases = <DateTime, String>{
        DateTime(2024, 3, 11, 16, 30): 'Today at',
        DateTime(2024, 3, 12, 16, 30): 'Tomorrow at',
        DateTime(2024, 3, 10, 16, 30): 'Yesterday at',
        // Later this week used to fall through to the full date.
        DateTime(2024, 3, 13, 16, 30): 'Wednesday at',
        DateTime(2024, 3, 17, 16, 30): 'Sunday at',
        DateTime(2024, 3, 8, 16, 30): 'Last Friday at',
        DateTime(2024, 3, 5, 16, 30): 'Last Tuesday at',
        // A week or more away: the date, without the year this year.
        DateTime(2024, 3, 18, 16, 30): 'Mon, Mar 18',
        DateTime(2024, 3, 4, 16, 30): 'Mon, Mar 4',
        DateTime(2023, 12, 25, 16, 30): 'Mon, Dec 25, 2023',
      };
      cases.forEach((date, prefix) {
        expect(human(date), '$prefix ${at(date)}', reason: '$date');
      });
    });

    test('toHuman defaults to now', () {
      final now = DateTime.now();
      expect(now.toHuman(), startsWith('Today at '));
      expect(now.addDays(1).toHuman(), startsWith('Tomorrow at '));
    });

    test('dayPeriod', () {
      final cases = <int, MyDayPeriod>{
        0: MyDayPeriod.night,
        4: MyDayPeriod.night,
        5: MyDayPeriod.morning,
        11: MyDayPeriod.morning,
        12: MyDayPeriod.afternoon,
        16: MyDayPeriod.afternoon,
        17: MyDayPeriod.evening,
        20: MyDayPeriod.evening,
        21: MyDayPeriod.night,
        23: MyDayPeriod.night,
      };
      cases.forEach((hour, period) {
        expect(DateTime(2024, 3, 15, hour, 59).dayPeriod, period);
        expect(MyDayPeriod.fromHour(hour), period);
      });
    });
  });

  group('MyDateParsing', () {
    test('isDate', () {
      expect('2024-03-15'.isDate, isTrue);
      expect('15/03/2024'.isDate, isTrue);
      expect('2024-03-15T10:00:00Z'.isDate, isTrue);
      expect('hello'.isDate, isFalse);
      expect(''.isDate, isFalse);
      expect('   '.isDate, isFalse);
      expect((null as String?).isDate, isFalse);
    });

    test('toDateTime with ISO strings', () {
      expect(
        '2024-01-10T12:00:00Z'.toDateTime(utc: true),
        DateTime.utc(2024, 1, 10, 12),
      );
      final local = '2024-01-10T12:00:00Z'.toDateTime()!;
      expect(local.isUtc, isFalse);
      expect(local.isAtSameMomentAs(DateTime.utc(2024, 1, 10, 12)), isTrue);
      expect(
        '2024-03-15 10:20:30'.toDateTime(),
        DateTime(2024, 3, 15, 10, 20, 30),
      );
      expect(
        '2024-04-17T07:20:57.573'.toDateTime(),
        DateTime(2024, 4, 17, 7, 20, 57, 573),
      );
    });

    test('toDateTime with an explicit format', () {
      expect(
        '15/01/2024 18:45'.toDateTime(format: 'dd/MM/yyyy HH:mm'),
        DateTime(2024, 1, 15, 18, 45),
      );
      expect(
        '15/01/2024 18:45'.toDateTime(format: 'dd/MM/yyyy HH:mm', utc: true),
        DateTime.utc(2024, 1, 15, 18, 45),
      );
      // An unparseable value falls back to the ISO-with-millis format.
      expect(
        '2024-04-17T07:20:57.573'.toDateTime(format: 'dd/MM/yyyy'),
        DateTime(2024, 4, 17, 7, 20, 57, 573),
      );
    });

    test('invalid or blank input returns null', () {
      expect(''.toDateTime(), isNull);
      expect('   '.toDateTime(), isNull);
      expect((null as String?).toDateTime(), isNull);
      expect('not a date'.toDateTime(), isNull);
      expect('not a date'.toDateTime(format: 'dd/MM/yyyy'), isNull);
    });
  });

  test('MyDateFormats patterns', () {
    expect(MyDateFormats.date, 'MMM dd, yyyy');
  });
}
