import 'dart:math' as math;

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Returns [value] typed as `num?` so the nullable extensions are used
/// instead of the members of [num] with the same name.
num? n(num? value) => value;

void main() {
  group('NumConverters basic conversions', () {
    test('getOr / toDouble / toInt / toBool', () {
      expect(n(null).getOr(), 0);
      expect(n(null).getOr(10), 10);
      expect(n(3).getOr(10), 3);

      expect(n(null).toDouble(), 0.0);
      expect(n(null).toDoubleOrNull(), isNull);
      expect(n(3).toDoubleOrNull(), 3.0);
      expect(n(null).toDoubleOr(1.5), 1.5);

      expect(n(null).toInt(), 0);
      expect(n(null).toIntOrNull(), isNull);
      expect(n(3.9).toInt(), 3);
      expect(n(null).toIntOr(7), 7);

      expect(n(1).toBool(), isTrue);
      expect(n(2).toBool(), isFalse);
      expect(n(0).toBool(), isFalse);
      expect(n(null).toBool(), isFalse);
      expect(n(null).toBoolOrNull(), isNull);
      expect(n(null).toBoolOr(true), isTrue);
    });

    test('degrees and radians', () {
      expect(n(180).degreesToRadians(), closeTo(math.pi, 1e-12));
      expect(n(math.pi / 2).radiansToDegrees(), closeTo(90, 1e-12));
      expect(n(null).degreesToRadians(), isNull);
      expect(n(null).radiansToDegrees(), isNull);
    });

    test('asFraction', () {
      final cases = <num, String>{
        2.5: '2 1/2',
        0.75: '3/4',
        3: '3',
        0.125: '1/8',
        -2.5: '-2 1/2',
        -0.5: '-1/2',
      };
      cases.forEach((input, expected) {
        expect(n(input).asFraction(), expected, reason: '$input');
      });
      expect(n(null).asFraction(), '0');
    });

    test('binary, hex and bit count', () {
      expect(n(10).toBinaryString(), '1010');
      expect(n(255).toHexString(), 'FF');
      expect(n(7).bitCount(), 3);
      expect(n(0).bitCount(), 0);
    });

    test('percentages', () {
      expect(n(50).asPercentage(), 0.5);
      expect(n(200).percentageOf(15), 30);
      expect(n(25).percentage(200), 12.5);
      expect(n(25).percentage(200, allowDecimals: false), 12);
      expect(n(1).percentage(3, dp: 3), 33.333);
      expect(n(null).percentage(200), 0);
      expect(() => n(1).percentage(0), throwsArgumentError);
    });

    test('fileSize and fileSizeWithSuffix', () {
      expect(n(1048576).fileSize(), 1.0);
      expect(n(2048).fileSize(unit: SizeUnit.KB), 2.0);
      expect(n(512).fileSize(unit: SizeUnit.BYTES), 512);
      expect(n(0).fileSize(), 0);
      expect(n(null).fileSize(), 0);
      expect(n(-1).fileSize(), 0);

      final cases = <num, String>{
        1023: '1023 bytes',
        1024: '1 KB',
        1536: '2 KB',
        1048576: '1 MB',
        1073741824: '1 GB',
        1099511627776: '1 TB',
        // Larger values stay in TB, the biggest suffix.
        1125899906842624: '1024 TB',
      };
      cases.forEach((bytes, expected) {
        expect(n(bytes).fileSizeWithSuffix(), expected, reason: '$bytes');
      });
      expect(n(1048576).fileSizeWithSuffix(dp: 2), '1.00 MB');
      expect(n(0).fileSizeWithSuffix(), '0 bytes');
      expect(n(null).fileSizeWithSuffix(), '0 bytes');
    });

    test('compact and formatComma', () {
      expect(n(1234567).compact, '1.23M');
      expect(n(1234567).formatComma, '1,234,567');
    });

    test('toSignificantDigits', () {
      expect(n(3.14159).toSignificantDigits(digit: 3), '3.14');
      expect(n(1).toSignificantDigits(), '1');
      expect(n(2.50).toSignificantDigits(digit: 3), '2.5');
      expect(n(0).toSignificantDigits(), '0');
      expect(n(null).toSignificantDigits(), '0');
      expect(n(0.000123).toSignificantDigits(), '0.00012');
      expect(() => n(1).toSignificantDigits(digit: 0), throwsArgumentError);
    });

    test('ordinal', () {
      final cases = <num, String>{
        1: '1st',
        2: '2nd',
        3: '3rd',
        4: '4th',
        11: '11th',
        12: '12th',
        13: '13th',
        21: '21st',
        22: '22nd',
        23: '23rd',
        101: '101st',
        111: '111th',
        -1: '-1st',
        -12: '-12th',
      };
      cases.forEach((input, expected) {
        expect(n(input).ordinal, expected, reason: '$input');
      });
      expect(n(null).ordinal, '0');
    });

    test('roman', () {
      final cases = <num, String>{
        1: 'I',
        4: 'IV',
        9: 'IX',
        12: 'XII',
        40: 'XL',
        455: 'CDLV',
        1994: 'MCMXCIV',
        3999: 'MMMCMXCIX',
      };
      cases.forEach((input, expected) {
        expect(n(input).roman, expected, reason: '$input');
        expect(NumbersHelper.fromRomanNumeral(expected), input);
      });
      expect(n(null).roman, '');
      expect(() => n(0).roman, throwsArgumentError);
      expect(() => n(4000).roman, throwsArgumentError);
    });

    test('rounding helpers', () {
      expect(n(2.345).roundWithDigit(1), 2.3);
      expect(n(2.355).roundWithDigit(2), closeTo(2.36, 1e-9));
      expect(n(2.123456789).roundToPrecision(0), 2.0);
      expect(n(2.123456789).roundToPrecision(1), 2.1);
      expect(n(2.123456789).roundToPrecision(2), 2.12);
      expect(n(2.123456789).roundToPrecision(3), 2.123);
      expect(n(null).roundToPrecision(2), 0);
      expect(n(double.nan).roundToPrecision(2), isNaN);
      expect(n(double.infinity).roundToPrecision(2), double.infinity);
      expect(() => n(1).roundToPrecision(-1), throwsArgumentError);
      expect(n(2.789).floorWithDigit(1), 2.7);
      expect(n(-2.71).floorWithDigit(1), -2.8);
    });

    test('twoDigits', () {
      final cases = <num, String>{0: '00', 5: '05', 10: '10', 123: '123'};
      cases.forEach((input, expected) {
        expect(n(input).twoDigits(), expected);
      });
      expect(n(-5).twoDigits(), '-05');
      expect(n(-15).twoDigits(), '-15');
    });

    test('lastDigits', () {
      expect(n(123456).lastDigits(3), 456);
      expect(n(-123456).lastDigits(2), 56);
      expect(n(12).lastDigits(5), 12);
      expect(n(null).lastDigits(2), 0);
      expect(() => n(1).lastDigits(0), throwsArgumentError);
    });

    test('toPrecision', () {
      expect(n(3).toPrecision(), '3');
      expect(n(3.14159).toPrecision(), '3.14');
      expect(n(3.5).toPrecision(), '3.50');
      expect(n(3.14159).toPrecision(3), '3.142');
      expect(n(null).toPrecision(), '0');
    });

    test('count and index lookups', () {
      expect(n(1211).count(1), 3);
      expect(n(111).count(11), 2);
      expect(n(123).count(9), 0);
      expect(n(1211).indexesOf(1), [0, 2, 3]);
      expect(n(1211).indexOfFirst(1), 0);
      expect(n(1211).indexOfLast(1), 3);
      expect(n(1211).indexOfFirst(9), -1);
    });

    test('padding', () {
      expect(n(7).padLeft(3), '007');
      expect(n(7).padRight(3), '700');
      expect(n(7).padLeft(3, ' '), '  7');
    });

    test('digits and numberOfDigits', () {
      expect(n(1205).digits, [1, 2, 0, 5]);
      expect(n(-12.5).digits, [1, 2, 5]);
      expect(n(null).digits, isEmpty);
      expect(n(98765).numberOfDigits, 5);
    });

    test('coerce helpers', () {
      expect(n(10).coerceIn(1, 100), 10);
      expect(n(0).coerceIn(1, 100), 1);
      expect(n(500).coerceIn(1, 100), 100);
      expect(() => n(10).coerceIn(100, 0), throwsArgumentError);
      expect(n(10).coerceAtLeast(5), 10);
      expect(n(10).coerceAtLeast(20), 20);
      expect(n(10).coerceAtMost(5), 5);
      expect(n(10).coerceAtMost(20), 10);
    });
  });

  group('NumTimeConverters', () {
    test('timeAgo', () {
      const day = 86400;
      final cases = <num, String>{
        0: '0 seconds ago',
        1: '1 second ago',
        59: '59 seconds ago',
        60: '1 minute ago',
        90: '1 minute ago',
        7200: '2 hours ago',
        3600: '1 hour ago',
        day: '1 day ago',
        3 * day: '3 days ago',
        8 * day: '1 week ago',
        15 * day: '2 weeks ago',
        31 * day: '1 month ago',
        65 * day: '2 months ago',
        366 * day: '1 year ago',
        800 * day: '2 years ago',
      };
      cases.forEach((seconds, expected) {
        expect(n(seconds).timeAgo(), expected, reason: '$seconds');
      });
      expect(n(90).timeAgo(addAgo: false), '1 minute');
      expect(n(800 * day).timeAgo(addAgo: false), '2 years');
      expect(n(null).timeAgo(), '');
    });

    test('toMonth', () {
      expect(n(1).toMonth(), 'January');
      expect(n(12).toMonth(), 'December');
      expect(n(1).toMonth(style: Abbreviation.semi), 'Jan');
      expect(n(2).toMonth(style: Abbreviation.full), 'Feb');
      expect(n(null).toMonth(), '');
      expect(() => n(0).toMonth(), throwsArgumentError);
      expect(() => n(13).toMonth(), throwsArgumentError);
    });

    test('toDay', () {
      expect(n(1).toDay(), 'Monday');
      expect(n(7).toDay(), 'Sunday');
      expect(n(1).toDay(style: Abbreviation.semi), 'Mon');
      expect(n(1).toDay(style: Abbreviation.full), 'M');
      expect(n(null).toDay(), '');
      expect(() => n(0).toDay(), throwsArgumentError);
      expect(() => n(8).toDay(), throwsArgumentError);
    });

    test('toClockFormat', () {
      expect(n(3661).toClockFormat(), '01:01');
      expect(n(3661).toClockFormat(showSeconds: true), '01:01:01');
      expect(n(0).toClockFormat(showSeconds: true), '00:00:00');
      expect(n(36000 + 59).toClockFormat(showSeconds: true), '10:00:59');
      expect(n(null).toClockFormat(), '00:00');
      expect(() => n(-1).toClockFormat(), throwsArgumentError);
    });

    test('duration getters', () {
      expect(n(5).microseconds, const Duration(microseconds: 5));
      expect(n(5).milliseconds, const Duration(milliseconds: 5));
      expect(n(5).seconds, const Duration(seconds: 5));
      expect(n(5).minutes, const Duration(minutes: 5));
      expect(n(5).hours, const Duration(hours: 5));
      expect(n(5).days, const Duration(days: 5));
      expect(n(2).weeks, const Duration(days: 14));
      expect(n(2).month, const Duration(days: 60));
      expect(n(2).years, const Duration(days: 730));
    });

    test('relative-to-now getters', () {
      DateTime check(DateTime Function() get, Duration offset) {
        final before = DateTime.now();
        final value = get();
        final after = DateTime.now();
        expect(value.isBefore(before.add(offset)), isFalse);
        expect(value.isAfter(after.add(offset)), isFalse);
        return value;
      }

      check(() => n(3).minutesAgo, const Duration(minutes: -3));
      check(() => n(3).minutesAfter, const Duration(minutes: 3));
      check(() => n(3).hoursAgo, const Duration(hours: -3));
      check(() => n(3).hoursAfter, const Duration(hours: 3));
      check(() => n(3).daysAgo, const Duration(days: -3));
      check(() => n(3).daysAfter, const Duration(days: 3));
      check(() => n(1).weeksAgo, const Duration(days: -7));
      check(() => n(1).weeksAfter, const Duration(days: 7));
    });
  });

  group('HumanReadableWords.toWords', () {
    test('integers', () {
      final cases = <num, String>{
        0: 'zero',
        7: 'seven',
        13: 'thirteen',
        20: 'twenty',
        42: 'forty-two',
        100: 'one hundred',
        101: 'one hundred one',
        1000: 'one thousand',
        100000: 'one hundred thousand',
        100100: 'one hundred thousand one hundred',
        1000001: 'one million one',
        13578921:
            'thirteen million five hundred seventy-eight thousand '
            'nine hundred twenty-one',
        -42: 'minus forty-two',
      };
      cases.forEach((input, expected) {
        expect(n(input).toWords(), expected, reason: '$input');
      });
      expect(n(null).toWords(), 'zero');
    });

    test('decimals', () {
      expect(
        n(1234.56).toWords(),
        'one thousand two hundred thirty-four point five six',
      );
      expect(n(0.5).toWords(), 'zero point five');
      expect(n(-0.25).toWords(), 'minus zero point two five');
    });

    test('useAnd', () {
      expect(n(101).toWords(useAnd: true), 'one hundred and one');
      expect(n(100).toWords(useAnd: true), 'one hundred');
      expect(n(100000).toWords(useAnd: true), 'one hundred thousand');
      expect(
        n(1250).toWords(useAnd: true),
        'one thousand two hundred and fifty',
      );
    });
  });

  test('SizeUnit ids are base-1024 exponents', () {
    expect(SizeUnit.values.map((u) => u.id), [0, 1, 2, 3, 4]);
  });
}
