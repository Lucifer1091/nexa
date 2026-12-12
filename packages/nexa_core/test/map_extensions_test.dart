import 'dart:convert';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('MyMapHelpers', () {
    test('containsEntry checks key and value', () {
      const map = <String, int?>{'a': 1, 'b': null};
      expect(map.containsEntry('a', 1), isTrue);
      expect(map.containsEntry('a', 2), isFalse);
      expect(map.containsEntry('b', null), isTrue);
      expect(map.containsEntry('z', null), isFalse);
    });

    test('removeEntry removes only a matching value', () {
      final map = {'a': 1};
      expect(map.removeEntry('a', 2), isFalse);
      expect(map, {'a': 1});
      expect(map.removeEntry('a', 1), isTrue);
      expect(map, isEmpty);
    });

    test('getOrElse returns the stored value, even if null', () {
      final map = <String, int?>{'a': null, 'b': 2};
      expect(map.getOrElse('a', () => 9), isNull);
      expect(map.getOrElse('b', () => 9), 2);
      expect(map.getOrElse('z', () => 9), 9);
    });

    test('shift removes and returns the first entry', () {
      final map = {'a': 1, 'b': 2};
      final entry = map.shift()!;
      expect((entry.key, entry.value), ('a', 1));
      expect(map, {'b': 2});
      expect(<String, int>{}.shift(), isNull);
    });

    test('invert keeps the last key for a shared value', () {
      expect({'a': 1, 'b': 2}.invert(), {1: 'a', 2: 'b'});
      expect({'a': 1, 'b': 1}.invert(), {1: 'b'});
    });

    test('uniqueValues keeps the first key for each value', () {
      expect({'a': 1, 'b': 1, 'c': 2}.uniqueValues(), {'a': 1, 'c': 2});
    });

    test('count', () {
      expect({'a': 1, 'b': 2, 'c': 3}.count((k, v) => v.isOdd), 2);
    });

    test('toJson', () {
      expect({'a': 1, 'b': 'x'}.toJson(), '{"a":1,"b":"x"}');
      expect(
        {
          'at': DateTime.utc(2024),
        }.toJson(toEncodable: (o) => o is DateTime ? o.toIso8601String() : o),
        '{"at":"2024-01-01T00:00:00.000Z"}',
      );
      expect(
        () => {'at': DateTime(2024)}.toJson(),
        throwsA(isA<JsonUnsupportedObjectError>()),
      );
    });

    test('printDebug does not throw', () {
      expect(() => {'a': 1}.printDebug(), returnsNormally);
    });
  });

  group('MyMapFilters', () {
    const map = <String, int>{'a': 1, 'b': 2, 'c': 3};

    test('where / whereNot', () {
      expect(map.where((k, v) => v > 1), {'b': 2, 'c': 3});
      expect(map.whereNot((k, v) => v > 1), {'a': 1});
    });

    test('only / except return new maps, also for const maps', () {
      expect(map.only(['a', 'z']), {'a': 1});
      expect(map.except(['a']), {'b': 2, 'c': 3});
      final mutable = {'a': 1, 'b': 2};
      final result = mutable.except(['a']);
      expect(identical(result, mutable), isFalse);
      expect(mutable, {'a': 1, 'b': 2});
    });

    test('whereNotNull', () {
      expect(<String, int?>{'a': 1, 'b': null}.whereNotNull(), {'a': 1});
    });

    test('whereNotEmpty drops blank text and empty collections', () {
      final input = <String, Object?>{
        'a': 1,
        'b': '  ',
        'c': <int>[],
        'd': <String, int>{},
        'e': null,
        'f': 'x',
        'g': [0],
        'h': 0,
      };
      expect(input.whereNotEmpty(), {
        'a': 1,
        'f': 'x',
        'g': [0],
        'h': 0,
      });
    });
  });

  group('MyMapTransforms', () {
    test('mapKeys / mapValues', () {
      expect({'a': 1}.mapKeys((k) => 'x_$k'), {'x_a': 1});
      expect({'a': 'hi'}.mapValues((v) => v.toUpperCase()), {'a': 'HI'});
      expect(<String, int?>{'a': null}.mapValues((v) => v?.toString()), {
        'a': null,
      });
    });

    test('camelCaseKeys / snakeCaseKeys', () {
      expect({'first_name': 1, 'HTTPServer': 2}.camelCaseKeys(), {
        'firstName': 1,
        'httpServer': 2,
      });
      expect({'firstName': 1}.snakeCaseKeys(), {'first_name': 1});
    });

    test('colliding keys keep the later entry', () {
      expect({'a_b': 1, 'aB': 2}.camelCaseKeys(), {'aB': 2});
    });
  });

  group('MyJsonGetters', () {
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
      expect(json.parseOrNull<int?>('wholeDouble'), 3, reason: 'nullable T');
      expect(json.parseOrNull<double?>('intString'), 42.0);
      expect(json.parseOrNull<String>('int'), '42');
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
      expect(json.getIntOrNull('wholeDouble'), 3);
      expect(<String, Object>{'n': '3.0'}.getIntOrNull('n'), 3);
      expect(<String, Object>{'n': 'NaN'}.getDoubleOrNull('n'), isNull);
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
      expect(
        <String, Object>{
          'l': [1.5, 2],
        }.getListOrNull<int>('l'),
        isNull,
        reason: 'fractions are not cut off',
      );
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
}
