import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  const String? missing = null;

  group('readTime', () {
    test('uses 200 words per minute by default', () {
      // 7 words / 200 wpm = 2.1 s, rounded up.
      expect('Hello dear friend how you doing ?'.readTime(), 3);
      expect(List.filled(200, 'word').join(' ').readTime(), 60);
    });

    test('accepts a custom reading speed', () {
      expect(
        List.filled(100, 'word').join(' ').readTime(wordsPerMinute: 100),
        60,
      );
    });

    test('returns 0 for blank text and rejects invalid speeds', () {
      expect(''.readTime(), 0);
      expect(() => 'hi'.readTime(wordsPerMinute: 0), throwsArgumentError);
    });
  });

  test('wordCount ignores numbers and symbols', () {
    expect('Hello dear friend how are you doing ?'.wordCount, 7);
    expect('  one   two 3 ! '.wordCount, 2);
    expect(missing.wordCount, 0);
  });

  test('digitCount', () {
    expect('Hello World'.digitCount, 0);
    expect('Hello World 123'.digitCount, 3);
    expect(''.digitCount, 0);
  });

  test('linesCount', () {
    expect('a\nb\nc'.linesCount, 3);
    expect('single'.linesCount, 1);
    expect(''.linesCount, 0);
  });

  test('charCount', () {
    expect('foo'.charCount('o'), 2);
    expect('foo'.charCount('x'), 0);
    expect(''.charCount('a'), 0);
  });

  test('countWords matches whole words case-insensitively', () {
    expect('hello world, hello!'.countWords('hello'), 2);
    expect('Hello HELLO hellothere'.countWords('hello'), 2);
    expect('a.b a.b'.countWords('a.b'), 2);
    expect('text'.countWords(''), 0);
    expect(''.countWords('a'), 0);
  });

  group('charOccurrences', () {
    test('counts every character, sorted', () {
      expect('esentis'.charOccurrences, [
        {'e': 2},
        {'i': 1},
        {'n': 1},
        {'s': 2},
        {'t': 1},
      ]);
      expect('aab'.charOccurrences, [
        {'a': 2},
        {'b': 1},
      ]);
      expect('a'.charOccurrences, [
        {'a': 1},
      ]);
    });

    test('returns empty for blank values', () {
      expect(''.charOccurrences, isEmpty);
    });
  });

  group('mostFrequent', () {
    test('returns the most frequent character', () {
      expect('Hello World'.mostFrequent(), 'l');
      expect('abcc'.mostFrequent(), 'c');
      expect('zzz'.mostFrequent(), 'z');
    });

    test('can ignore spaces', () {
      expect('a  b  a'.mostFrequent(), ' ');
      expect('a  b  a'.mostFrequent(ignoreSpaces: true), 'a');
    });

    test('returns blank values unchanged', () {
      expect(missing.mostFrequent(), isNull);
    });
  });

  group('commonCharacters', () {
    test('defaults: case sensitive, sorted, no spaces', () {
      expect('Hello World'.commonCharacters('World Hello!'), {
        'H',
        'W',
        'd',
        'e',
        'l',
        'o',
        'r',
      });
      expect('Hello World'.commonCharacters('World Hello!').toList(), [
        'H',
        'W',
        'd',
        'e',
        'l',
        'o',
        'r',
      ]);
    });

    test('options', () {
      expect('Ab'.commonCharacters('aB'), isEmpty);
      expect('Ab'.commonCharacters('aB', caseSensitive: false), {'a', 'b'});
      expect('a b'.commonCharacters('b a', includeSpaces: true), {
        ' ',
        'a',
        'b',
      });
      expect('ba'.commonCharacters('ab', sort: false).toList(), ['b', 'a']);
      expect(''.commonCharacters('abc'), isEmpty);
    });
  });

  test('uncommonCharacters is the symmetric difference', () {
    expect('Hello'.uncommonCharacters('World'), {'H', 'e', 'W', 'r', 'd'});
    expect('Ab'.uncommonCharacters('aB', caseSensitive: false), isEmpty);
    expect('a b'.uncommonCharacters('ab', includeSpaces: true), {' '});
    expect(''.uncommonCharacters('abc'), isEmpty);
  });

  group('conditional helpers', () {
    test('ifEmpty', () {
      expect(''.ifEmpty(() => 'fallback'), 'fallback');
      expect('  '.ifEmpty(() => 'fallback'), 'fallback');
      expect('ok'.ifEmpty(() => 'fallback'), 'ok');
      expect(missing.ifEmpty(() => 'fallback'), isNull);
    });

    test('ifNull', () {
      expect(''.ifNull(() => 'fallback'), 'fallback');
      expect(missing.ifNull(() => 'fallback'), 'fallback');
      expect('ok'.ifNull(() => 'fallback'), 'ok');
    });

    test('emptyIf / nullIf', () {
      expect('OK'.emptyIf('OK'), '');
      expect('NO'.emptyIf('YES'), 'NO');
      expect('OK'.nullIf('OK'), isNull);
      expect('NO'.nullIf('YES'), 'NO');
    });

    test('ifBlank / ifNotBlank', () {
      expect(''.ifBlank('other'), 'other');
      expect('me'.ifBlank('other'), 'me');
      expect(''.ifNotBlank('other'), '');
      expect('me'.ifNotBlank('other'), 'other');
    });

    test('asIf', () {
      expect('OK'.asIf((s) => s == 'OK', 'is OK', 'is not OK'), 'is OK');
      expect('KO'.asIf((s) => s == 'OK', 'is OK', 'is not OK'), 'is not OK');
    });
  });
}
