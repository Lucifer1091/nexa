import 'dart:math';

import 'validators.dart';

/// Conversion helpers for nullable strings.
extension MyStringConverters on String? {
  /// Returns this value when non-blank, otherwise [value].
  ///
  /// Example:
  /// ```dart
  /// final String? name = '  ';
  /// final resolved = name.getOrDefault('Guest'); // Guest
  /// ```
  String getOrDefault(String value) => isNotBlank ? this! : value;

  /// Returns this value when non-blank, otherwise `null`.
  String? getOrNull() => isNotBlank ? this : null;

  /// Parses this value as `int` with optional [radix], or `0` on failure.
  int toInt({int radix = 10}) => toIntOr(0, radix: radix);

  /// Parses this value as `int` with optional [radix], or `null` on failure.
  int? toIntOrNull({int radix = 10}) =>
      isNotBlank ? int.tryParse(this!, radix: radix) : null;

  /// Parses this value as `int` with optional [radix], or [value] on failure.
  int toIntOr(int value, {int radix = 10}) =>
      toIntOrNull(radix: radix) ?? value;

  /// Parses this value as `double`, or `0` on failure.
  double toDouble() => toDoubleOr(0);

  /// Parses this value as a finite [double], or `null` when it is blank, not
  /// a number, `NaN` or infinite.
  double? toDoubleOrNull() {
    final value = isNotBlank ? double.tryParse(this!) : null;
    return value != null && value.isFinite ? value : null;
  }

  /// Parses this value as `double`, or [value] on failure.
  double toDoubleOr(double value) => toDoubleOrNull() ?? value;

  /// Parses this value as a [num], or `0` when it is not a finite number.
  num toNum() => toNumOr(0);

  /// Parses this value as a finite [num], or `null` when it is blank, not a
  /// number, `NaN` or infinite.
  num? toNumOrNull() {
    final value = isNotBlank ? num.tryParse(this!) : null;
    return value != null && value.isFinite ? value : null;
  }

  /// Parses this value as [num], or [value] on failure.
  num toNumOr(num value) => toNumOrNull() ?? value;

  /// Parses this value as `bool`, or `false` when unrecognized.
  bool toBool() => toBoolOr(false);

  /// Parses `true`/`false`, `yes`/`no` and `1`/`0`, ignoring case and
  /// surrounding whitespace. Returns `null` for anything else.
  ///
  /// ```dart
  /// ' Yes '.toBoolOrNull(); // true
  /// 'maybe'.toBoolOrNull(); // null
  /// ```
  bool? toBoolOrNull() {
    if (isBlank) return null;
    return switch (this!.trim().toLowerCase()) {
      '1' || 'true' || 'yes' => true,
      '0' || 'false' || 'no' => false,
      _ => null,
    };
  }

  /// Parses this value as `bool`, or [value] when unrecognized.
  bool toBoolOr(bool value) => toBoolOrNull() ?? value;

  /// Parses this Roman numeral string into an integer.
  ///
  /// Returns `null` when this value is `null`.
  /// Throws [ArgumentError] when non-null input is not a valid canonical Roman numeral.
  int? get fromRomanNumeral => this == null ? null : _parseRomanNumeral(this!);

  /// The value in [values] whose name equals this value, ignoring case and
  /// surrounding whitespace.
  ///
  /// When nothing matches, returns the result of [orElse], or `null` when
  /// [orElse] is not given.
  ///
  /// ```dart
  /// 'BANANA'.toEnum(values: Fruit.values); // Fruit.banana
  /// 'kiwi'.toEnum(values: Fruit.values); // null
  /// ```
  T? toEnum<T extends Enum>({
    required Iterable<T> values,
    T Function()? orElse,
  }) {
    if (isNotBlank) {
      final name = this!.trim().toLowerCase();
      for (final value in values) {
        if (value.name.toLowerCase() == name) return value;
      }
    }
    return orElse?.call();
  }

  /// The characters of this value as a list, keeping characters outside the
  /// Basic Multilingual Plane, such as emoji, whole. Empty for `null`.
  ///
  /// ```dart
  /// 'a👍b'.toCharList(); // [a, 👍, b]
  /// ```
  List<String> toCharList() =>
      this == null ? [] : this!.runes.map(String.fromCharCode).toList();

  /// Splits this string into lines using `\n` or `\r\n`.
  ///
  /// Returns an empty list when this value is `null`.
  ///
  /// Example:
  /// ```dart
  /// final lines = 'hello\nworld'.splitLines; // ['hello', 'world']
  /// ```
  List<String> get splitLines {
    if (isNull) return [];

    return this!.split(RegExp(r'\r?\n'));
  }

  /// Splits this string into chunks with the given [size].
  ///
  /// Returns an empty iterable when this value is blank.
  ///
  /// Throws [ArgumentError] when [size] is less than or equal to `0`.
  ///
  /// Example:
  /// ```dart
  /// 'abcdef'.chunks(2).toList(); // ['ab', 'cd', 'ef']
  /// ```
  Iterable<String> chunks(int size) sync* {
    if (size <= 0) {
      throw ArgumentError.value(size, 'size', 'Should be more than zero');
    }

    if (isBlank) return;

    final total = this!.length;

    if (total <= size) {
      yield this!;
    } else {
      var start = 0;
      do {
        final end = start + size;
        yield this!.substring(start, min(end, total));
        start = end;
      } while (start < total);
    }
  }

  /// Splits this value into: before first [pattern], matched [pattern], and after.
  ///
  /// Example:
  /// ```dart
  /// 'word'.partition('or'); // ['w', 'or', 'd']
  /// ```
  ///
  /// If [pattern] is not found, returns `[this, '', '']`.
  /// Returns `[]` for blank input.
  ///
  /// Example:
  /// ```dart
  /// 'word'.partition('z'); // ['word', '', '']
  /// ```
  List<String> partition(Pattern pattern) {
    if (isBlank) return [];

    final matches = pattern.allMatches(this!);

    if (matches.isEmpty) return [this!, '', ''];

    final matchStart = matches.first.start;
    final matchEnd = matches.first.end;

    return [
      this!.substring(0, matchStart),
      this!.substring(matchStart, matchEnd),
      this!.substring(matchEnd),
    ];
  }
}

/// Case and style normalization helpers for nullable strings.
extension MyStringCase on String? {
  /// Lower-cases this value when non-blank.
  String? get lowercase => isNotBlank ? this!.toLowerCase() : this;

  /// Upper-cases this value when non-blank.
  String? get uppercase => isNotBlank ? this!.toUpperCase() : this;

  /// This value with its first character in uppercase. The rest is left as
  /// it is.
  ///
  /// ```dart
  /// 'hello World'.capitalize; // Hello World
  /// 'iPhone'.capitalize; // IPhone
  /// ```
  String? get capitalize =>
      isNotBlank ? '${this![0].toUpperCase()}${this!.substring(1)}' : this;

  /// Converts this value to `camelCase`.
  String? get camelCase => isNotBlank ? _ReCase(this!).camelCase : this;

  /// Converts this value to `CONSTANT_CASE`.
  String? get constantCase => isNotBlank ? _ReCase(this!).constantCase : this;

  /// Converts this value to sentence case.
  String? get sentenceCase => isNotBlank ? _ReCase(this!).sentenceCase : this;

  /// Converts this value to `snake_case`.
  String? get snakeCase => isNotBlank ? _ReCase(this!).snakeCase : this;

  /// Converts this value to `dot.case`.
  String? get dotCase => isNotBlank ? _ReCase(this!).dotCase : this;

  /// Converts this value to `param-case`.
  String? get paramCase => isNotBlank ? _ReCase(this!).paramCase : this;

  /// Converts this value to `path/case`.
  String? get pathCase => isNotBlank ? _ReCase(this!).pathCase : this;

  /// Converts this value to `PascalCase`.
  String? get pascalCase => isNotBlank ? _ReCase(this!).pascalCase : this;

  /// Converts this value to `Header-Case`.
  String? get headerCase => isNotBlank ? _ReCase(this!).headerCase : this;

  /// Converts this value to `Title Case`.
  String? get titleCase => isNotBlank ? _ReCase(this!).titleCase : this;

  /// The uppercase first letters of the first two words, or of the only
  /// word.
  ///
  /// ```dart
  /// 'John Ronald Tolkien'.initials; // JR
  /// 'john'.initials; // J
  /// ```
  String? get initials => isNotBlank ? _ReCase(this!).initials : this;
}

/// Internal helper for converting text into multiple case styles.
class _ReCase {
  _ReCase(String text) {
    _words = _groupIntoWords(text);
  }

  static const symbolSet = {' ', '.', '/', '_', r'\', '-'};

  late final List<String> _words;

  /// camelCase
  String get camelCase => _getCamelCase();

  /// CONSTANT_CASE
  String get constantCase => _getConstantCase();

  /// Sentence case
  String get sentenceCase => _getSentenceCase();

  /// snake_case
  String get snakeCase => _getSnakeCase();

  /// dot.case
  String get dotCase => _getSnakeCase(separator: '.');

  /// param-case
  String get paramCase => _getSnakeCase(separator: '-');

  /// path/case
  String get pathCase => _getSnakeCase(separator: '/');

  /// PascalCase
  String get pascalCase => _getPascalCase();

  /// Header-Case
  String get headerCase => _getPascalCase(separator: '-');

  /// Title Case
  String get titleCase => _getPascalCase(separator: ' ');

  /// Returns initials from grouped words.
  String get initials =>
      _words.take(2).map((word) => word[0].toUpperCase()).join();

  String _getCamelCase({String separator = ''}) {
    final words = _words.map(_upperCaseFirstLetter).toList();

    if (_words.isNotEmpty) words[0] = words[0].lowercase!;

    return words.join(separator);
  }

  String _getConstantCase({String separator = '_'}) {
    final words = _words.map((word) => word.uppercase).toList();

    return words.join(separator);
  }

  String _getPascalCase({String separator = ''}) {
    final words = _words.map(_upperCaseFirstLetter).toList();

    return words.join(separator);
  }

  String _getSentenceCase({String separator = ' '}) {
    final words = _words.map((word) => word.lowercase!).toList();

    if (_words.isNotEmpty) words[0] = _upperCaseFirstLetter(words[0]);

    return words.join(separator);
  }

  String _getSnakeCase({String separator = '_'}) {
    final words = _words.map((word) => word.lowercase).toList();

    return words.join(separator);
  }

  String _upperCaseFirstLetter(String word) {
    return '${word.substring(0, 1).uppercase}${word.substring(1).lowercase}';
  }

  /// Splits [text] into words at symbols, at a lowercase or digit followed
  /// by an uppercase letter, and before the last capital of an acronym
  /// followed by lowercase (`HTTPServer` → `HTTP`, `Server`).
  List<String> _groupIntoWords(String text) {
    final words = <String>[];
    final sb = StringBuffer();
    bool isUpper(String c) => c != c.toLowerCase() && c == c.toUpperCase();
    bool isLower(String c) => c != c.toUpperCase() && c == c.toLowerCase();
    bool isDigit(String c) => '0123456789'.contains(c);

    void flush() {
      if (sb.isNotEmpty) words.add(sb.toString());
      sb.clear();
    }

    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      if (symbolSet.contains(char)) {
        flush();
        continue;
      }
      if (sb.isNotEmpty && isUpper(char)) {
        final prev = text[i - 1];
        final next = i + 1 < text.length ? text[i + 1] : null;
        final startsWord =
            isLower(prev) ||
            isDigit(prev) ||
            (isUpper(prev) && next != null && isLower(next));
        if (startsWord) flush();
      }
      sb.write(char);
    }
    flush();
    return words;
  }
}

const _romanValues = <String, int>{
  'I': 1,
  'V': 5,
  'X': 10,
  'L': 50,
  'C': 100,
  'D': 500,
  'M': 1000,
};

final _canonicalRoman = RegExp(
  r'^M{0,3}(CM|CD|D?C{0,3})(XC|XL|L?X{0,3})(IX|IV|V?I{0,3})$',
);

/// Parses a canonical Roman numeral (`I` to `MMMCMXCIX`), ignoring case and
/// surrounding spaces. Throws an [ArgumentError] for anything else.
int _parseRomanNumeral(String numeral) {
  final input = numeral.trim().toUpperCase();
  if (input.isEmpty || !_canonicalRoman.hasMatch(input)) {
    throw ArgumentError.value(
      numeral,
      'numeral',
      'is not a valid Roman numeral (I to MMMCMXCIX)',
    );
  }
  var result = 0;
  var previous = 0;
  for (var i = input.length - 1; i >= 0; i--) {
    final current = _romanValues[input[i]]!;
    if (current < previous) {
      result -= current;
    } else {
      result += current;
      previous = current;
    }
  }
  return result;
}
