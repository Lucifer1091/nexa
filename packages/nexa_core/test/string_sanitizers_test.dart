import 'dart:math';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  const String? missing = null;

  group('formatWithMask', () {
    test('fills placeholders in order', () {
      expect(
        'esentisgreece'.formatWithMask('Hello ####### you are from ######'),
        'Hello esentis you are from greece',
      );
      expect('1234'.formatWithMask('**-**', char: '*'), '12-34');
    });

    test('drops placeholders once the source runs out', () {
      expect('12'.formatWithMask('(###)'), '(12)');
    });

    test('returns blank values unchanged', () {
      expect(missing.formatWithMask('###'), isNull);
    });
  });

  test('obscure', () {
    expect('secret'.obscure(), '******');
    expect('secret'.obscure(char: '•'), '••••••');
    expect('a👍'.obscure(), '**', reason: 'one mask per character');
    expect(''.obscure(), '');
  });

  group('character filters', () {
    final cases = <String, (String? Function(String?), String?)>{
      'removeLetters': ((s) => s.removeLetters, 'a1b2 c3'),
      'removeNumbers': ((s) => s.removeNumbers, 'a1b2 c3'),
      'onlyNumbers': ((s) => s.onlyNumbers, 'a1b2 c3'),
      'onlyLatin': ((s) => s.onlyLatin, 'abc τεστ 12!'),
      'onlyLetters': ((s) => s.onlyLetters, 'abc τεστ 12!'),
      'removeSpecial': ((s) => s.removeSpecial, 'a!b@c#d-e_f'),
      'removeEscapedChars': ((s) => s.removeEscapedChars, 'a\tb\nc\rd'),
      'removeWhiteSpace': ((s) => s.removeWhiteSpace, '   Hel l o W   orld'),
      'removePunctuation': ((s) => s.removePunctuation, 'Hi, there! ok_1?'),
      'stripHtml': ((s) => s.stripHtml, '<p>Hello <b>World</b></p>'),
      'reversed': ((s) => s.reversed(), 'Hello World'),
      'trimAll': ((s) => s.trimAll, '  a   b  c  '),
    };
    final expected = <String, String>{
      'removeLetters': '12 3',
      'removeNumbers': 'ab c',
      'onlyNumbers': '123',
      'onlyLatin': 'abc  ',
      'onlyLetters': 'abc τεστ ',
      'removeSpecial': 'abcdef',
      'removeEscapedChars': 'abcd',
      'removeWhiteSpace': 'HelloWorld',
      'removePunctuation': 'Hi there ok1',
      'stripHtml': 'Hello World',
      'reversed': 'dlroW olleH',
      'trimAll': 'a b c',
    };

    cases.forEach((name, c) {
      final (fn, input) = c;
      test(name, () {
        expect(fn(input), expected[name]);
        expect(fn(null), isNull);
        expect(fn('  '), '  ');
      });
    });
  });

  group('unicode-aware cleaning', () {
    test('removeSpecial removes every symbol and keeps accented letters', () {
      expect("a;b[c]=d'é".removeSpecial, 'abcdé');
    });

    test('removePunctuation keeps accented letters', () {
      expect('café, "ok"!'.removePunctuation, 'café ok');
    });

    test('onlyLetters keeps letters of any alphabet', () {
      expect('Café ü 42!'.onlyLetters, 'Café ü ');
    });

    test('reversed keeps emoji intact', () {
      expect('a👍'.reversed(), '👍a');
    });

    test('shuffled keeps the same characters', () {
      final shuffled = 'esentis'.shuffled()!;
      expect(shuffled.split('')..sort(), 'esentis'.split('')..sort());
      expect('abcdef'.shuffled(Random(3)), 'abcdef'.shuffled(Random(3)));
      expect((null as String?).shuffled(), isNull);
    });

    test('trimAll collapses tabs and newlines', () {
      expect('  a \t\n b  '.trimAll, 'a b');
    });
  });

  group('character sets are literal', () {
    test('a dash is not a range', () {
      expect('bxb'.strip('a-c'), 'bxb');
      expect('a-b-c'.blacklist('a-c'), 'b');
      expect('a-b-c'.whitelist('a-c'), 'a--c');
      expect('--x'.leftTrim('-'), 'x');
      expect('x]]'.rightTrim(']'), 'x');
    });
  });

  group('strip', () {
    test('trims whitespace by default', () {
      expect('  hi  '.strip(), 'hi');
    });

    test('trims the given characters from both ends', () {
      expect('--hi--there--'.strip('-'), 'hi--there');
      expect('xyhixy'.strip('xy'), 'hi');
      expect('[a]'.strip('[]'), 'a');
    });

    test('returns blank values unchanged', () {
      expect(missing.strip('x'), isNull);
    });
  });

  group('truncate', () {
    test('cuts to length with optional ellipsis', () {
      expect('Hello World'.truncate(length: 5), 'Hello');
      expect('Hello World'.truncate(length: 5, ellipsis: true), 'Hello...');
    });

    test('leaves short strings and invalid lengths alone', () {
      expect('Hello'.truncate(length: 5), 'Hello');
      expect('Hello'.truncate(length: 0), 'Hello');
      expect(missing.truncate(), isNull);
    });
  });

  group('truncateMiddle', () {
    test('keeps both ends', () {
      expect('congratulations'.truncateMiddle(5), 'con...ns');
      expect('abcdef'.truncateMiddle(4), 'ab...ef');
    });

    test('leaves short strings and invalid sizes alone', () {
      expect('abc'.truncateMiddle(10), 'abc');
      expect('abcd'.truncateMiddle(4), 'abcd', reason: 'never longer');
      expect('abc'.truncateMiddle(0), 'abc');
    });
  });

  group('leftTrim / rightTrim', () {
    test('trims whitespace by default', () {
      expect('  hi  '.leftTrim(), 'hi  ');
      expect('  hi  '.rightTrim(), '  hi');
    });

    test('trims the given characters', () {
      expect('xxhixx'.leftTrim('x'), 'hixx');
      expect('xxhixx'.rightTrim('x'), 'xxhi');
    });

    test('whitespace-only strings trim to empty, null stays null', () {
      expect('   '.leftTrim(), '');
      expect('   '.rightTrim(), '');
      expect(''.leftTrim(), '');
      expect(missing.leftTrim(), isNull);
      expect(missing.rightTrim('x'), isNull);
    });
  });

  test('whitelist / blacklist', () {
    expect('a1b2c3'.whitelist('abc'), 'abc');
    expect('a1b2c3'.blacklist('abc'), '123');
    expect('a.b*c'.blacklist('.*'), 'abc');
    expect(missing.whitelist('a'), isNull);
  });

  test('stripLow removes control characters', () {
    expect('a\x00b\x07c\x7Fd'.stripLow(), 'abcd');
    expect('a\nb\rc\td'.stripLow(), 'abcd');
    expect('a\nb\rc\td'.stripLow(true), 'a\nb\rcd');
  });
}
