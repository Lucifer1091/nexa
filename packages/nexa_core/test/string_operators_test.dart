import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  const String? missing = null;

  group('length comparison operators', () {
    test('compare by length', () {
      expect('Hello' > 'Hi', isTrue);
      expect('Hi' > 'Hello', isFalse);
      expect('Hello' >= 'World', isTrue);
      expect('Hi' >= 'Hello', isFalse);
      expect('Hello' < 'Hi', isFalse);
      expect('Hi' < 'Hello', isTrue);
      expect('Hello' <= 'World', isTrue);
      expect('Hello' <= 'Hi', isFalse);
    });

    test('blank values are never greater or smaller', () {
      expect('' > '', isFalse);
      expect('' >= '', isFalse);
      expect('' < 'a', isFalse);
      expect('' <= 'a', isFalse);
    });
  });

  test('minus removes every occurrence', () {
    expect('Hello, world!' - 'world', 'Hello, !');
    expect('banana' - 'a', 'bnn');
    expect('banana' - null, 'banana');
    expect('' - 'a', '');
  });

  group('first / last', () {
    test('return the first or last n characters', () {
      expect('hello'.first(), 'h');
      expect('hello'.first(n: 3), 'hel');
      expect('hello'.last(), 'o');
      expect('hello'.last(n: 3), 'llo');
    });

    test('return the value unchanged for out-of-range n or blank input', () {
      expect('hello'.first(n: 10), 'hello');
      expect('hello'.last(n: -1), 'hello');
      expect(missing.first(), isNull);
    });
  });

  group('insertAt', () {
    test('inserts at index', () {
      expect('hello world'.insertAt(5, '!'), 'hello! world');
      expect('abc'.insertAt(0, '>'), '>abc');
      expect('abc'.insertAt(3, '<'), 'abc<');
    });

    test('throws for out-of-range indices', () {
      expect(() => 'abc'.insertAt(4, 'x'), throwsRangeError);
      expect(() => 'abc'.insertAt(-1, 'x'), throwsRangeError);
    });

    test('returns null for null', () {
      expect(missing.insertAt(0, 'x'), isNull);
    });
  });

  group('replaceFirst / replaceLast', () {
    // String already declares replaceFirst, so call the extension explicitly.
    test('replace the first or last occurrence', () {
      expect(StringOperators('esentis').replaceFirst('s', 'S'), 'eSentis');
      expect(StringOperators('esentis').replaceLast('s', 'S'), 'esentiS');
    });

    test('leave the value unchanged when not found', () {
      expect(StringOperators('abc').replaceFirst('z', 'Z'), 'abc');
      expect(StringOperators('abc').replaceLast('z', 'Z'), 'abc');
      expect(missing.replaceFirst('a', 'b'), isNull);
      expect(missing.replaceLast('a', 'b'), isNull);
    });
  });

  test('replaceAt', () {
    expect('hello'.replaceAt(index: 2, replacement: ''), 'helo');
    expect('hello'.replaceAt(index: 0, replacement: 'J'), 'Jello');
    expect('hello'.replaceAt(index: 5, replacement: 'x'), 'hello');
    expect('hello'.replaceAt(index: -1, replacement: 'x'), 'hello');
    expect(''.replaceAt(index: 0, replacement: 'x'), '');
  });

  group('replaceAfter / replaceBefore', () {
    test('replace around the first delimiter', () {
      expect('key=value=x'.replaceAfter('=', 'new'), 'key=new');
      expect('key=value=x'.replaceBefore('=', 'new'), 'new=value=x');
    });

    test('fall back when the delimiter is missing', () {
      expect('abc'.replaceAfter('=', 'new'), 'abc');
      expect('abc'.replaceAfter('=', 'new', 'default'), 'default');
      expect('abc'.replaceBefore('=', 'new', 'default'), 'default');
      expect(missing.replaceBefore('=', 'x'), isNull);
    });
  });

  group('findPattern', () {
    test('returns all start indexes', () {
      expect('abracadabra'.findPattern(pattern: 'abr'), [0, 7]);
      expect('abracadabra'.findPattern(pattern: 'a'), [0, 3, 5, 7, 10]);
      expect('abc'.findPattern(pattern: 'abc'), [0]);
    });

    test('finds a match in text less than twice the pattern length', () {
      expect('abcab'.findPattern(pattern: 'abc'), [0]);
      expect('xabc'.findPattern(pattern: 'abc'), [1]);
    });

    test('includes overlapping matches', () {
      expect('aaa'.findPattern(pattern: 'aa'), [0, 1]);
    });

    test('returns empty when nothing matches', () {
      expect('abc'.findPattern(pattern: 'abcd'), isEmpty);
      expect('abc'.findPattern(pattern: 'z'), isEmpty);
      expect('abc'.findPattern(pattern: ''), isEmpty);
      expect(''.findPattern(pattern: 'a'), isEmpty);
    });
  });

  test('repeat', () {
    expect('foo'.repeat(3), 'foofoofoo');
    expect('foo'.repeat(0), 'foo');
    expect(missing.repeat(2), isNull);
  });

  test('squeeze collapses runs of the given character only', () {
    expect('fooofoo'.squeeze('o'), 'fofo');
    expect('aabbaa'.squeeze('b'), 'aabaa');
    expect(''.squeeze('a'), '');
  });

  test('reverseSlash', () {
    expect('C:/Documents/user/test'.reverseSlash(0), r'C:\Documents\user\test');
    expect(r'C:\Documents\user\test'.reverseSlash(1), 'C:/Documents/user/test');
    expect('a/b'.reverseSlash(2), 'a/b');
    expect(missing.reverseSlash(0), isNull);
  });

  test('charAt', () {
    expect('esentis'.charAt(0), 'e');
    expect('esentis'.charAt(3), 'n');
    expect('esentis'.charAt(6), 's');
    expect('esentis'.charAt(-20), isNull);
    expect('esentis'.charAt(20), isNull);
    expect(missing.charAt(0), isNull);
  });

  test('append / prepend', () {
    expect('hello'.append(' world'), 'hello world');
    expect(missing.append('x'), 'x');
    expect('world'.prepend('hello '), 'hello world');
    expect(''.prepend('x'), 'x');
  });

  test('leftOf / rightOf', () {
    const text = 'hello brother what a day today';
    expect(text.leftOf('brother'), 'hello ');
    expect(text.rightOf('brother'), ' what a day today');
    expect(text.leftOf('sister'), isNull);
    expect(text.rightOf('sister'), isNull);
    expect(missing.leftOf('x'), isNull);
  });

  test('addAfter / addBefore', () {
    const text = 'hello brother what a day today';
    expect(
      text.addAfter('brother', ' sam'),
      'hello brother sam what a day today',
    );
    expect(
      text.addBefore('brother', 'big '),
      'hello big brother what a day today',
    );
    expect(text.addAfter('sister', 'x'), text);
    expect(text.addBefore('sister', 'x'), text);
    expect(text.addAfter('', 'x'), text);
  });

  test('wrap', () {
    expect('hi'.wrap('"'), '"hi"');
    expect(''.wrap('"'), '');
  });

  group('center', () {
    test('pads both sides to the requested width', () {
      expect('hello'.center(11), '   hello   ');
      expect('hello'.center(11, '-'), '---hello---');
      final centered = 'hello'.center(10)!;
      expect(centered.length, 10);
      expect(centered.trim(), 'hello');
    });

    test('returns the value when it is already wide enough', () {
      expect('hello'.center(3), 'hello');
      expect(''.center(4), '');
    });
  });

  test('shuffle keeps the same characters', () {
    final shuffled = 'esentis'.shuffle!;
    expect(shuffled.length, 7);
    expect(shuffled.split('')..sort(), 'esentis'.split('')..sort());
    expect(missing.shuffle, isNull);
  });

  test('compareWith delegates to StringSimilarity', () {
    expect('kitten'.compareWith('kitten', SimilarityAlgorithm.jaro), 1.0);
    expect(
      'night'.compareWith('nacht', SimilarityAlgorithm.diceCoefficient),
      closeTo(0.25, 1e-9),
    );
    expect(''.compareWith('abc', SimilarityAlgorithm.jaro), 0.0);
  });
}
