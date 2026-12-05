import 'dart:collection';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('MapUtils', () {
    test('contains checks key and value', () {
      final map = {'a': 1, 'b': null};
      expect(map.contains('a', 1), isTrue);
      expect(map.contains('a', 2), isFalse);
      expect(map.contains('b', null), isTrue);
      expect(map.contains('z', null), isFalse);
    });

    test('removeExact', () {
      final map = {'a': 1, 'b': 2};
      expect(map.removeExact(key: 'a', value: 2), isFalse);
      expect(map.removeExact(key: 'a', value: 1), isTrue);
      expect(map, {'b': 2});
      expect(map.removeExact(key: 'z', value: null), isFalse);
    });

    test('prefix and suffix keys/values', () {
      const map = {'a': 1, 'b': 2};
      expect(map.prefixKeys('x_'), {'x_a': 1, 'x_b': 2});
      expect(map.suffixKeys(0), {'a0': 1, 'b0': 2});
      expect(map.prefixValues('#'), {'a': '#1', 'b': '#2'});
      expect(map.suffixValues('px'), {'a': '1px', 'b': '2px'});
    });

    test('case conversions', () {
      const keys = {'first name': 1};
      expect(keys.capitalizeKeys(), {'First name': 1});
      expect(keys.camelCaseKeys(), {'firstName': 1});
      expect(keys.snakeCaseKeys(), {'first_name': 1});
      expect(keys.kebabCaseKeys(), {'first-name': 1});

      const values = {1: 'hello world'};
      expect(values.capitalizeValues(), {1: 'Hello world'});
      expect(values.camelCaseValues(), {1: 'helloWorld'});
      expect(values.snakeCaseValues(), {1: 'hello_world'});
      expect(values.kebabCaseValues(), {1: 'hello-world'});
    });

    test('filter and reject', () {
      const map = {'a': 1, 'b': 2, 'c': 3};
      expect(map.filter((k, v) => v.isOdd), {'a': 1, 'c': 3});
      expect(map.reject((k, v) => v.isOdd), {'b': 2});
    });

    test('filterNull and filterEmpty', () {
      const map = <String, Object?>{'a': 1, 'b': null, 'c': '', 'd': 'x'};
      expect(map.filterNull(), {'a': 1, 'c': '', 'd': 'x'});
      expect(map.filterEmpty(), {'a': 1, 'd': 'x'});
    });

    test('shift removes and returns the first entry', () {
      final map = {'a': 1, 'b': 2};
      final entry = map.shift()!;
      expect((entry.key, entry.value), ('a', 1));
      expect(map, {'b': 2});
      expect(<String, int>{}.shift(), isNull);
    });

    test('filter and reject by keys/values', () {
      const map = {'a': 1, 'b': 2, 'c': 3};
      expect(map.filterKeys(['a', 'c', 'z']), {'a': 1, 'c': 3});
      expect(map.filterValues([2]), {'b': 2});
      expect(map.rejectKeys(['a']), {'b': 2, 'c': 3});
      expect(map.rejectValues([1, 3]), {'b': 2});
    });

    test('printDebug does not throw', () {
      expect(() => {'a': 1}.printDebug(label: 'Test'), returnsNormally);
    });

    test('uniqueValues keeps the first key for each value', () {
      expect({'a': 1, 'b': 2, 'c': 1}.uniqueValues(), {'a': 1, 'b': 2});
    });
  });

  group('MapBasics', () {
    const map = {'a': 1, 'b': 2};

    test('get with default', () {
      expect(map.get('a'), 1);
      expect(map.get('z'), isNull);
      expect(map.get('z', defaultValue: 9), 9);
      expect(map.get('a', defaultValue: 9), 1);
    });

    test('whereKey, whereValue, invert', () {
      expect(map.whereKey((k) => k == 'b'), {'b': 2});
      expect(map.whereValue((v) => v < 2), {'a': 1});
      expect(map.invert(), {1: 'a', 2: 'b'});
    });
  });

  group('MapScrewdriver', () {
    test('+ and << add entries', () {
      final map = <String, int>{};
      map + ('a', 1);
      map << const MapEntry('b', 2);
      expect(map, {'a': 1, 'b': 2});
    });

    test('toJson', () {
      expect({'a': 1, 'b': 'x'}.toJson(), '{"a":1,"b":"x"}');
      expect(
        {'d': DateTime.utc(2024, 3, 15)}
            .toJson(toEncodable: (o) => (o! as DateTime).toIso8601String()),
        '{"d":"2024-03-15T00:00:00.000Z"}',
      );
    });

    test('except, only, where, whereNot', () {
      const map = {'a': 1, 'b': 2, 'c': 3};
      expect(map.except(['a']), {'b': 2, 'c': 3});
      expect(map.only(['a', 'z']), {'a': 1});
      expect(map.where((k, v) => v > 1), {'b': 2, 'c': 3});
      expect(map.whereNot((k, v) => v > 1), {'a': 1});
    });

    test('records', () {
      expect({'a': 1, 'b': 2}.records.toList(), [('a', 1), ('b', 2)]);
    });

    test('removeKeys mutates a modifiable map', () {
      final map = {'a': 1, 'b': 2, 'c': 3};
      final result = map.removeKeys(['a', 'c']);
      expect(identical(result, map), isTrue);
      expect(map, {'b': 2});
    });

    test('removeKeys returns a new filtered map for unmodifiable maps', () {
      const constMap = {'a': 1, 'b': 2};
      expect(constMap.removeKeys(['a']), {'b': 2});
      expect(constMap, {'a': 1, 'b': 2});

      final unmodifiable = Map<String, int>.unmodifiable({'a': 1, 'b': 2});
      expect(unmodifiable.removeKeys(['b']), {'a': 1});

      final view = UnmodifiableMapView({'a': 1, 'b': 2});
      expect(view.removeKeys(['a']), {'b': 2});
      expect(view, {'a': 1, 'b': 2});
    });
  });

  group('MapGetOrElse', () {
    test('returns the stored value, even if null', () {
      final map = <String, int?>{'a': 1, 'n': null};
      expect(map.getOrElse('a', () => 0), 1);
      expect(map.getOrElse('n', () => 0), isNull);
      expect(map.getOrElse('z', () => 0), 0);
    });
  });

  group('JsonGetters', () {
    final json = <String, dynamic>{
      'string': 'hello',
      'int': 42,
      'intString': '42',
      'double': 1.5,
      'doubleString': '1.5',
      'wholeDouble': 3.0,
      'bool': true,
      'boolString': 'false',
      'one': 1,
      'zero': 0,
      'two': 2,
      'date': '2024-03-15T10:30:00Z',
      'dateTime': DateTime.utc(2024, 3, 15),
      'list': [1, 2, 3],
      'mixedList': [1, 2.0, 3],
      'listString': '[1, 2]',
      'badListString': 'not json',
      'badList': [1, 'x'],
      'map': {'a': 1},
      'dynamicMap': <dynamic, dynamic>{'a': 1},
      'mapString': '{"a": 1}',
      'badMap': {1: 'x'},
      'null': null,
      'object': Object(),
    };

    test('parse / parseOrNull', () {
      expect(json.parseOrNull<String>('string'), 'hello');
      expect(json.parseOrNull<int>('missing'), isNull);
      expect(json.parseOrNull<int>('intString'), 42);
      expect(json.parseOrNull<num>('doubleString'), 1.5);
      expect(json.parseOrNull<double>('int'), 42.0);
      expect(json.parseOrNull<int>('wholeDouble'), 3);
      expect(json.parseOrNull<int>('double'), isNull);
      expect(json.parseOrNull<bool>('boolString'), isFalse);
      expect(json.parseOrNull<bool>('one'), isTrue);
      expect(json.parseOrNull<bool>('zero'), isFalse);
      expect(json.parseOrNull<bool>('two'), isNull);
      expect(
        json.parseOrNull<DateTime>('date')!.toUtc(),
        DateTime.utc(2024, 3, 15, 10, 30),
      );
      expect(json.parseOrNull<Uri>('string'), isNull);
      expect(json.parse<int>('string', value: -1), -1);
      expect(json.parse<int>('int', value: -1), 42);
    });

    test('string getters', () {
      expect(json.getStringOrNull('string'), 'hello');
      expect(json.getStringOrNull('int'), '42');
      expect(json.getStringOrNull('bool'), 'true');
      expect(json.getStringOrNull('list'), isNull);
      expect(json.getStringOrNull('missing'), isNull);
      expect(json.getString('list', value: 'd'), 'd');
    });

    test('numeric getters', () {
      expect(json.getNumOrNull('intString'), 42);
      expect(json.getNumOrNull('missing'), isNull);
      expect(json.getNumOrNull('bool'), isNull);
      expect(json.getNum('bool', value: 7), 7);
      expect(json.getIntOrNull('int'), 42);
      expect(json.getIntOrNull('intString'), 42);
      expect(json.getIntOrNull('double'), isNull);
      expect(json.getIntOrNull('missing'), isNull);
      expect(json.getInt('double', value: 0), 0);
      expect(json.getDoubleOrNull('int'), 42.0);
      expect(json.getDoubleOrNull('doubleString'), 1.5);
      expect(json.getDoubleOrNull('bool'), isNull);
      expect(json.getDoubleOrNull('missing'), isNull);
      expect(json.getDouble('bool', value: 0.5), 0.5);
    });

    test('bool getters', () {
      expect(json.getBoolOrNull('bool'), isTrue);
      expect(json.getBoolOrNull('boolString'), isFalse);
      expect(json.getBoolOrNull('one'), isTrue);
      expect(json.getBoolOrNull('list'), isNull);
      expect(json.getBoolOrNull('missing'), isNull);
      expect(json.getBool('list', value: true), isTrue);
    });

    test('DateTime getters', () {
      expect(json.getDateTimeOrNull('dateTime'), DateTime.utc(2024, 3, 15));
      expect(
        json.getDateTimeOrNull('date')!.toUtc(),
        DateTime.utc(2024, 3, 15, 10, 30),
      );
      expect(json.getDateTimeOrNull('int'), isNull);
      expect(json.getDateTimeOrNull('missing'), isNull);
      final fallback = DateTime(2024, 1, 1);
      expect(json.getDateTime('int', value: fallback), fallback);
    });

    test('list getters', () {
      expect(json.getListOrNull<int>('list'), [1, 2, 3]);
      expect(json.getListOrNull<int>('mixedList'), [1, 2, 3]);
      expect(json.getListOrNull<double>('list'), [1.0, 2.0, 3.0]);
      expect(json.getListOrNull<int>('listString'), [1, 2]);
      expect(json.getListOrNull<int>('badListString'), isNull);
      expect(json.getListOrNull<int>('badList'), isNull);
      expect(json.getListOrNull<int>('int'), isNull);
      expect(json.getListOrNull<int>('missing'), isNull);
      expect(json.getList<int>('int', value: [0]), [0]);
    });

    test('map getters', () {
      expect(json.getMapOrNull('map'), {'a': 1});
      expect(json.getMapOrNull('dynamicMap'), {'a': 1});
      expect(json.getMapOrNull('mapString'), {'a': 1});
      expect(json.getMapOrNull('badListString'), isNull);
      expect(json.getMapOrNull('badMap'), isNull);
      expect(json.getMapOrNull('int'), isNull);
      expect(json.getMapOrNull('missing'), isNull);
      expect(json.getMap('int', value: {'d': 1}), {'d': 1});
    });
  });

  group('MapExt', () {
    const map = <String, Object?>{'a': 1, 'b': 'x'};

    test('getValue', () {
      expect(map.getValue<int>('a'), 1);
      expect(map.getValue<int>('b'), isNull);
      expect(map.getValue<int>('b', defaultValue: 0), 0);
      expect(map.getValue<int>('z', defaultValue: 0), 0);
    });

    test('join2', () {
      expect(map.join2(), '1, x');
      expect(
        map.join2(
          divider: ';',
          prefix: '{',
          suffix: '}',
          convert: (k, v) => '$k=$v',
        ),
        '{a=1;b=x}',
      );
      expect(<String, int>{}.join2(prefix: '[', suffix: ']'), '[]');
    });

    test('count', () {
      expect({'a': 1, 'b': 2, 'c': 3}.count((k, v) => v > 1), 2);
    });

    test('forEachCanBreak stops when the action returns true', () {
      final visited = <String>[];
      final map = {'a': 1, 'b': 2, 'c': 3};
      map.forEachCanBreak((k, v) {
        visited.add(k);
        return v == 2;
      });
      expect(visited, ['a', 'b']);
    });
  });
}
