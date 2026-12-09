import 'dart:convert';

import '../../constants/regex.dart';
import '../../constants/types.dart';
import './converters.dart';
import './sanitizers.dart';

/// Predicate/validation helpers for nullable strings.
extension StringValidators on String? {
  /// Returns `true` when this value is `null` or the literal string `'null'`.
  /// ### Example 1
  /// ```dart
  /// String? foo;
  /// bool isNull = foo.isNull; // returns true
  /// ```
  /// ### Example 2
  /// ```dart
  /// String foo = 'fff';
  /// bool isNull = foo.isNull; // returns false
  /// ```
  bool get isNull => this == null || (this != null && this! == 'null');

  /// Returns `true` when [isNull] is `false`.
  /// ### Example 1
  /// ```dart
  /// String? foo;
  /// bool isNull = foo.isNotNull; // returns false
  /// ```
  /// ### Example 2
  /// ```dart
  /// String foo = 'fff';
  /// bool isNull = foo.isNotNull; // returns true
  /// ```
  bool get isNotNull => !isNull;

  /// Checks if the `String` is Blank (null, empty or only white spaces).
  bool get isBlank => isNull || (this?.trim().isEmpty ?? true);

  /// Checks if the `String` is not blank (null, empty or only white spaces).
  bool get isNotBlank => !isBlank;

  /// Returns `true` when this value matches email format.
  bool get isEmail => isNotBlank && lowercase.matches(regex: MyRegex.email);

  /// Returns `true` when this value looks like a valid phone number.
  ///
  /// Requires length between 9 and 16 and regex match.
  bool get isPhoneNumber {
    if (isBlank) return false;

    if (this!.length > 16 || this!.length < 9) return false;

    return MyRegexMatcher.match(this, regex: MyRegex.phone);
  }

  /// Returns `true` when this value is an absolute URL.
  bool get isUrl => isNotBlank && (Uri.tryParse(this!)?.isAbsolute ?? false);

  /// Returns `true` when this value contains only Latin letters.
  bool get isAlpha => matches(regex: MyRegex.alpha);

  /// Checks if the `String` has only Latin characters.
  /// ### Example
  /// ```dart
  /// String foo = 'this is a τεστ';
  /// bool isLatin = foo.isLatin; // returns false
  /// String foo2 = 'this is hello world';
  /// bool isLatin2 = foo2.isLatin; // returns true
  /// ```
  bool get isLatin {
    if (isBlank) return false;

    return RegExp(r'^[a-zA-Z\s]+$').hasMatch(this!);
  }

  /// Returns `true` if the `String` contains only letters (Latin or Greek).
  ///
  /// ### Example
  ///
  /// ```dart
  /// String text = 'hello world';
  /// bool isLettersOnly = text.isLettersOnly; // Returns true
  /// ```
  bool get isLettersOnly {
    if (isBlank) return false;

    final onlyLetters = this!.onlyLetters;

    return onlyLetters?.length == this!.length;
  }

  /// Returns `true` when this value is alphanumeric.
  bool get isAlphanumeric => matches(regex: MyRegex.alphanumeric);

  /// Returns `true` when this value can be parsed as [num].
  bool get isNum => toNumOrNull() != null;

  /// Returns `true` when this value can be parsed as [int].
  bool get isInt => toIntOrNull() != null;

  /// Returns `true` when this value can be parsed as [double].
  bool get isDouble => toDoubleOrNull() != null;

  /// Returns `true` when this value matches base64 format.
  bool get isBase64 => matches(regex: MyRegex.base64);

  /// Returns `true` when this value is hexadecimal.
  bool get isHexadecimal => matches(regex: MyRegex.hexadecimal);

  /// Returns `true` when this value is a hex color.
  bool get isHexColor => matches(regex: MyRegex.hexColor);

  /// Returns `true` when all letters are lowercase.
  bool get isLowerCase => isNotBlank && this == lowercase;

  /// Returns `true` when all letters are uppercase.
  bool get isUpperCase => isNotBlank && this == uppercase;

  /// Checks whether the `String` is consisted of both upper and lower case letters.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String foo = 'Hello World';
  /// bool isMixedCase = foo.isMixedCase; // returns true;
  /// ```
  ///
  /// ```dart
  /// String foo = 'hello world';
  /// bool isMixedCase = foo.isMixedCase; // returns false;
  /// ```
  bool get isMixedCase {
    if (isBlank) return false;

    final hasUpper = RegExp('[A-Z]').hasMatch(this!);
    final hasLower = RegExp('[a-z]').hasMatch(this!);
    return hasUpper && hasLower;
  }

  /// Returns `true` when numeric value is divisible by [n] with no remainder.
  ///
  /// [n] can be `String` or `int`.
  bool isDivisibleBy(Object n) {
    if (isBlank) return false;

    assert(n is String || n is int, 'n can only be a String or Num');

    final int? number;

    if (n is int) {
      number = n;
    } else if (n is String) {
      number = int.tryParse(n);
    } else {
      return false;
    }
    if (number == null) return false;
    try {
      return double.parse(this!) % number == 0;
    } catch (e) {
      return false;
    }
  }

  /// Returns `true` when length is within `[min, max]`.
  ///
  /// If [max] is omitted, checks only `length >= min`.
  bool isLength(int min, [int? max]) {
    if (isBlank) return false;

    return this!.length >= min && (max == null || this!.length <= max);
  }

  /// Check if the string is a UUID (version 3, 4 or 5).
  bool isUuid([Object? version]) {
    if (isBlank) return false;

    if (version == null) {
      version = 'all';
    } else {
      version = version.toString();
    }

    final RegExp? pattern = MyRegex.uuid[version];

    return uppercase.matches(regex: pattern);
  }

  /// Checks whether the `String` is a valid Guid.
  ///
  /// ### Example
  /// ```dart
  /// String foo = '6d64-4396-8547-1ec1b86e081e';
  /// bool isGuid = foo.isGuid; // returns false
  /// ```
  /// ```dart
  /// String foo = '887b7923-6d64-4396-8547-1ec1b86e081e';
  /// bool isGuid = foo.isGuid; // returns true
  /// ```
  bool get isGuid => matches(regex: MyRegex.guid);

  /// Returns `true` when this value matches SHA-1 hash format.
  bool get isSha1 => matches(regex: MyRegex.sha1);

  /// Returns `true` when this value matches SHA-256 hash format.
  bool get isSha256 => matches(regex: MyRegex.sha256);

  /// Checks if the `String` provided is a valid credit card number using Luhn Algorithm.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String cc = '5104 4912 8031 9406';
  /// bool isCreditCard = cc.isCreditCard ; returns true;
  /// ```
  bool get isCreditCard {
    if (isBlank) return false;

    final String sanitized = this!.replaceAll(RegExp('[^0-9]+'), '');

    if (!sanitized.matches(regex: MyRegex.creditCard)) return false;

    // Luhn algorithm
    int sum = 0;
    String digit;
    bool shouldDouble = false;

    for (int i = sanitized.length - 1; i >= 0; i--) {
      digit = sanitized.substring(i, i + 1);
      int tmpNum = int.parse(digit);

      if (shouldDouble) {
        tmpNum *= 2;
        if (tmpNum >= 10) {
          sum += (tmpNum % 10) + 1;
        } else {
          sum += tmpNum;
        }
      } else {
        sum += tmpNum;
      }
      shouldDouble = !shouldDouble;
    }

    return (sum % 10 == 0);
  }

  /// Returns `true` when this value is a valid ISBN-10 or ISBN-13.
  bool isISBN([Object? version]) {
    if (isBlank) return false;

    if (version == null) return isISBN('10') || isISBN('13');

    version = version.toString();

    final String sanitized = this!.replaceAll(RegExp(r'[\s-]+'), '');
    int checksum = 0;

    if (version == '10') {
      if (!sanitized.matches(regex: MyRegex.isbn10Maybe)) return false;

      for (int i = 0; i < 9; i++) {
        checksum += (i + 1) * int.parse(sanitized[i]);
      }
      if (sanitized[9] == 'X') {
        checksum += 10 * 10;
      } else {
        checksum += 10 * int.parse(sanitized[9]);
      }
      return (checksum % 11 == 0);
    } else if (version == '13') {
      if (!sanitized.matches(regex: MyRegex.isbn13Maybe)) return false;

      final factor = [1, 3];
      for (int i = 0; i < 12; i++) {
        checksum += factor[i % 2] * int.parse(sanitized[i]);
      }
      return (int.parse(sanitized[12]) - ((10 - (checksum % 10)) % 10) == 0);
    }

    return false;
  }

  /// Returns `true` when this value is a valid IP address.
  ///
  /// [version] can be `4`, `6`, or `null` (checks both).
  bool isIP([Object? version]) {
    if (isBlank) return false;

    assert(
      version == null || version is String || version is int,
      'IP can only be a String or int',
    );

    version = version.toString();

    if (version == 'null') {
      return isIP(4) || isIP(6);
    } else if (version == '4') {
      if (!matches(regex: MyRegex.ipv4Maybe)) return false;

      final parts = this!.split('.')
        ..sort((a, b) => int.parse(a) - int.parse(b));
      return int.parse(parts[3]) <= 255;
    }
    return version == '6' && matches(regex: MyRegex.ipv6);
  }

  /// Returns `true` when this value matches MAC address format.
  bool get isMacAddress {
    if (isBlank) return false;

    return matches(regex: MyRegex.macAddress);
  }

  /// Checks if the `String` is a valid `json` format.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String foo = '{"name":"John","age":30,"cars":null}';
  /// bool isJson = foo.isJson; // returns true
  /// ```
  bool get isJson {
    if (isBlank) return false;

    try {
      json.decode(this!);
    } catch (e) {
      return false;
    }
    return true;
  }

  /// Checks if the string contains any multibyte characters.
  ///
  /// This function uses the `multibyte` regular expression pattern to determine
  /// if the string contains any characters outside the ASCII range (0x00 to 0x7F).
  ///
  /// ### Example
  ///
  /// ```dart
  /// String text = "Hello, こんにちは!";
  /// bool hasMultibyte = text.hasMultibyteCharacters(); // true
  /// ```
  bool get isMultibyte => matches(regex: MyRegex.multibyte);

  /// Checks whether the `String` is a valid ASCII string.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String foo = 'Hello World';
  /// bool isAscii = foo.isAscii; // returns true;
  /// ```
  ///
  /// ```dart
  /// String foo = 'œ∑´®†¥¨ˆøπ';
  /// bool isAscii = foo.isAscii; // returns false;
  /// ```
  bool get isAscii => matches(regex: MyRegex.ascii);

  /// Checks whether the `String` complies to below rules :
  ///  * At least 1 uppercase
  ///  * At least 1 special character
  ///  * At least 1 number
  ///  * At least 8 characters in length
  /// ### Example
  /// ```dart
  /// String foo = 'qwerty';
  /// bool isStrong = foo.isStrongPassword; // returns false
  /// ```
  /// ```dart
  /// String foo = 'IsTh!$Strong';
  /// bool isStrong = foo.isStrongPassword; // returns true
  /// ```
  bool get isStrongPassword {
    if (isBlank) return false;

    return MyRegex.password.hasMatch(this!);
  }

  /// Checks whether the `String` is an anagram of the provided `String`.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String foo = 'Hello World';
  /// bool isAnagram = foo.isAnagramOf('World Hello'); // returns true;
  /// ```
  ///
  /// ```dart
  /// String foo = 'Hello World';
  /// bool isAnagram = foo.isAnagramOf('World Hello!'); // returns false;
  /// ```
  bool isAnagramOf(String other) {
    if (isBlank || other.isBlank) return false;

    final String? word1 = removeWhiteSpace, word2 = other.removeWhiteSpace;

    if (word1.isBlank || word2.isBlank || word1?.length != word2?.length) {
      return false;
    }

    final Map<String, int> charCount = {};

    word1!
        .split('')
        .forEach((char) => charCount[char] = (charCount[char] ?? 0) + 1);

    word2!
        .split('')
        .forEach((char) => charCount[char] = (charCount[char] ?? 0) - 1);

    return charCount.values.every((count) => count == 0);
  }

  /// Checks whether the `String` is a palindrome.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String foo = 'Hello World';
  /// bool isPalindrome = foo.isPalindrome; // returns false;
  /// ```
  ///
  /// ```dart
  /// String foo = 'racecar';
  /// bool isPalindrome = foo.isPalindrome; // returns true;
  /// ```
  bool get isPalindrome {
    if (isBlank) return false;

    return this == reverse;
  }

  /// Returns `true` when escaped control characters are present.
  bool get hasEscapedChars {
    if (isBlank) return false;

    return this!.contains(MyRegex.escapedChar);
  }

  /// Checks whether the `String` has any whitespace characters.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String foo = 'Hello World';
  /// bool hasWhitespace = foo.hasWhitespace; // returns true;
  /// ```
  ///
  /// ```dart
  /// String foo = 'HelloWorld';
  /// bool hasWhitespace = foo.hasWhitespace; // returns false;
  /// ```
  bool get hasWhitespace {
    if (isBlank) return false;

    return this!.contains(MyRegex.whiteSpaces);
  }

  /// Returns `true` if this value contains any non-alphanumeric non-space char.
  ///
  /// A special character is defined as any character that is not a letter
  /// (a-z, A-Z), digit (0-9), or space.
  ///
  /// This function uses a regular expression to determine if the input string
  /// contains any special characters. If the string contains only valid characters
  /// (letters, digits, spaces), the function returns false. Otherwise, it returns true.
  ///
  /// Returns:
  /// - `true` if the input string contains any special characters, `false` otherwise.
  ///
  /// Example:
  /// ```dart
  /// String text = "Hello, world!";
  /// bool hasSpecialChar = text.hasSpecial; // true
  /// ```
  bool get hasSpecial => matches(regex: RegExp('[^a-zA-Z0-9 ]'));

  /// Returns `true` when all characters are equal (case-insensitive).
  ///
  /// ### Example
  /// ```dart
  /// String foo1 = 'ttttttt'
  /// bool hasSame1 = foo.hasSameCharacters; // true;
  /// ```
  /// ```dart
  /// String foo = 'ttttttt12'
  /// bool hasSame2 = foo.hasSameCharacters;  // false;
  /// ```
  bool get hasSameCharacters {
    if (isBlank) return false;

    if (this!.length > 1) {
      final b = this![0].lowercase;

      for (var i = 1; i < this!.length; i++) {
        final c = this![i].lowercase;
        if (c != b) return false;
      }
    }
    return true;
  }

  /// Returns `true` when this value matches [pattern] or [regex].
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

  /// Returns `true` if this value exactly equals [comparison].toString().
  bool equals(Object? comparison) {
    if (comparison == null) {
      // Explicitly check if `comparison` is null because calling `toString`
      // on `null` will return 'null'. This is an issue when comparing to
      // the string 'null'. Also, `str` will never be null so if `comparison`
      // is null we can simply return false.
      return false;
    }
    return this == comparison.toString();
  }

  /// Checks if the current string equals the specified [other] string, ignoring case.
  ///
  /// The [other] parameter specifies the string to search for.
  ///
  /// Returns `true` if the current string is equal to the [other] string, ignoring case, otherwise `false`.
  ///
  /// Example:
  /// ```dart
  /// print('Hello World'.equalsIgnoreCase('hello')); // Output: false
  /// ```
  bool equalsIgnoreCase(String? other) =>
      (isBlank && other == null) ||
      (isNotBlank && other.isNotBlank && lowercase == other.lowercase);

  /// Checks if the current string contains the specified [other] string, ignoring case.
  ///
  /// The [other] parameter specifies the string to search for.
  ///
  /// Returns `true` if the current string contains the [other] string, ignoring case, otherwise `false`.
  ///
  /// Example:
  /// ```dart
  /// print('Hello World'.containsIgnoreCase('hello')); // Output: true
  /// ```
  bool containsIgnoreCase(String other) {
    if (isBlank) return false;

    return lowercase!.contains(other.toLowerCase());
  }

  /// Compares this and [other] after converting to lower case.
  ///
  /// A `null` value is compared as the empty string.
  int compareIgnoreCase(String other) =>
      (this ?? '').toLowerCase().compareTo(other.toLowerCase());

  /// Returns `true` if any character satisfies [predicate].
  bool anyChar(Predicate<String> predicate) {
    if (isBlank) return false;

    return this!.split('').any((s) => predicate(s));
  }

  /// Returns `true` when this value exists in [values].
  bool isIn(Object? values) {
    if (isBlank || values == null) return false;

    if (values is String) return values.contains(this!);

    if (values is! Iterable) return false;

    for (final Object? value in values) {
      if (value.toString() == this) return true;
    }
    return false;
  }

  /// Checks if the `String` matches **ANY** of the given [patterns].
  ///
  /// ### Example
  ///
  /// ```dart
  /// bool contains = "abracadabra".containsAny(["a", "p"]); // returns true;
  /// ```
  bool containsAny(List<String?> patterns) {
    if (isNotBlank) {
      for (final String? item in patterns.where(
        (element) => element.isNotBlank,
      )) {
        if (this!.contains(item!)) return true;
      }
    }
    return false;
  }

  /// Checks if the `String` matches **ALL** given [patterns].
  ///
  /// ### Example
  ///
  /// ```dart
  /// bool contains = "abracadabra".containsAll(["abra", "cadabra"]); // true
  /// ```
  bool containsAll(List<String?> patterns) {
    for (final String? item in patterns.where(
      (element) => element.isNotBlank,
    )) {
      if (isBlank || !this!.contains(item!)) return false;
    }
    return true;
  }

  /// Checks whether all characters are contained in the `String`.
  ///
  /// The method is case sensitive by default.
  ///
  /// ### Example
  ///
  /// ```dart
  ///  String foo = 'Hello World';
  ///  bool containsAll = foo.containsAllCharacters('Hello'); // returns true;
  /// ```
  ///
  /// ```dart
  ///  String foo = 'Hello World';
  ///  bool containsAll = foo.containsAllCharacters('Hello!'); // returns false;
  /// ```
  bool containsAllCharacters(String pattern) => containsAll(pattern.split(''));
}

/// Validators that detect the kind of file a path, URL or MIME type refers to.
///
/// They are backed by the patterns in [MyRegex].
extension StringToFileValidators on String? {
  /// Returns `true` when this value is an image path/url/data URI.
  bool get isImage =>
      isNotBlank &&
      (matches(regex: MyRegex.image) ||
          matches(regex: MyRegex.imageUrl) ||
          this!.startsWith('data:image'));

  /// Returns `true` when this value is an audio file path/url.
  bool get isAudio => matches(regex: MyRegex.audio);

  /// Returns `true` when this value is a video file path/url.
  bool get isVideo => matches(regex: MyRegex.video);

  /// Returns `true` when this value is a text file path/url.
  bool get isTxt => matches(regex: MyRegex.txt);

  /// Returns `true` when this value is a Word document path/url.
  bool get isDoc => matches(regex: MyRegex.doc);

  /// Returns `true` when this value is an Excel file path/url.
  bool get isExcel => matches(regex: MyRegex.excel);

  /// Returns `true` when this value is a PowerPoint file path/url.
  bool get isPPT => matches(regex: MyRegex.ppt);

  /// Returns `true` when this value is a PDF file path/url.
  bool get isPdf => matches(regex: MyRegex.pdf);

  /// Returns `true` when this value is an SVG path/url.
  bool get isSvg => matches(regex: MyRegex.svg);

  /// Returns `true` when this value is a CSV path/url.
  bool get isCsv => matches(regex: MyRegex.csv);

  /// Returns `true` when this value is an XML path/url.
  bool get isXml => matches(regex: MyRegex.xml);

  /// Returns `true` when this value is an archive path/url.
  bool get isArchive => matches(regex: MyRegex.archive);

  /// Returns `true` when this value is a JSON file path/url.
  bool get isJsonFile => matches(regex: MyRegex.json);

  /// Returns `true` when this value matches any supported file type.
  bool get isFile =>
      isImage ||
      isSvg ||
      isVideo ||
      isAudio ||
      isPdf ||
      isDoc ||
      isPPT ||
      isExcel ||
      isTxt ||
      isXml ||
      isCsv ||
      isArchive ||
      isJsonFile;
}
