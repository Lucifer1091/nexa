import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('MyDateRanges.to', () {
    final start = DateTime(2024, 3, 1);
    final end = DateTime(2024, 3, 4);

    test('inclusive daily range', () {
      expect(start.to(end).toList(), [
        DateTime(2024, 3, 1),
        DateTime(2024, 3, 2),
        DateTime(2024, 3, 3),
        DateTime(2024, 3, 4),
      ]);
    });

    test('exclusive range drops the end', () {
      expect(start.to(end, inclusive: false).last, DateTime(2024, 3, 3));
      expect(start.to(start, inclusive: false), isEmpty);
      expect(start.to(start).toList(), [start]);
    });

    test('exclusive range also drops the start, as documented', () {
      expect(start.to(end, inclusive: false).toList(), [
        DateTime(2024, 3, 2),
        DateTime(2024, 3, 3),
      ]);
    });

    test('custom step and forceIncludeLast', () {
      final every2 = start.to(end, by: const Duration(days: 2)).toList();
      expect(every2, [DateTime(2024, 3, 1), DateTime(2024, 3, 3)]);
      final forced = start
          .to(end, by: const Duration(days: 2), forceIncludeLast: true)
          .toList();
      expect(forced, [
        DateTime(2024, 3, 1),
        DateTime(2024, 3, 3),
        DateTime(2024, 3, 4),
      ]);
      // No duplicate when the step lands exactly on the end.
      expect(
        start.to(end, by: const Duration(days: 3), forceIncludeLast: true),
        [DateTime(2024, 3, 1), DateTime(2024, 3, 4)],
      );
    });

    test('start after end yields the dates in the range', () {
      expect(end.to(start).toList(), unorderedEquals(start.to(end).toList()));
      expect(
        end.to(start, by: const Duration(days: 2), forceIncludeLast: true),
        unorderedEquals([
          DateTime(2024, 3, 4),
          DateTime(2024, 3, 2),
          DateTime(2024, 3, 1),
        ]),
      );
    });

    test('non-positive step throws', () {
      expect(
        () => start.to(end, by: Duration.zero).toList(),
        throwsArgumentError,
      );
      expect(
        () => start.to(end, by: const Duration(days: -1)).toList(),
        throwsArgumentError,
      );
    });
  });

  group('clamp', () {
    final min = DateTime(2022, 9, 1);
    final max = DateTime(2022, 9, 30);

    test('clamps to the range', () {
      expect(DateTime(2022, 10, 15).clamp(min: min, max: max), max);
      expect(DateTime(2022, 8, 21).clamp(min: min, max: max), min);
      expect(
        DateTime(2022, 9, 15).clamp(min: min, max: max),
        DateTime(2022, 9, 15),
      );
      expect(DateTime(2022, 8, 21).clamp(max: max), DateTime(2022, 8, 21));
      expect(DateTime(2022, 10, 21).clamp(min: min), DateTime(2022, 10, 21));
      expect(DateTime(2022, 10, 21).clamp(), DateTime(2022, 10, 21));
    });
  });

  group('closestTo', () {
    final dates = [
      DateTime(2024, 1, 1),
      DateTime(2024, 6, 15),
      DateTime(2024, 3, 1),
    ];

    test('finds the nearest date', () {
      expect(DateTime(2024, 3, 10).closestTo(dates), DateTime(2024, 3, 1));
      expect(DateTime(2023).closestTo(dates), DateTime(2024, 1, 1));
      expect(DateTime(2025).closestTo(dates), DateTime(2024, 6, 15));
    });

    test('first date wins a tie', () {
      final tie = [DateTime(2024, 1, 1), DateTime(2024, 1, 3)];
      expect(DateTime(2024, 1, 2).closestTo(tie), DateTime(2024, 1, 1));
    });

    test('works with lazy iterables and empty input', () {
      expect(
        DateTime(2024, 6, 1).closestTo(dates.where((d) => d.month > 2)),
        DateTime(2024, 6, 15),
      );
      expect(DateTime(2024).closestTo(const []), isNull);
    });
  });

  group('MyDate', () {
    test('tomorrow and yesterday', () {
      expect(MyDate.tomorrow().isTomorrow, isTrue);
      expect(MyDate.yesterday().isYesterday, isTrue);
    });

    test('min and max', () {
      final a = DateTime(2024, 1, 1);
      final b = DateTime(2024, 1, 2);
      expect(MyDate.min(a, b), a);
      expect(MyDate.min(b, a), a);
      expect(MyDate.max(a, b), b);
      expect(MyDate.max(b, a), b);
    });
  });

  group('MyDateIterable', () {
    final dates = [
      DateTime(2023, 1, 1),
      DateTime(2023, 1, 10),
      DateTime(2023, 1, 5),
    ];

    test('max, min, span', () {
      expect(MyDateIterable(dates).max(), DateTime(2023, 1, 10));
      expect(MyDateIterable(dates).min(), DateTime(2023, 1, 1));
      expect(dates.span, const Duration(days: 9));
      expect([DateTime(2023)].span, Duration.zero);
    });

    test('empty iterables throw StateError', () {
      final empty = <DateTime>[];
      expect(() => MyDateIterable(empty).max(), throwsStateError);
      expect(() => MyDateIterable(empty).min(), throwsStateError);
      expect(() => empty.span, throwsStateError);
    });
  });
}
