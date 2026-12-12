import 'dart:math' as math;

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('MyIterableSorting', () {
    test('sortByAsc and sortByDesc', () {
      final words = ['ccc', 'a', 'bb'];
      expect(words.sortByAsc((e) => e.length), ['a', 'bb', 'ccc']);
      expect(words.sortByDesc((e) => e.length), ['ccc', 'bb', 'a']);
      expect(words, ['ccc', 'a', 'bb'], reason: 'source not mutated');
    });

    test('sortByAsc and sortByDesc accept num keys and put nulls last', () {
      final values = <int?>[2, null, 3, 1];
      expect(values.sortByAsc((e) => e), [1, 2, 3, null]);
      expect(values.sortByDesc((e) => e), [3, 2, 1, null]);
      expect([1.5, 0.5].sortByAsc((e) => e), [0.5, 1.5]);
      expect([DateTime(2024, 3), DateTime(2024)].sortByAsc((e) => e), [
        DateTime(2024),
        DateTime(2024, 3),
      ]);
    });
  });

  group('MyIterableSlices', () {
    test('halves', () {
      expect([1, 2, 3, 4, 5].halfLength, 2);
      expect([1, 2, 3, 4, 5].firstHalf(), [1, 2]);
      expect([1, 2, 3, 4, 5].secondHalf(), [3, 4, 5]);
      expect(<int>[].firstHalf(), isEmpty);
    });

    test('subtract keeps the original order', () {
      expect([1, 2, 3, 4, 5, 6].subtract([4, 5, 6]).toList(), [1, 2, 3]);
    });

    test('toStack', () {
      final stack = [1, 2, 3, 4].toStack();
      expect(stack.pop(), 4);
      stack.push(5);
      expect(stack.peek, 5);
    });

    test('reversed works for any iterable', () {
      expect({1, 2, 3}.reversed.toList(), [3, 2, 1]);
    });

    test('takeLast', () {
      expect([1, 2, 3, 4, 5].takeLast(2), [4, 5]);
      expect({1, 2}.takeLast(5), [1, 2]);
      expect([1, 2].takeLast(0), isEmpty);
      expect(() => [1].takeLast(-1), throwsRangeError);
    });

    test('lastWhile', () {
      expect([1, 3, 5, 6, 8].lastWhile((e) => e.isEven), [6, 8]);
      expect([1].lastWhile((e) => e.isEven), isEmpty);
    });
  });

  group('MyIterableWhere', () {
    const data = [10, 11, 12, 13];
    bool evenIndex(int i, int e) => i.isEven;

    test('lazy variants', () {
      expect(data.whereIndexed(evenIndex), [10, 12]);
      expect(data.whereNotIndexed(evenIndex), [11, 13]);
    });
  });

  group('MyIterableMapping', () {
    test('mapNotNull and indexed variants', () {
      expect(['1', 'x', '3'].mapNotNull(int.tryParse), [1, 3]);
      expect(['a', 'b'].mapIndexed((i, e) => '$i$e'), ['0a', '1b']);
      expect(['a', 'b', 'c'].mapIndexedNotNull((i, e) => i.isEven ? e : null), [
        'a',
        'c',
      ]);
    });

    test('cycle', () {
      expect([1, 2].cycle(2).toList(), [1, 2, 1, 2]);
      expect([1, 2].cycle(1).toList(), [1, 2]);
      expect([1, 2].cycle().take(5).toList(), [1, 2, 1, 2, 1]);
      expect(<int>[].cycle(3), isEmpty);
      expect(<int>[].cycle(), isEmpty);
    });

    test('cycle(0) iterates zero times', () {
      expect([1, 2].cycle(0), isEmpty);
    });

    test('intersect keeps order of this and dedupes', () {
      expect([3, 1, 2, 3].intersect([2, 3]).toList(), [3, 2]);
    });

    test('except', () {
      expect([1, 2, 3, 2].except([2]), [1, 3]);
    });
  });

  group('MyListHelpers', () {
    test('lastIndex', () {
      expect(['a', 'b'].lastIndex, 1);
      expect(<int>[].lastIndex, -1);
    });

    test('dropLast, dropLastWhile', () {
      expect([1, 2, 3].dropLast(0), [1, 2, 3]);
      expect([1, 2, 3].dropLast(1), [1, 2]);
      expect([1, 2, 3].dropLast(2), [1]);
      expect([1, 2, 3].dropLast(5), isEmpty);
      expect(() => [1].dropLast(-1), throwsArgumentError);
      expect([1, 2, 3, 4].dropLastWhile((e) => e > 2), [1, 2]);
      expect([3, 4].dropLastWhile((e) => e > 2), isEmpty);
    });

    test('swap mutates in place', () {
      final list = [1, 2, 3, 4]..swap(0, 2);
      expect(list, [3, 2, 1, 4]);
    });

    test('updateFirstWhere replaces only the first match', () {
      final list = [1, 2, 3, 2];
      expect(list.updateFirstWhere((e) => e == 2, (e) => -e), isTrue);
      expect(list, [1, -2, 3, 2]);
      expect(list.updateFirstWhere((e) => e == 42, (e) => 0), isFalse);
      expect(list, [1, -2, 3, 2]);
    });

    test('updateFirstWhere can store null', () {
      final list = <int?>[1, 2];
      list.updateFirstWhere((e) => e == 1, (e) => null);
      expect(list, [null, 2]);
    });

    test('updateWhere replaces every match', () {
      final list = [1, 2, 3];
      expect(list.updateWhere((e) => e.isOdd, (e) => 0), isTrue);
      expect(list, [0, 2, 0]);
      expect(list.updateWhere((e) => e > 9, (e) => 0), isFalse);
    });
  });

  group('MyIterableSanitizers', () {
    const List<int>? nothing = null;

    test('length of null is zero', () {
      expect(nothing.length, 0);
    });

    test('withIfAbsent', () {
      expect(nothing.withIfAbsent(1), [1]);
      expect([1, 2].withIfAbsent(2), [1, 2]);
      expect([1, 2].withIfAbsent(3), [1, 2, 3]);
      expect([1, 2].withIfAbsent(3, compare: (e) => e > 1), [1, 2]);
    });

    test('withIfAbsent always returns a new list', () {
      final original = [1, 2];
      final same = original.withIfAbsent(2);
      expect(identical(same, original), isFalse);
      same.add(9);
      expect(original, [1, 2]);
    });

    test('withToggled', () {
      expect(nothing.withToggled(1), [1]);
      expect([1, 2].withToggled(2), [1]);
      expect([1, 2].withToggled(3), [1, 2, 3]);
      expect([1, 2, 1].withToggled(1), [2, 1], reason: 'first only');
    });

    test('loop and after', () {
      expect([1, 2, 3].loop(4), 2);
      expect([1, 2, 3].loop(-1), 3);
      expect(nothing.loop(0), isNull);
      expect([1, 2, 3].after(1), 2);
      expect([1, 2, 3].after(3), 1);
      expect(nothing.after(1), isNull);
      expect([1, 2, 3].after(9), isNull, reason: 'value not found');
    });

    test('separateBy and wrapBy', () {
      expect([1, 2, 3].separateBy(0), [1, 0, 2, 0, 3]);
      expect([1, 2].separateBy(0, start: true, end: true), [0, 1, 0, 2, 0]);
      expect([1].separateBy(0, end: true), [1, 0]);
      expect(<int>[].separateBy(0, start: true), isEmpty);
      expect(nothing.separateBy(0), isEmpty);
      expect([1].wrapBy(0), [0, 1, 0]);
      expect(nothing.wrapBy(0), isEmpty);
    });

    test('find', () {
      const numbers = [1, 2, 3, 4, 5];
      expect(numbers.find((e) => e.isEven), 2);
      expect(numbers.find((e) => e.isEven, start: 2), 4);
      expect(numbers.find((e) => e.isEven, start: 1, end: 4), 2);
      expect(numbers.find((e) => e == 5, end: 3), isNull);
      expect(numbers.find((e) => e == 1, start: -3), 1);
      expect(numbers.find((e) => e == 5, end: 99), 5);
      expect(numbers.find((e) => e > 9), isNull);
      expect(numbers.find((e) => true, start: 3, end: 1), isNull);
      expect(numbers.find((e) => true, start: 10), isNull);
      expect(nothing.find((e) => true), isNull);
    });
  });

  group('MyIterableValidators', () {
    const List<int>? nothing = null;

    test('isBlank, isNotBlank, isSingle', () {
      expect(nothing.isBlank, isTrue);
      expect(<int>[].isBlank, isTrue);
      expect([1].isBlank, isFalse);
      expect([1].isNotBlank, isTrue);
      expect([1].isSingle, isTrue);
      expect([1, 2].isSingle, isFalse);
      expect(<int>[].isSingle, isFalse);
      expect(nothing.isSingle, isFalse);
    });

    test('isSingle counts a single null element', () {
      expect(<int?>[null].isSingle, isTrue);
    });

    test('none and one', () {
      expect([1, 2].none((e) => e > 5), isTrue);
      expect([1, 2].none((e) => e > 1), isFalse);
      expect(nothing.none((e) => true), isTrue);
      expect([1, 2, 3].one((e) => e == 2), isTrue);
      expect([1, 2, 3].one((e) => e > 4), isFalse);
      expect([1, 2, 3].one((e) => e > 1), isFalse);
      expect(nothing.one((e) => true), isFalse);
    });

    test('anyType', () {
      expect(<Object>[1, 'a'].anyType<String>(), isTrue);
      expect(<Object>[1, 2].anyType<String>(), isFalse);
      const List<Object>? none = null;
      expect(none.anyType<String>(), isFalse);
    });

    test('containsAll, containsNone, containsAny', () {
      expect([1, 2, 3].containsAll([1, 3]), isTrue);
      expect([1, 2, 3].containsAll([1, 4]), isFalse);
      expect([1, 2, 3].containsAll(null), isFalse);
      expect(nothing.containsAll([1]), isFalse);
      expect([1, 2].containsNone([3, 4]), isTrue);
      expect([1, 2].containsNone([2]), isFalse);
      expect([1, 2].containsNone(null), isTrue);
      expect([1, 2].containsAny([5, 2]), isTrue);
      expect([1, 2].containsAny([5]), isFalse);
      expect([1, 2].containsAny(null), isFalse);
      expect(nothing.containsAny([1]), isFalse);
      expect(nothing.containsNone([1]), isTrue);
      expect([1, 2].containsAll([]), isTrue);
      expect({1, 2}.containsAll([2, 1, 2]), isTrue);
    });

    test('contentEquals', () {
      final list = [1, 2];
      expect(list.contentEquals(list), isTrue);
      expect([1, 2].contentEquals([1, 2]), isTrue);
      expect([1, 2].contentEquals([2, 1]), isFalse);
      expect([1, 2].contentEquals([1]), isFalse);
      expect([1].contentEquals([1, 2]), isFalse);
      expect([1].contentEquals(null), isFalse);
      expect(nothing.contentEquals([1]), isFalse);
      expect(
        ['a', 'B'].contentEquals(['A', 'b'], (a, b) {
          return a.toLowerCase() == b.toLowerCase();
        }),
        isTrue,
      );
      expect(['a'].contentEquals(['b'], (a, b) => a == b), isFalse);
      expect(['a'].contentEquals(['a', 'b'], (a, b) => a == b), isFalse);
    });

    test('startsWith', () {
      expect([1, 2, 3].startsWith([]), isTrue);
      expect([1, 2, 3].startsWith([1]), isTrue);
      expect([1, 2, 3].startsWith([1, 2, 3]), isTrue);
      expect([1, 2, 3].startsWith([1, 2, 3, 4]), isFalse);
      expect([1, 2, 3].startsWith([2, 3]), isFalse);
      expect(nothing.startsWith([1]), isFalse);
    });
  });

  group('MySetHelpers', () {
    const set = {'a', 'b', 'c'};
    const Set<String>? none = null;

    test('isEqualTo', () {
      expect(set.isEqualTo({'b', 'a', 'c'}), isTrue);
      expect(set.isEqualTo({'b', 'a', 'f'}), isFalse);
      expect(set.isEqualTo({'a', 'b'}), isFalse);
      expect(none.isEqualTo(null), isTrue);
      expect(none.isEqualTo(<String>{}), isTrue, reason: 'null is empty');
      expect(<int?>{1, null}.isEqualTo(<int?>{null, 1}), isTrue);
      expect(set.isEqualTo(null), isFalse);
    });

    test('isDisjointWith and isIntersectingWith', () {
      expect(set.isDisjointWith({'d', 'e'}), isTrue);
      expect(set.isDisjointWith({'d', 'b'}), isFalse);
      expect(none.isDisjointWith({'a'}), isTrue);
      expect(set.isIntersectingWith({'d', 'b'}), isTrue);
      expect(set.isIntersectingWith({'d'}), isFalse);
      expect(set.isIntersectingWith(null), isFalse);
    });

    test('subset and superset', () {
      expect(set.isSubsetOf({'a', 'b', 'c', 'd'}), isTrue);
      expect(set.isSubsetOf({'a', 'b', 'c'}), isTrue);
      expect(set.isSubsetOf({'a', 'b', 'f'}), isFalse);
      expect(set.isSubsetOf(null), isFalse);
      expect(none.isSubsetOf(null), isTrue);
      expect(set.isSupersetOf({'a', 'b'}), isTrue);
      expect(set.isSupersetOf(null), isTrue);
      expect(set.isSupersetOf({'a', 'b', 'c'}), isTrue);
      expect(set.isSupersetOf({'a', 'b', 'f'}), isFalse);
      expect(none.isSupersetOf(<String>{}), isTrue);
      expect(none.isSupersetOf({'a'}), isFalse);
    });

    test('strict subset and superset', () {
      expect(set.isStrictSubsetOf({'a', 'b', 'c', 'd'}), isTrue);
      expect(set.isStrictSubsetOf({'a', 'b', 'c'}), isFalse);
      expect(set.isStrictSubsetOf({'a', 'b', 'f'}), isFalse);
      expect(<String>{}.isStrictSubsetOf({'a'}), isTrue);
      expect(<String>{}.isStrictSubsetOf(<String>{}), isFalse);
      expect(set.isStrictSupersetOf({'a', 'b'}), isTrue);
      expect(set.isStrictSupersetOf({'a', 'b', 'c'}), isFalse);
      expect(set.isStrictSupersetOf({'a', 'b', 'f'}), isFalse);
      expect(none.isStrictSupersetOf(<String>{}), isFalse);
    });

    test('takeRandom removes the element it returns', () {
      final mutable = {1, 2, 3};
      final taken = mutable.takeRandom(math.Random(7));
      expect({1, 2, 3}, contains(taken));
      expect(mutable, hasLength(2));
      expect(mutable, isNot(contains(taken)));
      expect(<int>{}.takeRandom(), isNull);
    });

    test('classify', () {
      expect({'aaa', 'bbb', 'cc', 'a', 'bb'}.classify<int>((e) => e.length), {
        1: {'a'},
        2: {'cc', 'bb'},
        3: {'aaa', 'bbb'},
      });
      expect(none.classify<int>((e) => e.length), isEmpty);
    });
  });

  group('MyIterableJoin', () {
    test('default separator', () {
      expect([1, 2, 3].joinToString(), '1, 2, 3');
      expect(<int>[].joinToString(), '');
    });

    test('transform and custom separator', () {
      expect(
        [1, 2].joinToString(separator: '|', transform: (e) => 'n$e'),
        'n1|n2',
      );
    });

    test('prefix and postfix wrap the whole string', () {
      expect([1, 2, 3].joinToString(prefix: '[', postfix: ']'), '[1, 2, 3]');
      expect(<int>[].joinToString(prefix: '[', postfix: ']'), '[]');
    });

    test('limit appends the truncated marker', () {
      expect([1, 2, 3, 4].joinToString(limit: 2), '1, 2, ...');
      expect([1, 2].joinToString(limit: 2), '1, 2');
      expect(
        [
          1,
          2,
          3,
        ].joinToString(limit: 1, truncated: '…', prefix: '<', postfix: '>'),
        '<1, …>',
      );
    });
  });
}
