import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Returns [value] typed as `bool?` so the nullable extensions are used.
bool? b(bool? value) => value;

void main() {
  group('MyBoolHelpers', () {
    test('getOr', () {
      expect(b(null).getOr(), isFalse);
      expect(b(null).getOr(true), isTrue);
      expect(b(false).getOr(true), isFalse);
    });

    test('toInt / toggled', () {
      expect([b(true).toInt(), b(false).toInt(), b(null).toInt()], [1, 0, 0]);
      expect(
        [b(true).toggled, b(false).toggled, b(null).toggled],
        [false, true, true],
      );
    });

    test('not', () {
      expect(b(true).not(), isFalse);
      expect(b(false).not(), isTrue);
      expect(b(null).not(), isNull);
    });

    test('and, or and xor follow three-valued logic', () {
      const values = [true, false, null];
      // Expected results for every pair, in the order of [values].
      const and = [
        [true, false, null],
        [false, false, false],
        [null, false, null],
      ];
      const or = [
        [true, true, true],
        [true, false, null],
        [true, null, null],
      ];
      const xor = [
        [false, true, null],
        [true, false, null],
        [null, null, null],
      ];
      for (var i = 0; i < 3; i++) {
        for (var j = 0; j < 3; j++) {
          final (x, y) = (values[i], values[j]);
          expect(b(x).and(y), and[i][j], reason: '$x and $y');
          expect(b(x).or(y), or[i][j], reason: '$x or $y');
          expect(b(x).xor(y), xor[i][j], reason: '$x xor $y');
        }
      }
    });
  });

  group('MyDurationHelpers', () {
    test('inWeeks and inYears cut off the remainder', () {
      expect(const Duration(days: 7).inWeeks, 1);
      expect(const Duration(days: 13).inWeeks, 1);
      expect(const Duration(hours: 23).inWeeks, 0);
      expect(const Duration(days: -8).inWeeks, -1);
      expect(Duration.zero.inWeeks, 0);
      expect(const Duration(days: 364).inYears, 0);
      expect(const Duration(days: 730).inYears, 2);
    });

    test('fromNow and ago', () {
      const offset = Duration(hours: 2);
      final before = DateTime.now();
      final future = offset.fromNow;
      final past = offset.ago;
      final after = DateTime.now();
      expect(future.isBefore(before.add(offset)), isFalse);
      expect(future.isAfter(after.add(offset)), isFalse);
      expect(past.isBefore(before.subtract(offset)), isFalse);
      expect(past.isAfter(after.subtract(offset)), isFalse);
    });

    test('delay and delayThen', () async {
      final sw = Stopwatch()..start();
      expect(await const Duration(milliseconds: 20).delayThen(() => 42), 42);
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(15));
      await const Duration(milliseconds: 1).delay();
      final Future<int> typed = Duration.zero.delayThen(() async => 7);
      expect(await typed, 7);
    });

    test('clamp', () {
      const min = Duration(days: 5);
      const max = Duration(days: 10);
      expect(
        const Duration(days: 10, hours: 12).clamp(min: min, max: max),
        max,
      );
      expect(const Duration(hours: 18).clamp(min: min, max: max), min);
      expect(
        const Duration(days: 7).clamp(min: min, max: max),
        const Duration(days: 7),
      );
      expect(
        const Duration(days: 20).clamp(min: min),
        const Duration(days: 20),
      );
      expect(const Duration(days: 1).clamp(max: max), const Duration(days: 1));
      expect(
        Duration.zero.clamp(
          min: const Duration(days: -5),
          max: const Duration(days: 5),
        ),
        Duration.zero,
      );
    });

    test('isIn* gives exactly the largest whole unit, ignoring the sign', () {
      final cases = <Duration, String>{
        const Duration(days: 400): 'years',
        const Duration(days: 2): 'days',
        const Duration(hours: 3): 'hours',
        const Duration(minutes: 3): 'minutes',
        const Duration(seconds: 3): 'seconds',
        const Duration(milliseconds: 3): 'millis',
        const Duration(minutes: -90): 'hours',
      };
      cases.forEach((d, kind) {
        expect(d.isInYears, kind == 'years', reason: '$d years');
        expect(d.isInDays, kind == 'days', reason: '$d days');
        expect(d.isInHours, kind == 'hours', reason: '$d hours');
        expect(d.isInMinutes, kind == 'minutes', reason: '$d minutes');
        expect(d.isInSeconds, kind == 'seconds', reason: '$d seconds');
        expect(d.isInMillis, kind == 'millis', reason: '$d millis');
      });
    });

    test('hoursPart, minutesPart and secondsPart', () {
      const d = Duration(days: 1, hours: 2, minutes: 3, seconds: 4);
      expect(d.hoursPart, 2);
      expect(d.minutesPart, 3);
      expect(d.secondsPart, 4);
    });

    test('parts keep the sign of a negative duration', () {
      const d = Duration(minutes: -90, seconds: -5);
      expect(d.hoursPart, -1);
      expect(d.minutesPart, -30);
      expect(d.secondsPart, -5);
    });
  });
}
