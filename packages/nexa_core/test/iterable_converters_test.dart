import 'dart:math' as math;

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

enum _Fruit { apple, banana, orange }

class _Person {
  const _Person(this.name, this.age);

  final String name;
  final int age;

  @override
  String toString() => '$name($age)';
}

void main() {
  group('MyNumIterable', () {
    const ints = [3, 1, 4, 1, 5];
    const List<int> empty = [];
    const List<int>? nothing = null;

    test('sum', () {
      expect(ints.sum(), 14);
      expect(empty.sum(), 0);
      expect(nothing.sum(), 0);
      expect([1.5, 2.5].sum(), 4.0);
      expect(<double>[].sum(), isA<double>());
      // The element type is kept, so no cast is needed.
      final int total = ints.sum();
      expect(total, 14);
    });

    test('average', () {
      expect(ints.averageOrNull(), 14 / 5);
      expect(empty.averageOrNull(), isNull);
      expect(nothing.averageOrNull(), isNull);
      expect([2, 4].averageOrNull(), 3.0);
    });

    test('max and min', () {
      final int? max = ints.maxOrNull();
      expect(max, 5);
      expect(empty.maxOrNull(), isNull);
      expect(ints.minOrNull(), 1);
      expect(empty.minOrNull(), isNull);
      expect(nothing.minOrNull(), isNull);
      expect([1.5, 0.5].minOrNull(), 0.5);
    });

    test('maxIndex and minIndex', () {
      expect(ints.maxIndex, 4);
      expect(ints.minIndex, 1, reason: 'first occurrence of the minimum');
      expect(empty.maxIndex, -1);
      expect(empty.minIndex, -1);
    });

    test('product', () {
      expect([1, 2, 3].prod(), 6);
      expect(empty.prod(), 1);
      expect(nothing.prod(), 1);
      expect([0.5, 4.0].prod(), 2.0);
    });

    test('median', () {
      expect([1, 2, 3, 4].median(), 2.5);
      expect([5, 1, 3].median(), 3);
      expect([7].median(), 7);
      expect(empty.median(), isNull);
    });

    test('mode', () {
      expect([1, 2, 2, 3].mode(), [2]);
      expect([1, 1, 2, 2, 3].mode(), unorderedEquals([1, 2]));
      expect(empty.mode(), isNull);
    });

    test('variance and standard deviation (population)', () {
      const data = [2, 4, 4, 4, 5, 5, 7, 9];
      expect(data.variance(), 4.0);
      expect(data.standardDeviation(), 2.0);
      expect(empty.variance(), isNull);
      expect(empty.standardDeviation(), isNull);
    });

    test('percentile', () {
      const data = [50, 10, 40, 20, 30];
      expect(data.percentile(0), 10);
      expect(data.percentile(50), 30);
      expect(data.percentile(100), 50);
      expect(empty.percentile(50), isNull);
      expect(() => empty.percentile(101), throwsRangeError);
      expect(() => data.percentile(-1), throwsRangeError);
      expect(() => data.percentile(101), throwsRangeError);
    });
  });

  group('MyEnumIterable', () {
    test('byName', () {
      expect(_Fruit.values.byNameOrNull('banana'), _Fruit.banana);
      expect(_Fruit.values.byNameOrNull('kiwi'), isNull);
      expect(_Fruit.values.byNameOr('kiwi', _Fruit.apple), _Fruit.apple);
      expect(_Fruit.values.byNameOr('orange', _Fruit.apple), _Fruit.orange);
    });
  });

  group('MyIterableAggregates', () {
    const people = [_Person('Ann', 30), _Person('Bob', 25), _Person('Cid', 40)];
    const List<_Person> noPeople = [];

    test('sumBy, prodBy and averageBy', () {
      expect(people.sumBy((p) => p.age), 95);
      expect([1.5, 2.5].sumBy((e) => e), 4.0);
      expect(noPeople.sumBy((p) => p.age), 0);
      // With R inferred as num, a sum of ints stays an int.
      final num total = people.sumBy((p) => p.age);
      expect(total, isA<int>());
      expect(noPeople.sumBy((p) => p.age), isA<int>());
      expect([2, 3, 4].prodBy((e) => e), 24);
      expect(noPeople.prodBy((p) => p.age), 1);
      expect(people.averageBy((p) => p.age), 95 / 3);
      expect(noPeople.averageBy((p) => p.age), 0.0);
    });

    test('maxBy and minBy', () {
      expect([90, 10, 20, 30].maxBy((e) => e), 90);
      expect([1, 0, 2].minBy((e) => e), 0);
      expect(people.maxBy((p) => p.age)!.name, 'Cid');
      expect(people.minBy((p) => p.age)!.name, 'Bob');
      expect(people.minBy((p) => p.name)!.name, 'Ann');
      expect(
        ['bb', 'a', 'cc'].maxBy((s) => s.length),
        'bb',
        reason: 'first wins a tie',
      );
      expect(
        ['bb', 'a', 'c'].minBy((s) => s.length),
        'a',
        reason: 'first wins a tie',
      );
    });

    test('maxBy and minBy return null for an empty collection', () {
      expect(<int>[].maxBy((e) => e), isNull);
      expect(<int>[].minBy((e) => e), isNull);
      const List<int>? nothing = null;
      expect(nothing.maxBy((e) => e), isNull);
    });

    test('associate, associateBy, associateWith', () {
      expect([1, 2, 3].associate((e) => MapEntry('key_$e', e * 100)), {
        'key_1': 100,
        'key_2': 200,
        'key_3': 300,
      });
      expect(<int>[].associate((e) => MapEntry(e, e)), isEmpty);
      expect(['a', 'ab', 'abc', 'xy'].associateBy((e) => e.length), {
        1: 'a',
        2: 'xy',
        3: 'abc',
      });
      expect(<String>[].associateBy((e) => e.length), isEmpty);
      expect([1, 2, 3].associateWith((e) => e * 1000), {
        1: 1000,
        2: 2000,
        3: 3000,
      });
      expect(<int>[].associateWith((e) => e), isEmpty);
    });

    test('groupBy', () {
      expect([1, 2, 3, 4, 5].groupBy<bool, int>((e) => e.isEven), {
        false: [1, 3, 5],
        true: [2, 4],
      });
      expect(
        people.groupBy<bool, String>(
          (p) => p.age >= 30,
          transform: (p) => p.name,
        ),
        {
          true: ['Ann', 'Cid'],
          false: ['Bob'],
        },
      );
      expect(noPeople.groupBy<int, _Person>((p) => p.age), isEmpty);
    });

    test('distinct and distinctBy', () {
      expect([1, 2, 1, 3, 2].distinct(), [1, 2, 3]);
      expect(['a', 'bb', 'c', 'dd'].distinctBy((e) => e.length), ['a', 'bb']);
      const List<int>? nothing = null;
      expect(nothing.distinctBy((e) => e), isEmpty);
    });

    test('set operations on nullable iterables', () {
      const List<int>? nothing = null;
      expect(nothing.intersect([1]), isEmpty);
      expect(nothing.subtract([1]), isEmpty);
      expect(nothing.union([1, 1]), {1});
    });

    test('count', () {
      const List<int>? nothing = null;
      expect([1, 2, 3].count(), 3);
      expect([1, 2, 3].count((e) => e.isOdd), 2);
      expect(nothing.count(), 0);
    });

    test('onEach', () {
      final seen = <int>[];
      expect([1, 2].onEach(seen.add).toList(), [1, 2]);
      expect(seen, [1, 2]);
      expect(<int>[].onEach(seen.add), isEmpty);
      const List<int>? nothing = null;
      expect(nothing.onEach(seen.add), isEmpty);
    });
  });

  group('MyIterableGetters', () {
    const List<int>? nothing = null;
    const list = [1, 2, 3, 4];

    test('orEmpty and asList', () {
      expect(nothing.orEmpty(), isEmpty);
      expect(list.orEmpty(), list);
      expect(nothing.asList(), isEmpty);
      expect({1, 2}.asList(), [1, 2]);
    });

    test('getOrElse', () {
      expect(list.getOrElse(3, (_) => -1), 4);
      expect(list.getOrElse(-1, (_) => -1), -1);
      expect(nothing.getOrElse(0, (_) => -1), -1);
      expect(
        <int?>[null].getOrElse(0, (_) => 7),
        isNull,
        reason: 'null element kept',
      );
      expect(list.getOrElse(5, (i) => i * 10), 50);
    });

    test('first and last helpers', () {
      expect(['a', 'Test'].firstWhereOrNull((e) => e.length > 1), 'Test');
      expect(['a', 'Test'].firstWhereOrNull((e) => e.length > 5), isNull);
      expect(nothing.firstWhereOrNull((e) => true), isNull);
      expect(list.lastWhereOrNull((e) => e.isOdd), 3);
      expect(list.lastWhereOrNull((e) => e > 9), isNull);
      expect(nothing.lastWhereOrNull((e) => true), isNull);
    });

    test('forEachAsync runs sequentially', () async {
      final order = <int>[];
      await [3, 1, 2].forEachAsync((e) async {
        await Future<void>.delayed(Duration(milliseconds: e));
        order.add(e);
      });
      expect(order, [3, 1, 2]);
      await nothing.forEachAsync((e) => fail('should not be called'));
    });

    test('asyncMap', () async {
      expect(await [1, 2].asyncMap((e) async => e * 2), [2, 4]);
      expect(await nothing.asyncMap((e) => e), isEmpty);
    });

    test('random helpers', () {
      expect(nothing.randomOrNull(), isNull);
      expect([7].randomOrNull(), 7);
      expect(list, contains(list.randomOrNull(math.Random(1))));
      expect(
        list.randomOrNull(math.Random(42)),
        list.randomOrNull(math.Random(42)),
        reason: 'same seed, same pick',
      );
      expect(<int>[].randomOr(-1), -1);
      expect(list, contains(list.randomOr(-1)));
      expect([5].random(), 5);
      expect(list, contains(list.random(math.Random(3))));

      final sub = list.randomSublist(2);
      expect(sub, hasLength(2));
      expect(list, containsAll(sub));
      expect(list.randomSublist(10), unorderedEquals(list));
      expect(nothing.randomSublist(2), isEmpty);
      expect(
        list.randomSublist(2, math.Random(5)),
        list.randomSublist(2, math.Random(5)),
      );
      expect(() => <int>[].random(), throwsStateError);

      final shuffled = list.shuffled(math.Random(1));
      expect(shuffled, unorderedEquals(list));
    });

    test('getRange', () {
      expect({3, 8, 12, 4, 1}.getRange(2, 4).toList(), [12, 4]);
      expect(nothing.getRange(0, 1), isEmpty);
      expect(() => {1, 2}.getRange(1, 5), throwsRangeError);
    });

    test('zip', () {
      expect([2, 3, 4].zip(['dogs', 'birds', 'cats'], (a, b) => '$a $b'), [
        '2 dogs',
        '3 birds',
        '4 cats',
      ]);
      expect([1, 2, 3].zip(['x'], (a, b) => '$a$b'), ['1x']);
      expect(<int>[].zip([1], (a, b) => a + b), isEmpty);
      expect([1].zip(<int>[], (a, b) => a + b), isEmpty);
    });

    test('slice (exclusive end)', () {
      const data = [0, 1, 2, 3, 4];
      expect(data.slice(1), [1, 2, 3, 4]);
      expect(data.slice(1, 3), [1, 2]);
      expect(data.slice(-2), [3, 4]);
      expect(data.slice(0, -2), [0, 1, 2]);
      expect(data.slice(0, 5), data);
      expect({0, 1, 2}.slice(1, 1), isEmpty);
      expect(nothing.slice(0), isEmpty);
      expect(() => data.slice(3, 1), throwsRangeError);
    });

    test('chunks', () {
      expect([1, 2, 3, 4, 5, 6, 7, 8, 9].chunks(2).toList(), [
        [1, 2],
        [3, 4],
        [5, 6],
        [7, 8],
        [9],
      ]);
      expect(nothing.chunks(2), isEmpty);
      expect(<int>[].chunks(2), isEmpty);
      expect(() => [1].chunks(0).toList(), throwsArgumentError);
      expect([1, 2, 3, 4].chunks(2, fill: () => 99).toList(), [
        [1, 2],
        [3, 4],
      ]);
      expect([1, 2, 3].chunks(2, fill: () => 99).toList(), [
        [1, 2],
        [3, 99],
      ]);
      expect({1, 2, 3}.map((e) => e).chunks(2).toList(), [
        [1, 2],
        [3],
      ], reason: 'works on lazy iterables');
    });

    test('chunkWhile and splitWhen', () {
      expect(
        [
          1,
          2,
          4,
          9,
          10,
          11,
          12,
          15,
          16,
          19,
          20,
          21,
        ].chunkWhile((a, b) => a + 1 == b).toList(),
        [
          [1, 2],
          [4],
          [9, 10, 11, 12],
          [15, 16],
          [19, 20, 21],
        ],
      );
      expect(<int>[].chunkWhile((a, b) => true), isEmpty);
      expect([1, 1, 1, 2, 2, 1, 4, 4].splitWhen((a, b) => a != b).toList(), [
        [1, 1, 1],
        [2, 2],
        [1],
        [4, 4],
      ]);
    });

    test('splitWhere drops separators and empty groups', () {
      expect([1, 2, 0, 3, 4, 0, 5].splitWhere((e) => e == 0), [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect([0, 0, 1, 0].splitWhere((e) => e == 0), [
        [1],
      ]);
      expect(<int>[].splitWhere((e) => true), isEmpty);
      expect({1, 0, 2}.splitWhere((e) => e == 0), [
        [1],
        [2],
      ]);
      const List<int>? nothing = null;
      expect(nothing.splitWhere((e) => true), isEmpty);
    });

    test('windowed', () {
      final data = [1, 2, 3, 4, 5];
      expect(data.windowed(3).toList(), [
        [1, 2, 3],
        [2, 3, 4],
        [3, 4, 5],
      ]);
      expect(data.windowed(3, partialWindows: true).toList(), [
        [1, 2, 3],
        [2, 3, 4],
        [3, 4, 5],
        [4, 5],
        [5],
      ]);
      expect(data.windowed(3, step: 2).toList(), [
        [1, 2, 3],
        [3, 4, 5],
      ]);
      expect(data.windowed(2, step: 2).toList(), [
        [1, 2],
        [3, 4],
      ]);
      expect(data.windowed(2, step: 2, partialWindows: true).toList(), [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect(data.windowed(1, step: 3).toList(), [
        [1],
        [4],
      ]);
      expect(<int>[].windowed(2), isEmpty);
      expect(() => data.windowed(0).toList(), throwsArgumentError);
      expect(() => data.windowed(1, step: 0).toList(), throwsArgumentError);
    });

    test('forEachIndexed', () {
      final out = <String>[];
      ['ss', 'tt'].forEachIndexed((i, e) => out.add('$e,$i'));
      <String>{'x'}.forEachIndexed((i, e) => out.add('$e,$i'));
      expect(out, ['ss,0', 'tt,1', 'x,0']);
      nothing.forEachIndexed((i, e) => fail('not called'));
    });
  });
}
