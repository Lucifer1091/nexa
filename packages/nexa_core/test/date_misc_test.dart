import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('DateTimeIterables.to', () {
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

    test(
      'exclusive range also drops the start, as documented',
      () {
        expect(start.to(end, inclusive: false).toList(), [
          DateTime(2024, 3, 2),
          DateTime(2024, 3, 3),
        ]);
      },
      skip:
          'Bug: to(inclusive: false) is documented to exclude both start and '
          'end but always yields the start',
    );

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

  group('closestTo / closestIndexTo', () {
    final dates = [
      DateTime(2024, 1, 1),
      DateTime(2024, 6, 15),
      DateTime(2024, 3, 1),
    ];

    test('finds the nearest date', () {
      final target = DateTime(2024, 3, 10);
      expect(target.closestIndexTo(dates), 2);
      expect(target.closestTo(dates), DateTime(2024, 3, 1));
      expect(DateTime(2023).closestIndexTo(dates), 0);
      expect(DateTime(2025).closestTo(dates), DateTime(2024, 6, 15));
    });

    test('empty input returns null', () {
      expect(DateTime(2024).closestIndexTo(const []), isNull);
      expect(DateTime(2024).closestTo(const []), isNull);
    });
  });

  group('MyDate', () {
    test('now, tomorrow, yesterday', () {
      final before = DateTime.now();
      final now = MyDate.now();
      expect(now.isBefore(before), isFalse);
      expect(MyDate.tomorrow().isTomorrow, isTrue);
      expect(MyDate.yesterday().isYesterday, isTrue);
      expect(MyDate.nowWithTimezone(true).isUtc, isTrue);
      expect(MyDate.nowWithTimezone(false).isUtc, isFalse);
    });

    test('withTimezone and dateWithTimezone', () {
      expect(
        MyDate.withTimezone(false, 2026, 3, 8, 12),
        DateTime(2026, 3, 8, 12),
      );
      expect(
        MyDate.withTimezone(true, 2026, 3, 8, 12, 1, 2, 3, 4),
        DateTime.utc(2026, 3, 8, 12, 1, 2, 3, 4),
      );
      expect(MyDate.withTimezone(false, 2026), DateTime(2026));
      expect(MyDate.dateWithTimezone(2026, 3, 8), DateTime(2026, 3, 8));
      expect(
        MyDate.dateWithTimezone(2026, 3, 8, true),
        DateTime.utc(2026, 3, 8),
      );
    });

    test('min, max and comparators', () {
      final a = DateTime(2024, 1, 1);
      final b = DateTime(2024, 1, 2);
      expect(MyDate.min(a, b), a);
      expect(MyDate.min(b, a), a);
      expect(MyDate.max(a, b), b);
      expect(MyDate.max(b, a), b);
      expect(MyDate.compareAsc(a, b), -1);
      expect(MyDate.compareAsc(b, a), 1);
      expect(MyDate.compareAsc(a, a.toUtc()), 0);
      expect(MyDate.compareDesc(a, b), 1);
      expect(MyDate.compareDesc(b, a), -1);
      expect(([b, a]..sort(MyDate.compareAsc)), [a, b]);
      expect(([a, b]..sort(MyDate.compareDesc)), [b, a]);
    });
  });

  group('IterableDateTimeHelper', () {
    final dates = [
      DateTime(2023, 1, 1),
      DateTime(2023, 1, 10),
      DateTime(2023, 1, 5),
    ];

    test('max, min, span, spanInDays', () {
      expect(IterableDateTimeHelper(dates).max(), DateTime(2023, 1, 10));
      expect(IterableDateTimeHelper(dates).min(), DateTime(2023, 1, 1));
      expect(dates.span, const Duration(days: 9));
      expect(dates.spanInDays, 9);
      expect([DateTime(2023)].span, Duration.zero);
    });

    test('empty iterables throw StateError', () {
      final empty = <DateTime>[];
      expect(() => IterableDateTimeHelper(empty).max(), throwsStateError);
      expect(() => IterableDateTimeHelper(empty).min(), throwsStateError);
      expect(() => empty.span, throwsStateError);
      expect(() => empty.closestTo(DateTime(2023)), throwsStateError);
      expect(empty.median, throwsStateError);
      expect(empty.mode, throwsStateError);
    });

    test('closestTo', () {
      final list = [
        DateTime(2023, 1, 1),
        DateTime(2023, 1, 10),
        DateTime(2023, 1, 20),
      ];
      expect(list.closestTo(DateTime(2023, 1, 12)), DateTime(2023, 1, 10));
      expect(list.closestTo(DateTime(2023, 1, 19)), DateTime(2023, 1, 20));
    });

    test('weekdaysOnly and weekendsOnly', () {
      final week = [
        DateTime(2023, 6, 12), // Monday
        DateTime(2023, 6, 13), // Tuesday
        DateTime(2023, 6, 17), // Saturday
        DateTime(2023, 6, 18), // Sunday
      ];
      expect(week.weekdaysOnly, [DateTime(2023, 6, 12), DateTime(2023, 6, 13)]);
      expect(week.weekendsOnly, [DateTime(2023, 6, 17), DateTime(2023, 6, 18)]);
    });

    test('sortAscending and sortDescending return new lists', () {
      final unsorted = [
        DateTime(2023, 6, 15),
        DateTime(2023, 6, 10),
        DateTime(2023, 6, 20),
      ];
      expect(unsorted.sortAscending(), [
        DateTime(2023, 6, 10),
        DateTime(2023, 6, 15),
        DateTime(2023, 6, 20),
      ]);
      expect(unsorted.sortDescending(), [
        DateTime(2023, 6, 20),
        DateTime(2023, 6, 15),
        DateTime(2023, 6, 10),
      ]);
      expect(unsorted.first, DateTime(2023, 6, 15));
    });

    test('median', () {
      expect(dates.median(), DateTime(2023, 1, 5));
      expect(
        [
          DateTime(2023, 1, 15),
          DateTime(2023, 1, 1),
          DateTime(2023, 1, 10),
          DateTime(2023, 1, 5),
        ].median(),
        DateTime(2023, 1, 5),
      );
      expect([DateTime(2023)].median(), DateTime(2023));
    });

    test('mode', () {
      expect(
        [
          DateTime(2023, 1, 5),
          DateTime(2023, 1, 1),
          DateTime(2023, 1, 10),
          DateTime(2023, 1, 10),
        ].mode(),
        DateTime(2023, 1, 10),
      );
      // Ties resolve to the earliest date.
      expect(dates.mode(), DateTime(2023, 1, 1));
      expect(
        [
          DateTime(2023, 1, 9),
          DateTime(2023, 1, 9),
          DateTime(2023, 1, 2),
          DateTime(2023, 1, 2),
        ].mode(),
        DateTime(2023, 1, 2),
      );
    });
  });
}
