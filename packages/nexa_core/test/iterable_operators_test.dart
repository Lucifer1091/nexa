import 'dart:collection';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

class _Item {
  const _Item(this.id, this.label);

  final int id;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is _Item && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);

  @override
  String toString() => '$id:$label';
}

void main() {
  group('GenericListExtensions operators', () {
    test('* repeats the list', () {
      expect([1, 2, 3] * 3, [1, 2, 3, 1, 2, 3, 1, 2, 3]);
      expect([1, 2] * 0, isEmpty);
    });

    test('+ appends and - excludes', () {
      expect([1, 2] + [3], [1, 2, 3]);
      expect([1, 2, 3, 2] - [2], [1, 3]);
    });
  });

  group('ListExt', () {
    test('removeAll removes every occurrence', () {
      final list = [1, 2, 1, 3, 1];
      list.removeAll(1);
      expect(list, [2, 3]);
      List<int>? nothing;
      nothing.removeAll(1);
      expect(nothing, isNull);
    });

    test('separatorEvery', () {
      expect([1, 2, 3].separatorEvery(0), [1, 0, 2, 0, 3]);
      expect([1, 2].separatorEvery(0, start: true, end: true), [0, 1, 0, 2, 0]);
      expect([1].separatorEvery(0, end: true), [1, 0]);
      expect(<int>[].separatorEvery(0), isEmpty);
    });

    test('divideListByFunction', () {
      expect([1, 2, 0, 3, 4, 0, 5].divideListByFunction((e) => e == 0), [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect([0, 0, 1].divideListByFunction((e) => e == 0), [
        [1],
      ]);
      expect(<int>[].divideListByFunction((e) => true), isEmpty);
    });

    test('divideListByRange', () {
      expect([1, 2, 3, 4, 5].divideListByRange(2), [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect([1, 2].divideListByRange(5), [
        [1, 2],
      ]);
      const List<int>? nothing = null;
      expect(nothing.divideListByRange(2), isNull);
      expect(() => [1].divideListByRange(0), throwsArgumentError);
    });
  });

  group('IterableSC', () {
    test('withoutFirst and withoutLast', () {
      expect([1, 2, 3].withoutFirst(), [2, 3]);
      expect(<int>[].withoutFirst(), isEmpty);
      expect([1, 2, 3].withoutLast(), [1, 2]);
      expect([1].withoutLast(), isEmpty);
      expect(<int>[].withoutLast(), isEmpty);
    });

    test('replaceWhere / replaceFirstWhere / replaceLastWhere', () {
      final Iterable<int> data = {1, 2, 3};
      expect(data.replaceWhere((n) => n < 3, 0), [0, 0, 3]);
      expect([1, 2, 3].replaceFirstWhere((n) => n < 3, 0), [0, 2, 3]);
      expect([1, 2, 3].replaceFirstWhere((n) => n > 5, 0), [1, 2, 3]);
      expect([1, 2, 3].replaceLastWhere((n) => n < 3, 0), [1, 0, 3]);
      expect([1, 2, 3].replaceLastWhere((n) => n > 5, 0), [1, 2, 3]);
    });
  });

  group('ListUtils', () {
    test('mergeWith', () {
      expect([1, 2].mergeWith([2, 3]), [1, 2, 2, 3]);
      expect([1, 2].mergeWith([2, 3], unique: true), [1, 2, 3]);
      expect(
        ['a', 'B'].mergeWith(
          ['b', 'c'],
          unique: true,
          compare: (a, b) => a.toLowerCase() == b.toLowerCase(),
        ),
        ['a', 'B', 'c'],
      );
    });

    test('toMap', () {
      expect(['a', 'bb'].toMap((e) => e, (e) => e.length), {'a': 1, 'bb': 2});
    });

    test('compact removes nulls and empty values', () {
      expect(
        <Object?>[
          null,
          '',
          'x',
          <int>[],
          [1],
          <String, int>{},
          {'k': 1},
          0,
        ].compact(),
        [
          'x',
          [1],
          {'k': 1},
          0,
        ],
      );
    });

    test('clearAndAddAll', () {
      final list = [1, 2];
      list.clearAndAddAll([3]);
      expect(list, [3]);
      final empty = <int>[];
      empty.clearAndAddAll([]);
      expect(empty, isEmpty);
    });

    test('sortByAscending / sortByDescending', () {
      expect([3, 1, 2].sortByAscending((e) => e), [1, 2, 3]);
      expect(['b', 'a'].sortByAscending((e) => e), ['a', 'b']);
      expect([true, false].sortByAscending((e) => e), [false, true]);
      expect(
        [DateTime(2024, 3, 15), DateTime(2024, 1, 1)].sortByAscending((e) => e),
        [DateTime(2024, 1, 1), DateTime(2024, 3, 15)],
      );
      expect(
        [const Duration(seconds: 2), Duration.zero].sortByAscending((e) => e),
        [Duration.zero, const Duration(seconds: 2)],
      );
      expect(<int?>[2, null, 1].sortByAscending((e) => e), [
        1,
        2,
        null,
      ], reason: 'nulls go last');
      expect([3, 1, 2].sortByDescending((e) => e), [3, 2, 1]);
      final original = [2, 1];
      original.sortByAscending((e) => e);
      expect(original, [2, 1], reason: 'returns a new list');
    });

    test('joinBy', () {
      expect([1, 2, 3].joinBy('-'), '1-2-3');
      expect(
        [1, 2].joinBy(', ', prefix: '[', suffix: ']', transform: (e) => 'n$e'),
        '[n1, n2]',
      );
      expect(<int>[].joinBy(',', prefix: '(', suffix: ')'), '()');
    });

    test('takeWhile and takeIf', () {
      expect(ListUtils([1, 2, 5, 1]).takeWhile((e) => e < 3), [1, 2]);
      expect([1, 2, 5, 1].takeIf((e) => e < 3), [1, 2, 1]);
    });
  });

  group('ListExtensions1', () {
    test('copyWith variants leave the original untouched', () {
      final list = [1, 2, 1];
      expect(list.copyWith(3), [1, 2, 1, 3]);
      expect(list.copyWithAll([4, 5]), [1, 2, 1, 4, 5]);
      expect(list.copyWithReplace(1, 9), [9, 2, 9]);
      expect(list.copyWithReplace(7, 9), [1, 2, 1]);
      expect(list.copyWithInsertAll(1, [7, 8]), [1, 7, 8, 2, 1]);
      expect(() => list.copyWithInsertAll(9, [0]), throwsRangeError);
      expect(list.copyWithReplaceWhere((e) => e > 1, 0), [1, 0, 1]);
      expect(list, [1, 2, 1]);
    });

    test('replaceWhere mutates all matches', () {
      final list = [1, 2, 3];
      expect(list.replaceWhere((e) => e.isOdd, 0), isTrue);
      expect(list, [0, 2, 0]);
      expect(list.replaceWhere((e) => e > 9, 0), isFalse);
    });

    test('addIfNotNull', () {
      final list = <int>[];
      expect(list.addIfNotNull(null), isFalse);
      expect(list.addIfNotNull(1), isTrue);
      expect(list, [1]);
    });
  });

  group('FicIterableExtension', () {
    const primes = [2, 3, 5, 7, 11];

    test('restrict', () {
      expect(primes.restrict(4, orElse: -1), -1);
      expect(primes.restrict(7, orElse: -1), 7);
      expect(primes.restrict(null, orElse: -1), -1);
    });

    test('findDuplicates', () {
      expect([1, 2, 1, 3, 2, 1].findDuplicates(), {1, 2});
      expect(primes.findDuplicates(), isEmpty);
    });

    test('whereNoDuplicates', () {
      expect([1, 2, 1, 3, 2].whereNoDuplicates(), [1, 2, 3]);
      expect(<int?>[1, null, 1, null].whereNoDuplicates(), [1, null]);
      expect(<int?>[1, null, 1].whereNoDuplicates(removeNulls: true), [1]);
      expect(
        ['a', 'B', 'A', 'b'].whereNoDuplicates(by: (e) => e.toLowerCase()),
        ['a', 'B'],
      );
      expect(
        <String?>[
          'a',
          null,
          'A',
        ].whereNoDuplicates(by: (e) => e!.toLowerCase(), removeNulls: true),
        ['a'],
      );
      var processed = 0;
      final lazy = Iterable<int>.generate(1000, (i) {
        processed++;
        return i % 10;
      }).whereNoDuplicates().take(3).toList();
      expect(lazy, [0, 1, 2]);
      expect(processed, lessThan(10), reason: 'evaluates lazily');
    });

    test('updateById', () {
      const items = [_Item(1, 'a'), _Item(2, 'b'), _Item(1, 'c')];
      expect(
        items.updateById([
          const _Item(1, 'x'),
          const _Item(3, 'new'),
          const _Item(1, 'y'),
        ], (e) => e.id),
        [
          const _Item(1, 'y'),
          const _Item(2, 'b'),
          const _Item(1, 'c'),
          const _Item(3, 'new'),
        ],
      );
    });
  });

  group('IterableMinus', () {
    test('exceptElement, prepend, append', () {
      expect([1, 2, 1].exceptElement(1), [2]);
      expect([3].prepend([1, 2]), [1, 2, 3]);
      expect([2].prependElement(1), [1, 2]);
      expect([1].append([2, 3]), [1, 2, 3]);
      expect([1].appendElement(2), [1, 2]);
    });

    test('union keeps order and drops duplicates', () {
      expect([3, 1, 3].union([2, 1, 4]).toList(), [3, 1, 2, 4]);
    });

    test('conversions', () async {
      expect([1, 2].toIterable(), [1, 2]);
      expect(await [1, 2].asStream().toList(), [1, 2]);
      final set = [1, 1, 2].toHashSet();
      expect(set, isA<HashSet<int>>());
      expect(set, {1, 2});
    });

    test('partition', () {
      expect([1, 2, 3, 4, 5].partition((e) => e.isEven), [
        [2, 4],
        [1, 3, 5],
      ]);
    });
  });
}
