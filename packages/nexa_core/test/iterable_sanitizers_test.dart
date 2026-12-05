import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('IterableSanitizers2', () {
    test('sortByAsc and sortByDesc', () {
      final words = ['ccc', 'a', 'bb'];
      expect(words.sortByAsc((e) => e.length), ['a', 'bb', 'ccc']);
      expect(words.sortByDesc((e) => e.length), ['ccc', 'bb', 'a']);
      expect(words, ['ccc', 'a', 'bb'], reason: 'source not mutated');
    });
  });

  group('CollectionsExtensions', () {
    test('toMutableSet and intersectSet', () {
      final set = [1, 2, 2].toMutableSet()..add(3);
      expect(set, {1, 2, 3});
      expect([1, 2, 3].intersectSet([2, 3, 4]), {2, 3});
    });

    test('halves', () {
      expect([1, 2, 3, 4, 5].halfLength, 2);
      expect([1, 2, 3, 4, 5].firstHalf(), [1, 2]);
      expect([1, 2, 3, 4, 5].secondHalf(), [3, 4, 5]);
      expect(<int>[].firstHalf(), isEmpty);
    });

    test('takeOnly and drop', () {
      final Iterable<int> data = {1, 2, 3};
      expect(data.takeOnly(2), [1, 2]);
      expect(data.takeOnly(0), isEmpty);
      expect(data.takeOnly(5), [1, 2, 3]);
      expect(data.drop(1), [2, 3]);
      expect(data.drop(0), [1, 2, 3]);
      expect(data.drop(-1), [1, 2, 3]);
      expect(data.drop(3), isEmpty);
    });

    test('mapList', () {
      expect([1, 2].mapList((e) => '$e'), ['1', '2']);
    });

    test('swap on an iterable returns a new list', () {
      final Iterable<int> data = {1, 2, 3};
      expect(data.swap(0, 2), [3, 2, 1]);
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

    test('takeFirst and takeLast', () {
      expect([1, 2, 3, 4, 5].takeFirst(3), [1, 2, 3]);
      expect([1, 2, 3, 4, 5].takeLast(2), [4, 5]);
      expect({1, 2}.takeLast(5), [1, 2]);
    });

    test('firstWhile and lastWhile', () {
      expect([2, 4, 6, 1, 8].firstWhile((e) => e.isEven), [2, 4, 6]);
      expect([1, 3, 5, 6, 8].lastWhile((e) => e.isEven), [6, 8]);
      expect([1].lastWhile((e) => e.isEven), isEmpty);
    });
  });

  group('IterableWhereIndexed', () {
    const data = [10, 11, 12, 13];
    bool evenIndex(int e, int i) => i.isEven;

    test('lazy variants', () {
      expect(data.whereIndexed(evenIndex), [10, 12]);
      expect(data.whereNot((e) => e > 11), [10, 11]);
      expect(data.whereNotIndexed(evenIndex), [11, 13]);
    });

    test('destination variants', () {
      final a = <int>[0];
      data.whereTo(a, (e) => e.isOdd);
      expect(a, [0, 11, 13]);
      final b = <int>[];
      data.whereIndexedTo(b, evenIndex);
      expect(b, [10, 12]);
      final c = <int>[];
      data.whereNotTo(c, (e) => e.isOdd);
      expect(c, [10, 12]);
      final d = <int>[];
      data.whereNotToIndexed(d, evenIndex);
      expect(d, [11, 13]);
    });
  });

  group('IterableFilterNotNull', () {
    test('filters out nulls', () {
      expect([1, null, 2].filterNotNull(), [1, 2]);
      expect(<int?>[null].whereNotNull(), isEmpty);
    });
  });

  group('IterableMapNotNull', () {
    test('mapNotNull and indexed variants', () {
      expect(['1', 'x', '3'].mapNotNull(int.tryParse), [1, 3]);
      expect(['a', 'b'].mapIndexed((i, e) => '$i$e'), ['0a', '1b']);
      expect(['a', 'b', 'c'].mapIndexedNotNull((i, e) => i.isEven ? e : null), [
        'a',
        'c',
      ]);
      expect([1, 2].flatMap((e) => [e, e * 10]), [1, 10, 2, 20]);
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

  group('ListExtension2', () {
    test('indices', () {
      expect(['a', 'b'].firstIndex, 0);
      expect(<int>[].firstIndex, -1);
      expect(['a', 'b'].lastIndex, 1);
      expect(<int>[].lastIndex, -1);
      expect(['a', 'b', 'c'].indices, [0, 1, 2]);
      expect(<int>[].indices, isEmpty);
    });

    test('dropWhile, dropLast, dropLastWhile', () {
      expect([1, 2, 3, 1].dropWhile((e) => e < 3), [3, 1]);
      expect([1, 2].dropWhile((e) => true), isEmpty);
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
      list.updateFirstWhere((e) => e == 2, newElement: 9);
      expect(list, [1, 9, 3, 2]);
      list.updateFirstWhere((e) => e == 2, replaceWith: (e) => -e);
      expect(list, [1, 9, 3, -2]);
      list.updateFirstWhere((e) => e == 1);
      expect(list, [1, 9, 3, -2], reason: 'no replacement given');
      list.updateFirstWhere((e) => e == 42, newElement: 0);
      expect(list, [1, 9, 3, -2]);
    });
  });

  group('IterableSanitizers', () {
    const List<int>? nothing = null;

    test('length of null is zero', () {
      expect(nothing.length, 0);
    });

    test('putIfAbsent', () {
      expect(nothing.putIfAbsent(1), [1]);
      expect([1, 2].putIfAbsent(2), [1, 2]);
      expect([1, 2].putIfAbsent(3), [1, 2, 3]);
      expect([1, 2].putIfAbsent(3, compare: (e) => e > 1), [1, 2]);
    });

    test('toggle', () {
      expect(nothing.toggle(1), [1]);
      expect([1, 2].toggle(2), [1]);
      expect([1, 2].toggle(3), [1, 2, 3]);
    });

    test('reverseIf', () {
      expect([1, 2].reverseIf(true), [2, 1]);
      expect([1, 2].reverseIf(false), [1, 2]);
      expect(nothing.reverseIf(true), isEmpty);
    });

    test('loop and after', () {
      expect([1, 2, 3].loop(4), 2);
      expect([1, 2, 3].loop(-1), 3);
      expect(nothing.loop(0), isNull);
      expect([1, 2, 3].after(1), 2);
      expect([1, 2, 3].after(3), 1);
      expect(nothing.after(1), isNull);
    });

    test('duplicate', () {
      expect(['a', 'b'].duplicate(3), ['a', 'b', 'a', 'b', 'a', 'b']);
      expect(['a', 'b'].duplicate(1), ['a', 'b']);
      expect(['a', 'b'].duplicate(0), isEmpty);
      expect(nothing.duplicate(2), isEmpty);
    });

    test('separateBy and wrapBy', () {
      expect([1, 2, 3].separateBy(0), [1, 0, 2, 0, 3]);
      expect([1, 2].separateBy(0, wrap: true), [0, 1, 0, 2, 0]);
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
      expect(nothing.find((e) => true), isNull);
    });
  });

  group('IterableValidators', () {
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

  group('SetBasics', () {
    const set = {'a', 'b', 'c'};
    const Set<String>? none = null;

    test('isEqualTo', () {
      expect(set.isEqualTo({'b', 'a', 'c'}), isTrue);
      expect(set.isEqualTo({'b', 'a', 'f'}), isFalse);
      expect(set.isEqualTo({'a', 'b'}), isFalse);
      expect(none.isEqualTo(null), isTrue);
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
      final taken = mutable.takeRandom(seed: 7);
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

  group('IterableJoinToString', () {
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
