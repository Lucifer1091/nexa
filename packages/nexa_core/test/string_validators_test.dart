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
    'null': false,
    '': false,
    'fff': false,
  });
  _table('isNotNull', (s) => s.isNotNull, {null: false, 'fff': true});
  _table('isBlank', (s) => s.isBlank, {
    null: true,
    '': true,
    '  \t\n': true,
    ' a ': false,
    'null': false,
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
    '+1 (555) 123-4567': true,
    '12': false, // too few digits
    '12345678901234567': false, // too long
    'abcdefghij': false,
    null: false,
  });
  _table('isUrl', (s) => s.isUrl, {
    'https://example.com/path?q=1': true,
    'ftp://files.example.com': true,
    'example.com': false,
    '/relative/path': false,
    'mailto:a@b.com': false,
    'a:b': false,
    '': false,
  });
  _table('isAlpha', (s) => s.isAlpha, {
    'abcXYZ': true,
    'abc1': false,
    'ab c': false,
    '': false,
  });
  _table('isLettersOnly', (s) => s.isLettersOnly, {
    'this is hello world': true,
    'Café crème τεστ': true,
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
    'NaN': false,
    'Infinity': false,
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
    '#abcd': true,
    '#A1B2C3D4': true,
    '#abcde': false,
    '#ggg': false,
  });
  _table('isLowerCase', (s) => s.isLowerCase, {
    'hello world': true,
    'Hello': false,
    '123': false,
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
      expect('10'.isDivisibleBy(2), isTrue);
      expect('10'.isDivisibleBy(3), isFalse);
      expect('7.5'.isDivisibleBy(5), isFalse);
    });

    test('returns false for zero, invalid input or blank values', () {
      expect('10'.isDivisibleBy(0), isFalse);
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
      expect(v4.isUuid(3), isFalse);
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
      expect('080442957X'.isISBN(10), isTrue);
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
      expect('255.255.255.255'.isIP(4), isTrue);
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
      expect(''.equalsIgnoreCase(null), isFalse);
      expect(''.equalsIgnoreCase(''), isTrue);
      expect((null as String?).equalsIgnoreCase(null), isTrue);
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
      expect('ell'.isIn(['hello']), isFalse, reason: 'no substring search');
      expect('z'.isIn(['a', 'b']), isFalse);
      expect('a'.isIn(const []), isFalse);
      expect(''.isIn(['']), isTrue);
      expect((null as String?).isIn([null]), isFalse);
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
      'deck.pptx': (s) => s.isPpt,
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
        expect(input.isKnownFileType, isTrue);
      });
    });

    test('rejects other extensions and blank input', () {
      expect('archive.mp3'.isImage, isFalse);
      expect('notes.md'.isTxt, isFalse);
      expect('program.exe'.isKnownFileType, isFalse);
      const String? missing = null;
      expect(missing.isKnownFileType, isFalse);
    });

    test('MIME types are recognised', () {
      expect('image/png'.isImage, isTrue);
      expect('application/pdf'.isPdf, isTrue);
      expect('image/svg+xml'.isImage, isFalse);
      expect('image/svg+xml'.isSvg, isTrue);
    });
  });

  group('MyRegexMatcher', () {
    test('matchMultiple returns true when any pattern matches', () {
      expect(
        MyRegexMatcher.matchMultiple('abc', [RegExp(r'\d'), RegExp('b')]),
        isTrue,
      );
      expect(MyRegexMatcher.matchMultiple('abc', [RegExp(r'\d')]), isFalse);
      expect(MyRegexMatcher.matchMultiple('', [RegExp('.*')]), isFalse);
    });

    test('matchFile checks extensions and mime types', () {
      final cases = <MyFileType, List<String>>{
        MyFileType.image: ['a.png', 'image/jpeg'],
        MyFileType.svg: ['a.svg', 'image/svg+xml'],
        MyFileType.audio: ['a.wav', 'audio/mpeg'],
        MyFileType.video: ['a.mkv', 'video/mp4'],
        MyFileType.txt: ['a.rtf', 'text/plain'],
        MyFileType.doc: ['a.doc', 'application/msword'],
        MyFileType.csv: ['a.csv', 'text/csv'],
        MyFileType.excel: ['a.xls', 'application/vnd.ms-excel'],
        MyFileType.ppt: ['a.ppt', 'application/vnd.ms-powerpoint'],
        MyFileType.pdf: ['a.pdf', 'application/pdf'],
        MyFileType.json: ['a.json', 'application/json'],
        MyFileType.archive: ['a.zip', 'application/zip'],
        MyFileType.xml: ['a.xml', 'text/xml'],
      };
      cases.forEach((type, inputs) {
        for (final input in inputs) {
          expect(MyRegexMatcher.matchFile(input, type), isTrue, reason: input);
        }
        expect(MyRegexMatcher.matchFile('a.unknown', type), isFalse);
      });
    });

    test('date regex accepts dd/mm/yyyy dates incl. leap days', () {
      expect(MyRegex.date.hasMatch('15/03/2024'), isTrue);
      expect(MyRegex.date.hasMatch('29-02-2024'), isTrue);
      expect(MyRegex.date.hasMatch('29.02.2023'), isFalse);
      expect(MyRegex.date.hasMatch('31/04/2024'), isFalse);
    });
  });

  group('MyRegex', () {
    void check(RegExp regex, Map<String, bool> cases) {
      cases.forEach((input, expected) {
        expect(regex.hasMatch(input), expected, reason: input);
      });
    }

    test('phone accepts real formats and rejects junk', () {
      check(MyRegex.phone, {
        '+1 (555) 123-4567': true,
        '(210) 123-4567': true,
        '(555)123-4567': true,
        '+30 6912345678': true,
        '555.123.4567': true,
        '++++1': false,
        '1-----': false,
        '555)123': false,
        '12': false,
        '1234567890123456': false,
      });
    });

    test('creditCard accepts Mastercard 2-series and UnionPay', () {
      check(MyRegex.creditCard, {
        '2221000000000009': true,
        '2720990000000007': true,
        '6200000000000005': true,
        '2220000000000000': false,
        '2721000000000000': false,
      });
    });

    test('uuid and email ignore case', () {
      const v4 = '9b2f8a1e-3c4d-4e5f-8a6b-7c8d9e0f1a2b';
      expect(MyRegex.uuid['4']!.hasMatch(v4), isTrue);
      expect(MyRegex.uuid['all']!.hasMatch(v4.toUpperCase()), isTrue);
      expect(MyRegex.email.hasMatch('John@Example.COM'), isTrue);
    });

    test('uuid map cannot be modified', () {
      expect(() => MyRegex.uuid['7'] = RegExp(''), throwsUnsupportedError);
    });

    test('mime types ignore case and parameters', () {
      check(MyRegex.mimeTypeJson, {
        'application/json; charset=utf-8': true,
        'Application/JSON': true,
        'application/jsonx': false,
      });
      check(MyRegex.mimeTypeTxt, {
        'text/plain;charset=UTF-8': true,
        'text/rtf': true,
      });
      check(MyRegex.mimeTypeExcel, {'application/vndXms-excel': false});
      check(MyRegex.mimeTypePpt, {'application/vndXms-powerpoint': false});
    });

    test('archive detects 7z, rar, gzip and bzip2', () {
      for (final input in [
        'application/x-7z-compressed',
        'application/x-rar-compressed',
        'application/vnd.rar',
        'application/gzip',
        'application/x-bzip2',
        'a.bz2',
        'a.tgz',
      ]) {
        expect(
          MyRegexMatcher.matchFile(input, MyFileType.archive),
          isTrue,
          reason: input,
        );
      }
    });

    test('svg is never an image', () {
      expect(
        MyRegexMatcher.matchFile('image/svg+xml', MyFileType.image),
        isFalse,
      );
      expect(MyRegexMatcher.matchFile('a.svg', MyFileType.image), isFalse);
      expect(MyRegexMatcher.matchFile('image/svg+xml', MyFileType.svg), isTrue);
    });

    test('newer image and audio extensions', () {
      check(MyRegex.image, {'a.HEIC': true, 'a.avif': true, 'a.ico': true});
      check(MyRegex.audio, {'a.m4a': true, 'a.opus': true});
    });

    test('imageUrl matches whole image URLs', () {
      check(MyRegex.imageUrl, {
        'https://x.com/A.JPG': true,
        'https://x.com:8080/a.jpg': true,
        'https://x.com/a%20b.png': true,
        'https://x.com/~u/a.png?w=1#top': true,
        'http:a.png': false,
        'https://x.com/a.png.html': false,
        'ftp://x.com/a.png': false,
      });
    });

    test('password accepts any special character', () {
      check(MyRegex.password, {
        'Abcdef1%': true,
        'Abcdef1_': true,
        'Abcdef12': false,
        'Abcdef1 ': false,
      });
    });

    test('ipv6 accepts embedded IPv4', () {
      check(MyRegex.ipv6, {
        '::ffff:192.168.1.1': true,
        '::192.168.1.1': true,
        '64:ff9b::192.0.2.33': true,
        '1:2:3:4:5:6:1.2.3.4': true,
        '::ffff:256.1.1.1': false,
        '::1': true,
      });
    });

    test('sha256 matches its documented example', () {
      expect(
        MyRegex.sha256.hasMatch(
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        ),
        isTrue,
      );
    });
  });

  group('MyRegexMatcher.match', () {
    test('an empty pattern never matches', () {
      expect(MyRegexMatcher.match('a', pattern: ''), isFalse);
      expect(MyRegexMatcher.match('a'), isFalse);
    });

    test('flags apply to pattern', () {
      expect(MyRegexMatcher.match('ABC', pattern: 'abc'), isFalse);
      expect(
        MyRegexMatcher.match('ABC', pattern: 'abc', caseSensitive: false),
        isTrue,
      );
    });

    test('matchFile handles null input', () {
      expect(MyRegexMatcher.matchFile(null, MyFileType.pdf), isFalse);
    });
  });
}
