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
    expect('secret'.obscure(obscure: true), '******');
    expect('secret'.obscure(obscure: true, char: '•'), '••••••');
    expect('secret'.obscure(), 'secret');
    expect(''.obscure(obscure: true), '');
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
      'reverse': ((s) => s.reverse, 'Hello World'),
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
      'removePunctuation': 'Hi there ok_1',
      'stripHtml': 'Hello World',
      'reverse': 'dlroW olleH',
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
