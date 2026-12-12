import 'dart:math';

import '../../constants/regex.dart';
import './operators.dart';
import './validators.dart';

/// Escapes [chars] for use inside a regex character class, so `-`, `]`, `^`
/// and `\` are taken literally.
String _charClass(String chars) =>
    chars.replaceAllMapped(RegExp(r'[\\\]\[\^\-]'), (m) => '\\${m[0]}');

/// Cleaning, trimming and masking helpers for nullable strings.
///
/// Blank input is returned unchanged unless a doc says otherwise.
extension MyStringSanitizers on String? {
  /// Fills each [char] placeholder in [mask] with the next character of this
  /// value. Characters left over when the mask runs out are dropped.
  ///
  /// ```dart
  /// '5551234567'.formatWithMask('(###) ###-####'); // (555) 123-4567
  /// ```
  String? formatWithMask(String mask, {String char = '#'}) {
    if (isBlank) return this;
    final out = StringBuffer();
    var index = 0;
    for (final m in mask.split('')) {
      if (m != char) {
        out.write(m);
      } else if (index < this!.length) {
        out.write(this![index++]);
      }
    }
    return out.toString();
  }

  /// Replaces every character with [char].
  ///
  /// ```dart
  /// 'secret'.obscure(); // ******
  /// ```
  String? obscure({String char = '*'}) =>
      isBlank ? this : char * this!.runes.length;

  /// Removes letters of any alphabet.
  String? get removeLetters =>
      isBlank ? this : this!.replaceAll(RegExp(r'\p{L}', unicode: true), '');

  /// Removes the digits `0`–`9`.
  String? get removeNumbers =>
      isBlank ? this : this!.replaceAll(RegExp(r'\d'), '');

  /// Keeps only the digits `0`–`9`.
  String? get onlyNumbers =>
      isBlank ? this : this!.replaceAll(RegExp('[^0-9]'), '');

  /// Keeps only ASCII letters (`a`–`z`, `A`–`Z`) and whitespace.
  String? get onlyLatin =>
      isBlank ? this : this!.replaceAll(RegExp(r'[^a-zA-Z\s]'), '');

  /// Keeps only letters of any alphabet and whitespace.
  ///
  /// ```dart
  /// 'Café 42!'.onlyLetters; // Café
  /// ```
  String? get onlyLetters => isBlank
      ? this
      : this!.replaceAll(RegExp(r'[^\p{L}\s]', unicode: true), '');

  /// Removes every character that is not a letter, a digit or whitespace, in
  /// any alphabet.
  ///
  /// ```dart
  /// "a;b[c]=d'é".removeSpecial; // abcdé
  /// ```
  String? get removeSpecial => isBlank
      ? this
      : this!.replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), '');

  /// Removes escaped characters such as `\n` and `\t`.
  String? get removeEscapedChars =>
      isBlank ? this : this!.replaceAll(MyRegex.escapedChar, '');

  /// Removes all whitespace.
  String? get removeWhiteSpace =>
      isBlank ? this : this!.replaceAll(MyRegex.whiteSpaces, '');

  /// Removes punctuation marks (Unicode category P), keeping letters of any
  /// alphabet, digits, symbols and whitespace.
  ///
  /// ```dart
  /// 'café, "ok"!'.removePunctuation; // café ok
  /// ```
  String? get removePunctuation =>
      isBlank ? this : this!.replaceAll(RegExp(r'\p{P}', unicode: true), '');

  /// Removes [chars] from both ends, or whitespace when [chars] is `null`.
  ///
  /// Each character of [chars] is taken literally, including `-`.
  ///
  /// ```dart
  /// '--a-b--'.strip('-'); // a-b
  /// ```
  String? strip([String? chars]) {
    if (isBlank) return this;
    if (chars == null) return this!.trim();
    final set = _charClass(chars);
    return this!.replaceAll(RegExp('^[$set]+|[$set]+\$'), '');
  }

  /// Removes HTML tags. This is a simple tag strip, not an HTML sanitizer.
  String? get stripHtml =>
      isBlank ? this : this!.replaceAll(RegExp('<[^>]*>'), '');

  /// Cuts this value to [length] characters, adding `...` when [ellipsis] is
  /// `true` and something was cut.
  ///
  /// ```dart
  /// 'Hello world'.truncate(length: 5, ellipsis: true); // Hello...
  /// ```
  String? truncate({int length = 10, bool ellipsis = false}) {
    if (isBlank || length <= 0 || length >= this!.length) return this;
    return this!.substring(0, length) + (ellipsis ? '...' : '');
  }

  /// Keeps [maxChars] characters, split between the start and the end, with
  /// `...` in between. Shorter values are returned unchanged.
  ///
  /// ```dart
  /// 'abcdefgh'.truncateMiddle(4); // ab...gh
  /// 'abcd'.truncateMiddle(4); // abcd
  /// ```
  String? truncateMiddle(int maxChars) {
    if (isBlank || maxChars <= 0 || maxChars >= this!.length) return this;
    final leftChars = (maxChars / 2).ceil();
    final rightChars = maxChars - leftChars;
    return '${this!.first(n: leftChars)}...${this!.last(n: rightChars)}';
  }

  /// This value with its characters in reverse order. Characters outside the
  /// Basic Multilingual Plane, such as emoji, stay intact.
  ///
  /// ```dart
  /// 'abc'.reversed(); // cba
  /// ```
  String? reversed() =>
      this == null ? null : String.fromCharCodes(this!.runes.toList().reversed);

  /// This value with its characters in random order. Pass [random] for
  /// repeatable results.
  String? shuffled([Random? random]) => this == null
      ? null
      : String.fromCharCodes(this!.runes.toList()..shuffle(random));

  /// Trims both ends and collapses every run of whitespace, including tabs
  /// and newlines, into one space.
  ///
  /// ```dart
  /// '  a \t\n b  '.trimAll; // a b
  /// ```
  String? get trimAll =>
      isBlank ? this : this!.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Removes [chars] from the start, or whitespace when [chars] is `null`.
  String? leftTrim([String? chars]) => this?.replaceAll(
    chars != null ? RegExp('^[${_charClass(chars)}]+') : RegExp(r'^\s+'),
    '',
  );

  /// Removes [chars] from the end, or whitespace when [chars] is `null`.
  String? rightTrim([String? chars]) => this?.replaceAll(
    chars != null ? RegExp('[${_charClass(chars)}]+\$') : RegExp(r'\s+$'),
    '',
  );

  /// Keeps only the characters in [chars].
  String? whitelist(String chars) =>
      this?.replaceAll(RegExp('[^${_charClass(chars)}]+'), '');

  /// Removes every character in [chars].
  String? blacklist(String chars) =>
      this?.replaceAll(RegExp('[${_charClass(chars)}]+'), '');

  /// Removes ASCII control characters, keeping `\n` and `\r` when
  /// [keepNewLines] is `true`.
  String? stripLow([bool keepNewLines = false]) {
    if (this == null) return null;
    final pattern = keepNewLines
        ? RegExp('[\x00-\x09\x0B\x0C\x0E-\x1F\x7F]+')
        : RegExp('[\x00-\x1F\x7F]+');
    return this!.replaceAll(pattern, '');
  }
}
