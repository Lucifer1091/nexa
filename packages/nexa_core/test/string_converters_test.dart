import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

enum _Fruit { apple, banana, orange }

void main() {
  const String? missing = null;

  group('getOrDefault / getOrNull', () {
    test('returns the value when not blank', () {
      expect('Ann'.getOrDefault('Guest'), 'Ann');
      expect('Ann'.getOrNull(), 'Ann');
    });

    test('falls back for blank values', () {
      expect('  '.getOrDefault('Guest'), 'Guest');
      expect(missing.getOrDefault('Guest'), 'Guest');
      expect(''.getOrNull(), isNull);
    });
  });

  group('number parsing', () {
    test('toInt family', () {
      expect('42'.toInt(), 42);
      expect('ff'.toInt(radix: 16), 255);
      expect('abc'.toInt(), 0);
      expect('abc'.toIntOrNull(), isNull);
      expect(missing.toIntOrNull(), isNull);
      expect('abc'.toIntOr(-1), -1);
      expect('7'.toIntOr(-1), 7);
    });

    test('toDouble family', () {
      expect('4.5'.toDouble(), 4.5);
      expect('x'.toDouble(), 0);
      expect('x'.toDoubleOrNull(), isNull);
      expect('x'.toDoubleOr(1.5), 1.5);
    });

    test('toNum family', () {
      expect('3'.toNum(), 3);
      expect('3'.toNum(), isA<int>());
      expect('3.25'.toNumOrNull(), 3.25);
      expect('x'.toNumOrZero(), 0);
      expect('x'.toNumOr(9), 9);
      expect(''.toNumOrNull(), isNull);
    });
  });

  group('date parsing', () {
    test('toDateOrNull parses ISO-8601', () {
      expect('2024-03-15'.toDateOrNull(), DateTime(2024, 3, 15));
      expect(
        '2024-03-15T10:30:00Z'.toDateOrNull(),
        DateTime.utc(2024, 3, 15, 10, 30),
      );
      expect('not a date'.toDateOrNull(), isNull);
      expect(missing.toDateOrNull(), isNull);
    });

    test('toDateOr falls back to the given date', () {
      final fallback = DateTime(2000);
      expect('nope'.toDateOr(fallback), fallback);
      expect('2024-03-15'.toDateOr(fallback), DateTime(2024, 3, 15));
    });

    test('toDateOrNow falls back to the current time', () {
      final before = DateTime.now();
      final parsed = 'nope'.toDateOrNow();
      final after = DateTime.now();
      expect(parsed.isBefore(before), isFalse);
      expect(parsed.isAfter(after), isFalse);
      expect('2024-03-15'.toDateOrNow(), DateTime(2024, 3, 15));
    });
  });

  group('toBool', () {
    final cases = <String?, bool?>{
      '1': true,
      'true': true,
      'TRUE': true,
      'Yes': true,
      '0': false,
      'FALSE': false,
      'no': false,
      'ok': null,
      '': null,
      null: null,
    };
    cases.forEach((input, expected) {
      test('$input -> $expected', () {
        expect(input.toBoolOrNull(), expected);
        expect(input.toBool(), expected ?? false);
        expect(input.toBoolOr(true), expected ?? true);
      });
    });
  });

  test('fromRomanNumeral parses numerals', () {
    expect('XIV'.fromRomanNumeral, 14);
    expect('MCMXCIV'.fromRomanNumeral, 1994);
    expect(missing.fromRomanNumeral, isNull);
  });

  group('toEnum', () {
    test('matches names case-insensitively', () {
      expect('Apple'.toEnum(values: _Fruit.values), _Fruit.apple);
      expect('BANANA'.toEnum(values: _Fruit.values), _Fruit.banana);
    });

    test('uses orElse when nothing matches', () {
      expect(
        'kiwi'.toEnum(values: _Fruit.values, orElse: () => _Fruit.orange),
        _Fruit.orange,
      );
      expect(
        ''.toEnum(values: _Fruit.values, orElse: () => _Fruit.orange),
        _Fruit.orange,
      );
      expect(''.toEnum(values: _Fruit.values), isNull);
    });

    test('throws StateError without orElse', () {
      expect(() => 'kiwi'.toEnum(values: _Fruit.values), throwsStateError);
    });
  });

  group('splitting', () {
    test('toArray', () {
      expect('abc'.toArray, ['a', 'b', 'c']);
      expect(''.toArray, isEmpty);
    });

    test('splitLines handles \\n and \\r\\n', () {
      expect('hello\nworld'.splitLines, ['hello', 'world']);
      expect('a\r\nb\nc'.splitLines, ['a', 'b', 'c']);
      expect(missing.splitLines, isEmpty);
    });

    test('chunks', () {
      expect('abcdef'.chunks(2).toList(), ['ab', 'cd', 'ef']);
      expect('abcdefg'.chunks(3).toList(), ['abc', 'def', 'g']);
      expect('ab'.chunks(5).toList(), ['ab']);
      expect(''.chunks(2).toList(), isEmpty);
      expect(() => 'abc'.chunks(0).toList(), throwsArgumentError);
    });

    test('partition', () {
      expect('word'.partition('or'), ['w', 'or', 'd']);
      expect('word'.partition('z'), ['word', '', '']);
      expect('a1b22c'.partition(RegExp(r'\d+')), ['a', '1', 'b22c']);
      expect(''.partition('a'), isEmpty);
    });
  });

  group('case conversion', () {
    final cases = <String, Map<String, String?>>{
      'hello world': {
        'camelCase': 'helloWorld',
        'pascalCase': 'HelloWorld',
        'snakeCase': 'hello_world',
        'constantCase': 'HELLO_WORLD',
        'dotCase': 'hello.world',
        'paramCase': 'hello-world',
        'pathCase': 'hello/world',
        'headerCase': 'Hello-World',
        'titleCase': 'Hello World',
        'sentenceCase': 'Hello world',
      },
      'helloWorldAgain': {
        'camelCase': 'helloWorldAgain',
        'snakeCase': 'hello_world_again',
        'titleCase': 'Hello World Again',
      },
      'HELLO_WORLD': {
        'camelCase': 'helloWorld',
        'paramCase': 'hello-world',
        'pascalCase': 'HelloWorld',
      },
      'some-path/value.x': {'snakeCase': 'some_path_value_x'},
    };

    String? convert(String input, String style) => switch (style) {
      'camelCase' => input.camelCase,
      'pascalCase' => input.pascalCase,
      'snakeCase' => input.snakeCase,
      'constantCase' => input.constantCase,
      'dotCase' => input.dotCase,
      'paramCase' => input.paramCase,
      'pathCase' => input.pathCase,
      'headerCase' => input.headerCase,
      'titleCase' => input.titleCase,
      'sentenceCase' => input.sentenceCase,
      _ => throw ArgumentError(style),
    };

    cases.forEach((input, styles) {
      styles.forEach((style, expected) {
        test("'$input'.$style -> '$expected'", () {
          expect(convert(input, style), expected);
        });
      });
    });

    test('lowercase / uppercase / capitalize', () {
      expect('HeLLo'.lowercase, 'hello');
      expect('HeLLo'.uppercase, 'HELLO');
      expect('hAckER'.capitalize, 'Hacker');
      expect('a'.capitalize, 'A');
    });

    test('blank values are returned unchanged', () {
      expect(missing.camelCase, isNull);
      expect('  '.snakeCase, '  ');
      expect(missing.lowercase, isNull);
      expect(''.initials, '');
    });

    test('initials', () {
      expect('john'.initials, 'JO');
      expect('j'.initials, 'J');
      expect('john smith'.initials, 'JS');
      expect('john ronald reuel tolkien'.initials, 'JR');
    });
  });
}
