import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Returns [value] typed as `bool?` so the nullable extensions are used.
bool? b(bool? value) => value;

void main() {
  group('BooleanExtensions', () {
    test('getOr / isTrue / isFalse', () {
      expect(b(null).getOr(), isFalse);
      expect(b(null).getOr(true), isTrue);
      expect(b(false).getOr(true), isFalse);
      expect(b(true).isTrue, isTrue);
      expect(b(null).isTrue, isFalse);
      expect(b(false).isFalse, isTrue);
      expect(b(null).isFalse, isFalse);
    });

    test('toInt / binary / toggle', () {
      expect([b(true).toInt, b(false).toInt, b(null).toInt], [1, 0, 0]);
      expect(
        [b(true).binary, b(false).binary, b(null).binary],
        ['1', '0', '0'],
      );
      expect(
        [b(true).toggle, b(false).toggle, b(null).toggle],
        [false, true, true],
      );
    });

    test('tri-state logic', () {
      expect(b(true).not(), isFalse);
      expect(b(false).not(), isTrue);
      expect(b(null).not(), isNull);

      expect(b(true).and(true), isTrue);
      expect(b(true).and(false), isFalse);
      expect(b(null).and(true), isNull);
      expect(b(true).and(null), isNull);

      expect(b(true).or(false), isTrue);
      expect(b(false).or(false), isFalse);
      expect(b(null).or(false), isNull);

      expect(b(true).xor(false), isTrue);
      expect(b(true).xor(true), isFalse);
      expect(b(null).xor(true), isNull);
    });

    test('randomBool returns a bool', () {
      final seen = {for (var i = 0; i < 200; i++) randomBool()};
      expect(seen, {true, false});
    });
  });

  group('DurationTimeExtension', () {
    test('times and divide', () {
      expect(const Duration(minutes: 15).times(4), const Duration(hours: 1));
      expect(const Duration(hours: 1).divide(4), const Duration(minutes: 15));
      expect(() => const Duration(hours: 1).divide(0), throwsA(anything));
    });

    test('inWeeks rounds up, inYears rounds down', () {
      expect(const Duration(days: 7).inWeeks, 1);
      expect(const Duration(days: 8).inWeeks, 2);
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

    test('delay', () async {
      final sw = Stopwatch()..start();
      expect(await const Duration(milliseconds: 20).delay(() => 42), 42);
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(15));
      await const Duration(milliseconds: 1).delay<void>();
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

    test('isIn* classification', () {
      final cases = <Duration, String>{
        const Duration(days: 400): 'years',
        const Duration(days: 2): 'days',
        const Duration(hours: 3): 'hours',
        const Duration(minutes: 3): 'minutes',
        const Duration(seconds: 3): 'seconds',
        const Duration(milliseconds: 3): 'millis',
      };
      cases.forEach((d, kind) {
        expect(d.isInYears, kind == 'years', reason: '$d years');
        expect(d.isInDays, kind == 'years' || kind == 'days', reason: '$d');
        expect(d.isInHours, kind == 'hours', reason: '$d hours');
        expect(d.isInMinutes, kind == 'minutes', reason: '$d minutes');
        expect(d.isInSeconds, kind == 'seconds', reason: '$d seconds');
        expect(d.isInMillis, kind == 'millis', reason: '$d millis');
      });
    });

    test('absolute components', () {
      const d = Duration(days: 1, hours: 2, minutes: 3, seconds: 4);
      expect(d.absoluteHours, 2);
      expect(d.absoluteMinutes, 3);
      expect(d.absoluteSeconds, 4);
    });

    test('constants', () {
      expect(DurationTimeExtension.daysPerWeek, 7);
      expect(DurationTimeExtension.nanosecondsPerMicrosecond, 1000);
    });
  });
}
