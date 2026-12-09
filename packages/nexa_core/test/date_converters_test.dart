import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  final friday = DateTime(2024, 3, 15, 14, 5, 7, 123);

  group('DateConversions', () {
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
      for (var m = 1; m <= 12; m++) {
        final d = DateTime(2024, m, 1);
        expect(d.toMonth(), MyDateFormats.months[m - 1]);
        expect(
          d.toMonth(style: Abbreviation.semi),
          MyDateFormats.shortMonths[m - 1],
        );
        expect(
          d.toMonth(style: Abbreviation.full),
          MyDateFormats.shortMonths[m - 1],
        );
      }
      expect(DateTime(2024, 6, 23).toMonth(), 'June');
      expect(DateTime(2024, 6, 23).toMonth(style: Abbreviation.full), 'Jun');
    });

    test('toWeekday', () {
      final thursday = DateTime(2024, 6, 20);
      expect(thursday.toWeekday(), 'Thursday');
      expect(thursday.toWeekday(style: Abbreviation.semi), 'Thu');
      expect(thursday.toWeekday(style: Abbreviation.full), 'T');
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

    test('toUtcString drops fractional seconds', () {
      expect(friday.toUtcString(), '2024-03-15 14:05:07');
      final utc = DateTime.utc(2024, 3, 15, 14, 5, 7, 123);
      expect(utc.toUtcString(utc: true), '2024-03-15 14:05:07');
      expect(utc.local.toUtcString(utc: true), '2024-03-15 14:05:07');
    });

    test('asUtc keeps the clock fields', () {
      expect(friday.asUtc, DateTime.utc(2024, 3, 15, 14, 5, 7));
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

    test('toHuman describes nearby days', () {
      final now = DateTime.now();
      expect(now.toHuman, startsWith('Today at '));
      expect(now.addDays(1).toHuman, startsWith('Tomorrow at '));
      expect(now.addDays(-1).toHuman, startsWith('Yesterday at '));

      final nextWednesday = now.startOfWeek.addDays(9).setHour(10);
      if (!nextWednesday.isTomorrow) {
        expect(nextWednesday.toHuman, startsWith('Wednesday at '));
      }
      final lastWednesday = now.startOfWeek.addDays(-5).setHour(10);
      if (!lastWednesday.isYesterday) {
        expect(lastWednesday.toHuman, startsWith('Last Wednesday at '));
      }

      final old = DateTime(2000, 1, 3, 9, 30);
      expect(old.toHuman, startsWith('Mon, Jan 3, 2000 9:30'));
    });
  });

  group('ParseDateTime', () {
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
      expect(ParseDateTime.parse(null), isNull);
    });

    test('parse accepts non-string objects', () {
      expect(
        ParseDateTime.parse(DateTime(2024, 3, 15, 10)),
        DateTime(2024, 3, 15, 10),
      );
    });

    test('String.toUtcString normalises parsed text', () {
      expect('Mar 15, 2024 2:05 PM'.toUtcString(), '2024-03-15 14:05:00');
      expect(
        'Mar 15, 2024 2:05 PM'.toUtcString(utc: true),
        '2024-03-15 14:05:00',
      );
      expect(
        '15-03-2024'.toUtcString(format: 'dd-MM-yyyy'),
        '2024-03-15 00:00:00',
      );
      expect('garbage'.toUtcString(), isNull);
    });
  });

  test('MyDateFormats lists are consistent', () {
    expect(MyDateFormats.months, hasLength(12));
    expect(MyDateFormats.shortMonths, hasLength(12));
    expect(MyDateFormats.days, hasLength(7));
    expect(MyDateFormats.shortDays, hasLength(7));
    expect(MyDateFormats.veryShortDays, hasLength(7));
    expect(MyDateFormats.date, 'MMM dd, yyyy');
  });
}
