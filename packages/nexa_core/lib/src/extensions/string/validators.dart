import 'dart:convert';

import '../../constants/regex.dart';
import '../../constants/types.dart';
import './converters.dart';
import './sanitizers.dart';

/// Checks on nullable strings.
///
/// Unless a doc says otherwise, every check is `false` for `null` and for
/// blank text.
extension MyStringValidators on String? {
  /// `true` when this value is `null`.
  ///
  /// The text `'null'` is an ordinary string, so `'null'.isNull` is `false`.
  bool get isNull => this == null;

  /// `true` when this value is not `null`.
  bool get isNotNull => this != null;

  /// `true` when this value is `null`, empty, or only whitespace.
  ///
  /// ```dart
  /// '  '.isBlank; // true
  /// 'null'.isBlank; // false
  /// ```
  bool get isBlank => this == null || this!.trim().isEmpty;

  /// `true` when this value has at least one non-whitespace character.
  bool get isNotBlank => !isBlank;

  /// `true` for an email address such as `name@example.com`.
  bool get isEmail => isNotBlank && MyRegex.email.hasMatch(this!.trim());

  /// `true` for a phone number of 3 to 15 digits, optionally with a leading
  /// `+`, spaces, dashes, dots and brackets.
  ///
  /// ```dart
  /// '+1 (555) 123-4567'.isPhoneNumber; // true
  /// ```
  bool get isPhoneNumber => isNotBlank && MyRegex.phone.hasMatch(this!.trim());

  /// `true` for an absolute URL with a host, such as
  /// `https://example.com/page`.
  ///
  /// Scheme-only text such as `mailto:a@b.c` or `a:b` is not a URL here.
  bool get isUrl {
    if (isBlank) return false;
    final uri = Uri.tryParse(this!.trim());
    return uri != null && uri.isAbsolute && uri.host.isNotEmpty;
  }

  /// `true` when this value is only ASCII letters (`a`–`z`, `A`–`Z`).
  bool get isAlpha => matches(regex: MyRegex.alpha);

  /// `true` when this value is only letters, in any alphabet, and
  /// whitespace.
  ///
  /// ```dart
  /// 'Café crème'.isLettersOnly; // true
  /// 'R2D2'.isLettersOnly; // false
  /// ```
  bool get isLettersOnly =>
      isNotBlank && RegExp(r'^[\p{L}\s]+$', unicode: true).hasMatch(this!);

  /// `true` when this value is only ASCII letters and digits.
  bool get isAlphanumeric => matches(regex: MyRegex.alphanumeric);

  /// `true` when this value parses as a finite number.
  bool get isNum => toNumOrNull() != null;

  /// `true` when this value parses as an integer.
  bool get isInt => toIntOrNull() != null;

  /// `true` when this value parses as a finite double.
  bool get isDouble => toDoubleOrNull() != null;

  /// `true` for Base64 text.
  bool get isBase64 => matches(regex: MyRegex.base64);

  /// `true` for hexadecimal digits.
  bool get isHexadecimal => matches(regex: MyRegex.hexadecimal);

  /// `true` for a hex color such as `#FFF` or `#FF00FF80`.
  bool get isHexColor => matches(regex: MyRegex.hexColor);

  /// `true` when this value has at least one letter and no uppercase letters.
  ///
  /// ```dart
  /// 'hello 1'.isLowerCase; // true
  /// '123'.isLowerCase; // false
  /// ```
  bool get isLowerCase => _hasCasedLetter && this! == this!.toLowerCase();

  /// `true` when this value has at least one letter and no lowercase letters.
  bool get isUpperCase => _hasCasedLetter && this! == this!.toUpperCase();

  bool get _hasCasedLetter =>
      isNotBlank && this!.toLowerCase() != this!.toUpperCase();

  /// `true` when this value has both uppercase and lowercase letters.
  bool get isMixedCase =>
      isNotBlank &&
      this! != this!.toLowerCase() &&
      this! != this!.toUpperCase();

  /// `true` when this value is a number divisible by [n].
  ///
  /// Returns `false` when [n] is `0` or this value is not a number.
  ///
  /// ```dart
  /// '12'.isDivisibleBy(4); // true
  /// ```
  bool isDivisibleBy(int n) {
    final value = toNumOrNull();
    return value != null && n != 0 && value % n == 0;
  }

  /// `true` when the length is at least [min] and, when given, at most [max].
  bool isLength(int min, [int? max]) {
    if (isBlank) return false;
    return this!.length >= min && (max == null || this!.length <= max);
  }

  /// `true` for a UUID of [version] 3, 4 or 5, or any of them when [version]
  /// is `null`.
  ///
  /// ```dart
  /// '887b7923-6d64-4396-8547-1ec1b86e081e'.isUuid(4); // true
  /// ```
  bool isUuid([int? version]) {
    if (isBlank) return false;
    final pattern = MyRegex.uuid[version?.toString() ?? 'all'];
    return pattern != null && pattern.hasMatch(this!);
  }

  /// `true` for a GUID such as `887b7923-6d64-4396-8547-1ec1b86e081e`.
  bool get isGuid => matches(regex: MyRegex.guid);

  /// `true` for a SHA-1 hash.
  bool get isSha1 => matches(regex: MyRegex.sha1);

  /// `true` for a SHA-256 hash.
  bool get isSha256 => matches(regex: MyRegex.sha256);

  /// `true` for a credit card number that passes the Luhn check. Spaces and
  /// dashes are ignored.
  bool get isCreditCard {
    if (isBlank) return false;
    final sanitized = this!.replaceAll(RegExp('[^0-9]+'), '');
    if (!MyRegex.creditCard.hasMatch(sanitized)) return false;

    var sum = 0;
    var shouldDouble = false;
    for (var i = sanitized.length - 1; i >= 0; i--) {
      var digit = sanitized.codeUnitAt(i) - 0x30;
      if (shouldDouble) {
        digit *= 2;
        if (digit >= 10) digit -= 9;
      }
      sum += digit;
      shouldDouble = !shouldDouble;
    }
    return sum % 10 == 0;
  }

  /// `true` for a valid ISBN of [version] 10 or 13, or either when [version]
  /// is `null`. Spaces and dashes are ignored.
  ///
  /// ```dart
  /// '978-3-16-148410-0'.isISBN(); // true
  /// ```
  bool isISBN([int? version]) {
    if (isBlank) return false;
    if (version == null) return isISBN(10) || isISBN(13);

    final sanitized = this!.replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
    var checksum = 0;
    if (version == 10) {
      if (!MyRegex.isbn10Maybe.hasMatch(sanitized)) return false;
      for (var i = 0; i < 9; i++) {
        checksum += (i + 1) * int.parse(sanitized[i]);
      }
      checksum += 10 * (sanitized[9] == 'X' ? 10 : int.parse(sanitized[9]));
      return checksum % 11 == 0;
    }
    if (version == 13) {
      if (!MyRegex.isbn13Maybe.hasMatch(sanitized)) return false;
      for (var i = 0; i < 12; i++) {
        checksum += (i.isEven ? 1 : 3) * int.parse(sanitized[i]);
      }
      return int.parse(sanitized[12]) == (10 - checksum % 10) % 10;
    }
    return false;
  }

  /// `true` for an IP address of [version] 4 or 6, or either when [version]
  /// is `null`.
  ///
  /// ```dart
  /// '192.168.0.1'.isIP(4); // true
  /// '::1'.isIP(); // true
  /// ```
  bool isIP([int? version]) {
    if (isBlank) return false;
    if (version == null) return isIP(4) || isIP(6);
    if (version == 4) {
      if (!matches(regex: MyRegex.ipv4Maybe)) return false;
      return this!.split('.').every((part) => int.parse(part) <= 255);
    }
    return version == 6 && matches(regex: MyRegex.ipv6);
  }

  /// `true` for a MAC address such as `00:1A:2B:3C:4D:5E`.
  bool get isMacAddress => matches(regex: MyRegex.macAddress);

  /// `true` when this value is valid JSON.
  bool get isJson {
    if (isBlank) return false;
    try {
      json.decode(this!);
      return true;
    } on FormatException {
      return false;
    }
  }

  /// `true` when this value contains a character outside ASCII.
  bool get isMultibyte => matches(regex: MyRegex.multibyte);

  /// `true` when this value is only ASCII characters.
  bool get isAscii => matches(regex: MyRegex.ascii);

  /// `true` for a strong password, as defined by [MyRegex.password].
  bool get isStrongPassword => isNotBlank && MyRegex.password.hasMatch(this!);

  /// `true` when this value and [other] use the same characters the same
  /// number of times, ignoring whitespace.
  ///
  /// ```dart
  /// 'listen'.isAnagramOf('silent'); // true
  /// ```
  bool isAnagramOf(String other) {
    if (isBlank || other.isBlank) return false;
    final word1 = removeWhiteSpace!, word2 = other.removeWhiteSpace!;
    if (word1.length != word2.length) return false;
    final counts = <int, int>{};
    for (final rune in word1.runes) {
      counts[rune] = (counts[rune] ?? 0) + 1;
    }
    for (final rune in word2.runes) {
      counts[rune] = (counts[rune] ?? 0) - 1;
    }
    return counts.values.every((count) => count == 0);
  }

  /// `true` when this value reads the same backwards. The check is exact:
  /// case, spaces and punctuation count.
  ///
  /// ```dart
  /// 'racecar'.isPalindrome; // true
  /// 'Racecar'.isPalindrome; // false
  /// ```
  bool get isPalindrome => isNotBlank && this == reversed();

  /// `true` when this value contains an escaped character such as `\n`.
  bool get hasEscapedChars => isNotBlank && this!.contains(MyRegex.escapedChar);

  /// `true` when this value contains whitespace.
  bool get hasWhitespace => isNotBlank && this!.contains(MyRegex.whiteSpaces);

  /// `true` when this value contains a character that is not a letter, a
  /// digit or whitespace. Letters and digits of any alphabet count as normal.
  ///
  /// ```dart
  /// 'café'.hasSpecial; // false
  /// 'a&b'.hasSpecial; // true
  /// ```
  bool get hasSpecial =>
      isNotBlank && RegExp(r'[^\p{L}\p{N}\s]', unicode: true).hasMatch(this!);

  /// `true` when every character is the same, ignoring case.
  bool get hasSameCharacters {
    if (isBlank) return false;
    final lower = this!.toLowerCase();
    return lower.split('').every((c) => c == lower[0]);
  }

  /// `true` when this value matches [regex], or [pattern] built with the
  /// given flags.
  bool matches({
    RegExp? regex,
    String? pattern,
    bool multiLine = false,
    bool caseSensitive = true,
    bool unicode = false,
    bool dotAll = false,
  }) {
    return MyRegexMatcher.match(
      this,
      regex: regex,
      pattern: pattern,
      multiLine: multiLine,
      caseSensitive: caseSensitive,
      unicode: unicode,
      dotAll: dotAll,
    );
  }

  /// `true` when this value equals `comparison.toString()`. `false` when
  /// [comparison] is `null`.
  bool equals(Object? comparison) =>
      comparison != null && this == comparison.toString();

  /// `true` when this value and [other] are equal ignoring case, or both are
  /// `null`.
  ///
  /// ```dart
  /// 'Hello'.equalsIgnoreCase('hello'); // true
  /// ''.equalsIgnoreCase(''); // true
  /// ```
  bool equalsIgnoreCase(String? other) {
    if (this == null || other == null) return this == other;
    return this!.toLowerCase() == other.toLowerCase();
  }

  /// `true` when this value contains [other], ignoring case.
  bool containsIgnoreCase(String other) =>
      this != null && this!.toLowerCase().contains(other.toLowerCase());

  /// Compares this value with [other] ignoring case; `null` sorts as `''`.
  int compareIgnoreCase(String other) =>
      (this ?? '').toLowerCase().compareTo(other.toLowerCase());

  /// `true` when any character matches [predicate].
  bool anyChar(Predicate<String> predicate) =>
      isNotBlank && this!.split('').any(predicate);

  /// `true` when [values] contains this value, comparing each with
  /// `toString()`.
  ///
  /// ```dart
  /// '2'.isIn([1, 2, 3]); // true
  /// ```
  bool isIn(Iterable<Object?> values) =>
      this != null && values.any((value) => value?.toString() == this);

  /// `true` when this value contains any of [patterns]. Blank patterns are
  /// ignored.
  bool containsAny(List<String?> patterns) =>
      isNotBlank &&
      patterns.any((pattern) => pattern.isNotBlank && this!.contains(pattern!));

  /// `true` when this value contains every one of [patterns]. Blank patterns
  /// are ignored, so an empty list gives `true`.
  bool containsAll(List<String?> patterns) => patterns
      .where((pattern) => pattern.isNotBlank)
      .every((pattern) => this != null && this!.contains(pattern!));

  /// `true` when this value contains every character of [pattern].
  bool containsAllCharacters(String pattern) => containsAll(pattern.split(''));
}

/// File-type checks for a file name, path, URL or MIME type.
///
/// Each check matches the file extension or the MIME type, so both
/// `'photo.png'.isImage` and `'image/png'.isImage` are `true`.
extension MyStringFileValidators on String? {
  bool _isType(MyFileType type) => MyRegexMatcher.matchFile(this, type);

  /// `true` for a raster image file or MIME type, an image URL, or a
  /// `data:image` URI. SVG is matched by [isSvg] instead.
  bool get isImage =>
      _isType(MyFileType.image) ||
      matches(regex: MyRegex.imageUrl) ||
      (this?.startsWith('data:image') ?? false);

  /// `true` for an audio file.
  bool get isAudio => _isType(MyFileType.audio);

  /// `true` for a video file.
  bool get isVideo => _isType(MyFileType.video);

  /// `true` for a plain-text file.
  bool get isTxt => _isType(MyFileType.txt);

  /// `true` for a Word document.
  bool get isDoc => _isType(MyFileType.doc);

  /// `true` for a spreadsheet.
  bool get isExcel => _isType(MyFileType.excel);

  /// `true` for a PowerPoint presentation.
  bool get isPpt => _isType(MyFileType.ppt);

  /// `true` for a PDF.
  bool get isPdf => _isType(MyFileType.pdf);

  /// `true` for an SVG image.
  bool get isSvg => _isType(MyFileType.svg);

  /// `true` for a CSV file.
  bool get isCsv => _isType(MyFileType.csv);

  /// `true` for an XML file.
  bool get isXml => _isType(MyFileType.xml);

  /// `true` for an archive such as zip, rar or 7z.
  bool get isArchive => _isType(MyFileType.archive);

  /// `true` for a JSON file.
  bool get isJsonFile => _isType(MyFileType.json);

  /// `true` when this value is any of the file types above.
  bool get isKnownFileType => isImage || MyFileType.values.any(_isType);
}
