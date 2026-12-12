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
  group('MyIterableOperators', () {
    test('* repeats the list', () {
      expect([1, 2, 3] * 3, [1, 2, 3, 1, 2, 3, 1, 2, 3]);
      expect([1, 2] * 0, isEmpty);
    });

    test('+ appends and - excludes', () {
      expect([1, 2] + [3], [1, 2, 3]);
      expect([1, 2, 3, 2] - [2], [1, 3]);
      expect([1, 2] * -1, isEmpty);
      expect({1, 2} * 2, [1, 2, 1, 2]);
    });
  });

  group('MyNullableListHelpers', () {
    test('removeEvery removes every occurrence', () {
      final list = [1, 2, 1, 3, 1];
      list.removeEvery(1);
      expect(list, [2, 3]);
      List<int>? nothing;
      nothing.removeEvery(1);
      expect(nothing, isNull);
    });
  });

  group('MyIterableReplace', () {
    test('withoutLast', () {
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

  group('MyListUtils', () {
    test('mergeWith', () {
      expect([1, 2].mergeWith([2, 3]), [1, 2, 2, 3]);
      expect([1, 2].mergeWith([2, 3], unique: true), [1, 2, 3]);
      expect([1].mergeWith([2, 2, 1, 3], unique: true), [
        1,
        2,
        3,
      ], reason: 'duplicates inside other are skipped too');
      expect(
        ['a', 'B'].mergeWith(
          ['b', 'c'],
          unique: true,
          compare: (a, b) => a.toLowerCase() == b.toLowerCase(),
        ),
        ['a', 'B', 'c'],
      );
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
      final self = [1, 2];
      self.clearAndAddAll(self);
      expect(self, [1, 2], reason: 'passing itself keeps the contents');
    });
  });

  group('MyListMutations', () {
    test('addIfNotNull', () {
      final list = <int>[];
      expect(list.addIfNotNull(null), isFalse);
      expect(list.addIfNotNull(1), isTrue);
      expect(list, [1]);
    });
  });

  group('MyIterableExtras', () {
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

  group('MyIterableConcat', () {
    test('prepend and append', () {
      expect([3].prepend([1, 2]), [1, 2, 3]);
      expect([1].append([2, 3]), [1, 2, 3]);
    });

    test('asStream', () async {
      expect(await [1, 2].asStream().toList(), [1, 2]);
    });

    test('partition', () {
      final (evens, odds) = [1, 2, 3, 4, 5].partition((e) => e.isEven);
      expect(evens, [2, 4]);
      expect(odds, [1, 3, 5]);
    });
  });
}
