import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Runs one `test` per case, checking [getter] against the expected value.
void _table<T>(
  String name,
  T Function(String? value) getter,
  Map<String?, T> cases,
) {
  group(name, () {
    cases.forEach((input, expected) {
      test('${input == null ? 'null' : "'$input'"} -> $expected', () {
        expect(getter(input), expected);
      });
    });
  });
}

void main() {
  _table('isNull', (s) => s.isNull, {
    null: true,
    'null': true,
    '': false,
    'fff': false,
  });
  _table('isNotNull', (s) => s.isNotNull, {null: false, 'fff': true});
  _table('isBlank', (s) => s.isBlank, {
    null: true,
    '': true,
    '  \t\n': true,
    ' a ': false,
  });
  _table('isNotBlank', (s) => s.isNotBlank, {'': false, 'a': true});
  _table('isEmail', (s) => s.isEmail, {
    'john.doe@example.com': true,
    'John.Doe@Example.COM': true,
    'a+b@sub.domain.org': true,
    'not-an-email': false,
    'missing@tld': false,
    '@example.com': false,
    '': false,
    null: false,
  });
  _table('isPhoneNumber', (s) => s.isPhoneNumber, {
    '+30 6912345678': true,
    '(210) 123-4567': true,
    '12345678': false, // too short
    '12345678901234567': false, // too long
    'abcdefghij': false,
    null: false,
  });
  _table('isUrl', (s) => s.isUrl, {
    'https://example.com/path?q=1': true,
    'ftp://files.example.com': true,
    'example.com': false,
    '/relative/path': false,
    '': false,
  });
  _table('isAlpha', (s) => s.isAlpha, {
    'abcXYZ': true,
    'abc1': false,
    'ab c': false,
    '': false,
  });
  _table('isLatin', (s) => s.isLatin, {
    'this is hello world': true,
    'this is a τεστ': false,
    'abc1': false,
    ' ': false,
  });
  _table('isLettersOnly', (s) => s.isLettersOnly, {
    'hello world': true,
    'γεια σου': true,
    'hello1': false,
    'hi!': false,
    null: false,
  });
  _table('isAlphanumeric', (s) => s.isAlphanumeric, {
    'abc123': true,
    'abc 123': false,
    'abc-123': false,
  });
  _table('isNum', (s) => s.isNum, {
    '42': true,
    '-3.5': true,
    '1e3': true,
    'abc': false,
    null: false,
  });
  _table('isInt', (s) => s.isInt, {'42': true, '-7': true, '4.2': false});
  _table('isDouble', (s) => s.isDouble, {'4.2': true, '42': true, 'x': false});
  _table('isBase64', (s) => s.isBase64, {
    'aGVsbG8=': true,
    'aGVsbG8gd29ybGQ=': true,
    'YQ==': true,
    'abc': false,
    'aGVsbG8': false,
  });
  _table('isHexadecimal', (s) => s.isHexadecimal, {
    'deadBEEF09': true,
    'xyz': false,
  });
  _table('isHexColor', (s) => s.isHexColor, {
    '#fff': true,
    '#A1B2C3': true,
    'a1b2c3': true,
    '#abcd': false,
    '#ggg': false,
  });
  _table('isLowerCase', (s) => s.isLowerCase, {
    'hello world': true,
    'Hello': false,
    '': false,
  });
  _table('isUpperCase', (s) => s.isUpperCase, {
    'HELLO 1': true,
    'HeLLO': false,
    null: false,
  });
  _table('isMixedCase', (s) => s.isMixedCase, {
    'Hello World': true,
    'hello world': false,
    'HELLO': false,
    '': false,
  });
  _table('isGuid', (s) => s.isGuid, {
    '887b7923-6d64-4396-8547-1ec1b86e081e': true,
    '{887b7923-6d64-4396-8547-1ec1b86e081e}': true,
    '6d64-4396-8547-1ec1b86e081e': false,
  });
  _table('isSha1', (s) => s.isSha1, {
    '2fd4e1c67a2d28fced849ee1bb76e7391b93eb12': true,
    '2fd4e1c67a2d28fced849ee1bb76e7391b93eb1': false,
  });
  _table('isSha256', (s) => s.isSha256, {
    'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855': true,
    '2fd4e1c67a2d28fced849ee1bb76e7391b93eb12': false,
  });
  _table('isCreditCard', (s) => s.isCreditCard, {
    '4111 1111 1111 1111': true,
    '4111-1111-1111-1111': true,
    '5500 0055 5555 5559': true,
    '378282246310005': true,
    '4111 1111 1111 1112': false, // fails Luhn
    '1234': false,
    null: false,
  });
  _table('isMacAddress', (s) => s.isMacAddress, {
    '00:0a:95:9d:68:16': true,
    '00-0A-95-9D-68-16': true,
    '00:0a:95:9d:68': false,
    '': false,
  });
  _table('isJson', (s) => s.isJson, {
    '{"name":"John","age":30,"cars":null}': true,
    '[1, 2, 3]': true,
    '{name: John}': false,
    '': false,
  });
  _table('isMultibyte', (s) => s.isMultibyte, {
    'Hello, こんにちは!': true,
    'Hello': false,
  });
  _table('isAscii', (s) => s.isAscii, {
    'Hello World': true,
    'œ∑´®†¥¨ˆøπ': false,
  });
  _table('isStrongPassword', (s) => s.isStrongPassword, {
    'IsTh!s5trong': true,
    'qwerty': false,
    'Sh0rt!': false, // fewer than 8 characters
    'nouppercase1!': false,
    'NoSpecial123': false,
    'NoNumber!!ab': false,
    null: false,
  });
  _table('isPalindrome', (s) => s.isPalindrome, {
    'racecar': true,
    'Hello World': false,
    '': false,
  });
  _table('hasEscapedChars', (s) => s.hasEscapedChars, {
    'tab\there': true,
    'line\nbreak': true,
    'plain': false,
  });
  _table('hasWhitespace', (s) => s.hasWhitespace, {
    'Hello World': true,
    'HelloWorld': false,
    null: false,
  });
  _table('hasSpecial', (s) => s.hasSpecial, {
    'Hello, world!': true,
    'Hello world 42': false,
  });
  _table('hasSameCharacters', (s) => s.hasSameCharacters, {
    'ttttttt': true,
    'tTtT': true,
    'a': true,
    'ttttttt12': false,
    '': false,
  });

  group('isDivisibleBy', () {
    test('accepts int and String divisors', () {
      expect('10'.isDivisibleBy(5), isTrue);
      expect('10'.isDivisibleBy('2'), isTrue);
      expect('10'.isDivisibleBy(3), isFalse);
      expect('7.5'.isDivisibleBy(5), isFalse);
    });

    test('returns false for zero, invalid input or blank values', () {
      expect('10'.isDivisibleBy(0), isFalse);
      expect('10'.isDivisibleBy('x'), isFalse);
      expect('abc'.isDivisibleBy(2), isFalse);
      expect(''.isDivisibleBy(2), isFalse);
    });
  });

  group('isLength', () {
    test('checks minimum and optional maximum', () {
      expect('hello'.isLength(3), isTrue);
      expect('hello'.isLength(6), isFalse);
      expect('hello'.isLength(1, 5), isTrue);
      expect('hello'.isLength(1, 4), isFalse);
      expect(''.isLength(0), isFalse);
    });
  });

  group('isUuid', () {
    const v4 = '1b9d6bcd-bbfd-4b2d-9b5d-ab8dfbbd4bed';
    const v3 = 'a3bb189e-8bf9-3888-9912-ace4e6543002';
    const v5 = '886313e1-3b8a-5372-9b90-0c9aee199e5d';

    test('matches any version by default', () {
      expect(v4.isUuid(), isTrue);
      expect(v3.isUuid(), isTrue);
      expect('not-a-uuid'.isUuid(), isFalse);
    });

    test('checks a specific version', () {
      expect(v4.isUuid(4), isTrue);
      expect(v4.isUuid('3'), isFalse);
      expect(v3.isUuid(3), isTrue);
      expect(v5.isUuid(5), isTrue);
      expect(v5.isUuid(4), isFalse);
    });

    test('returns false for an unknown version or blank input', () {
      expect(v4.isUuid(7), isFalse);
      expect(''.isUuid(), isFalse);
    });
  });

  group('isISBN', () {
    test('validates ISBN-10 including X check digit', () {
      expect('0-306-40615-2'.isISBN(10), isTrue);
      expect('080442957X'.isISBN('10'), isTrue);
      expect('0306406153'.isISBN(10), isFalse);
      expect('03064'.isISBN(10), isFalse);
    });

    test('validates ISBN-13', () {
      expect('978-0-306-40615-7'.isISBN(13), isTrue);
      expect('9780306406158'.isISBN(13), isFalse);
      expect('978030640615'.isISBN(13), isFalse);
    });

    test('accepts either version when none is given', () {
      expect('0306406152'.isISBN(), isTrue);
      expect('9780306406157'.isISBN(), isTrue);
      expect('12345'.isISBN(), isFalse);
      expect('0306406152'.isISBN(11), isFalse);
      expect(''.isISBN(), isFalse);
    });
  });

  group('isIP', () {
    test('IPv4', () {
      expect('192.168.1.1'.isIP(4), isTrue);
      expect('255.255.255.255'.isIP('4'), isTrue);
      expect('256.1.1.1'.isIP(4), isFalse);
      expect('1.2.3'.isIP(4), isFalse);
    });

    test('IPv6', () {
      expect('2001:0db8:85a3:0000:0000:8a2e:0370:7334'.isIP(6), isTrue);
      expect('::1'.isIP(6), isTrue);
      expect('192.168.1.1'.isIP(6), isFalse);
    });

    test('either version when none is given', () {
      expect('10.0.0.1'.isIP(), isTrue);
      expect('fe80::1'.isIP(), isTrue);
      expect('hello'.isIP(), isFalse);
      expect('10.0.0.1'.isIP(5), isFalse);
      expect(''.isIP(), isFalse);
    });
  });

  group('isAnagramOf', () {
    test('ignores whitespace and order', () {
      expect('Hello World'.isAnagramOf('World Hello'), isTrue);
      expect('listen'.isAnagramOf('silent'), isTrue);
    });

    test('rejects different characters or lengths', () {
      expect('Hello World'.isAnagramOf('World Hello!'), isFalse);
      expect('abc'.isAnagramOf('abd'), isFalse);
      expect(''.isAnagramOf('abc'), isFalse);
      expect('abc'.isAnagramOf(''), isFalse);
    });
  });

  group('matches', () {
    test('uses a RegExp', () {
      expect('abc123'.matches(regex: RegExp(r'\d+')), isTrue);
      expect('abc'.matches(regex: RegExp(r'\d+')), isFalse);
    });

    test('uses a pattern with options', () {
      expect('ABC'.matches(pattern: 'abc'), isFalse);
      expect('ABC'.matches(pattern: 'abc', caseSensitive: false), isTrue);
      expect('a\nb'.matches(pattern: r'^b$', multiLine: true), isTrue);
      expect('a\nb'.matches(pattern: 'a.b', dotAll: true), isTrue);
    });

    test('returns false without a pattern or for blank input', () {
      expect('abc'.matches(), isFalse);
      expect(''.matches(pattern: '.*'), isFalse);
    });
  });

  group('equality helpers', () {
    test('equals compares against toString', () {
      expect('42'.equals(42), isTrue);
      expect('abc'.equals('abc'), isTrue);
      expect('abc'.equals('abd'), isFalse);
      expect('null'.equals(null), isFalse);
    });

    test('equalsIgnoreCase', () {
      expect('Hello'.equalsIgnoreCase('hELLO'), isTrue);
      expect('Hello World'.equalsIgnoreCase('hello'), isFalse);
      expect('Hello'.equalsIgnoreCase(null), isFalse);
      expect(''.equalsIgnoreCase(null), isTrue);
    });

    test('containsIgnoreCase', () {
      expect('Hello World'.containsIgnoreCase('hello'), isTrue);
      expect('Hello World'.containsIgnoreCase('bye'), isFalse);
      expect(''.containsIgnoreCase('a'), isFalse);
    });

    test('compareIgnoreCase orders strings ignoring case', () {
      expect('apple'.compareIgnoreCase('APPLE'), 0);
      expect('Apple'.compareIgnoreCase('banana'), isNegative);
      expect('banana'.compareIgnoreCase('Apple'), isPositive);
      // An empty string sorts before any non-empty string.
      expect(''.compareIgnoreCase('a'), isNegative);
      const String? missing = null;
      expect(missing.compareIgnoreCase(''), 0);
    });
  });

  group('collection helpers', () {
    test('anyChar', () {
      expect('abc1'.anyChar((c) => c == '1'), isTrue);
      expect('abc'.anyChar((c) => c == '1'), isFalse);
      expect(''.anyChar((c) => true), isFalse);
    });

    test('isIn', () {
      expect('b'.isIn(['a', 'b']), isTrue);
      expect('2'.isIn([1, 2, 3]), isTrue);
      expect('ell'.isIn('hello'), isTrue);
      expect('z'.isIn(['a', 'b']), isFalse);
      expect('a'.isIn(42), isFalse);
      expect('a'.isIn(null), isFalse);
      expect(''.isIn(['']), isFalse);
    });

    test('containsAny', () {
      expect('abracadabra'.containsAny(['a', 'p']), isTrue);
      expect('abracadabra'.containsAny(['x', null, '']), isFalse);
      expect(''.containsAny(['a']), isFalse);
    });

    test('containsAll', () {
      expect('abracadabra'.containsAll(['abra', 'cadabra']), isTrue);
      expect('abracadabra'.containsAll(['abra', 'xyz']), isFalse);
      expect(''.containsAll(['a']), isFalse);
    });

    test('containsAllCharacters', () {
      expect('Hello World'.containsAllCharacters('Hello'), isTrue);
      expect('Hello World'.containsAllCharacters('Hello!'), isFalse);
    });
  });

  group('file type validators', () {
    final cases = <String, bool Function(String)>{
      'photo.jpg': (s) => s.isImage,
      'PHOTO.PNG': (s) => s.isImage,
      'https://cdn.example.com/a/b.webp?x=1': (s) => s.isImage,
      'data:image/png;base64,AAAA': (s) => s.isImage,
      'song.mp3': (s) => s.isAudio,
      'SONG.FLAC': (s) => s.isAudio,
      'clip.mp4': (s) => s.isVideo,
      'notes.txt': (s) => s.isTxt,
      'letter.docx': (s) => s.isDoc,
      'sheet.xlsx': (s) => s.isExcel,
      'deck.pptx': (s) => s.isPPT,
      'Report.PDF': (s) => s.isPdf,
      'icon.svg': (s) => s.isSvg,
      'data.csv': (s) => s.isCsv,
      'feed.xml': (s) => s.isXml,
      'bundle.tar': (s) => s.isArchive,
      'config.json': (s) => s.isJsonFile,
    };
    cases.forEach((input, check) {
      test('$input is detected', () {
        expect(check(input), isTrue);
        expect(input.isFile, isTrue);
      });
    });

    test('rejects other extensions and blank input', () {
      expect('archive.mp3'.isImage, isFalse);
      expect('notes.md'.isTxt, isFalse);
      expect('program.exe'.isFile, isFalse);
      const String? missing = null;
      expect(missing.isFile, isFalse);
    });
  });

  group('RegexMatcher', () {
    test('matchMultiple returns true when any pattern matches', () {
      expect(
        RegexMatcher.matchMultiple('abc', [RegExp(r'\d'), RegExp('b')]),
        isTrue,
      );
      expect(RegexMatcher.matchMultiple('abc', [RegExp(r'\d')]), isFalse);
      expect(RegexMatcher.matchMultiple('', [RegExp('.*')]), isFalse);
    });

    test('matchFile checks extensions and mime types', () {
      final cases = <RegexFileType, List<String>>{
        RegexFileType.image: ['a.png', 'image/jpeg'],
        RegexFileType.svg: ['a.svg', 'image/svg+xml'],
        RegexFileType.audio: ['a.wav', 'audio/mpeg'],
        RegexFileType.video: ['a.mkv', 'video/mp4'],
        RegexFileType.txt: ['a.rtf', 'text/plain'],
        RegexFileType.doc: ['a.doc', 'application/msword'],
        RegexFileType.csv: ['a.csv', 'text/csv'],
        RegexFileType.excel: ['a.xls', 'application/vnd.ms-excel'],
        RegexFileType.ppt: ['a.ppt', 'application/vnd.ms-powerpoint'],
        RegexFileType.pdf: ['a.pdf', 'application/pdf'],
        RegexFileType.json: ['a.json', 'application/json'],
        RegexFileType.archive: ['a.zip', 'application/zip'],
        RegexFileType.xml: ['a.xml', 'text/xml'],
      };
      cases.forEach((type, inputs) {
        for (final input in inputs) {
          expect(RegexMatcher.matchFile(input, type), isTrue, reason: input);
        }
        expect(RegexMatcher.matchFile('a.unknown', type), isFalse);
      });
    });

    test('date regex accepts dd/mm/yyyy dates incl. leap days', () {
      expect(Regex.date.hasMatch('15/03/2024'), isTrue);
      expect(Regex.date.hasMatch('29-02-2024'), isTrue);
      expect(Regex.date.hasMatch('29.02.2023'), isFalse);
      expect(Regex.date.hasMatch('31/04/2024'), isFalse);
    });
  });
}
