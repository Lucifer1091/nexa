import './string_similarity.dart';
import './validators.dart';

/// Operator-style transformations and slicing helpers for nullable strings.
extension MyStringOperators on String? {
  /// Removes all occurrences of [s] from this string using the `-` operator.
  ///
  /// Example:
  /// ```dart
  /// final result = 'Hello, world!' - 'world'; // Hello, !
  /// ```
  String operator -(String? s) {
    if (isBlank) return '';

    if (s.isBlank) return this!;

    return this!.replaceAll(s!, '');
  }

  /// Returns the first [n] characters.
  ///
  /// Returns this value unchanged when blank, when [n] is negative,
  /// or when [n] exceeds the string length.
  ///
  /// Example:
  /// ```dart
  /// 'hello'.first(); // h
  /// 'hello'.first(n: 3); // hel
  /// ```
  String? first({int n = 1}) {
    if (isBlank || this!.length < n || n < 0) return this;

    return this!.substring(0, n);
  }

  /// Returns the last [n] characters.
  ///
  /// Returns this value unchanged when blank, when [n] is negative,
  /// or when [n] exceeds the string length.
  ///
  /// Example:
  /// ```dart
  /// 'hello'.last(); // o
  /// 'hello'.last(n: 3); // llo
  /// ```
  String? last({int n = 1}) {
    if (isBlank || this!.length < n || n < 0) return this;

    return this!.substring(this!.length - n, this!.length);
  }

  /// Inserts [value] at [index].
  ///
  /// Returns this value when `null`.
  /// Throws [RangeError] when [index] is outside `0..length`.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String text = 'hello world';
  /// String newText = text.insertAt(5, '!');
  /// print(newText); // prints 'hello! world'
  /// ```
  String? insertAt(int index, String value) {
    if (isNull) return this;

    if (index < 0 || index > this!.length) {
      throw RangeError('Index out of range');
    }

    return (StringBuffer()
          ..write(this!.substring(0, index))
          ..write(value)
          ..write(this!.substring(index)))
        .toString();
  }

  /// Replaces the last occurrence of [pattern] with [replacement].
  ///
  /// Returns this value when `null` or when [pattern] is not found.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String s = "esentis".replaceLast("s", "S"); // returns "esentiS";
  /// ```
  String? replaceLast(String pattern, String replacement) {
    if (isNull) return this;

    final int index = this!.lastIndexOf(pattern);

    if (index == -1) return this!;

    return this!.replaceRange(index, index + pattern.length, replacement);
  }

  /// Replaces the character at [index] with [replacement].
  ///
  /// ### Example
  /// ```dart
  /// String foo = 'hello';
  /// String replaced = foo.replaceAtIndex(index:2,replacement:''); // returns 'helo';
  /// ```
  String? replaceAt({required int index, required String replacement}) {
    if (isBlank) return this;

    if (index < 0 || index >= this!.length) return this;

    return '${this!.substring(0, index)}$replacement${this!.substring(index + 1, this!.length)}';
  }

  /// Replaces content after the first [delimiter] with [replacement].
  ///
  /// If [delimiter] is missing, returns [defaultValue] when provided,
  /// otherwise the original string.
  String? replaceAfter(
    String delimiter,
    String replacement, [
    String? defaultValue,
  ]) {
    if (isBlank) return this;

    final index = this!.indexOf(delimiter);

    return (index == -1)
        ? (defaultValue ?? this)
        : this!.replaceRange(
            index + delimiter.length,
            this!.length,
            replacement,
          );
  }

  /// Replaces content before the first [delimiter] with [replacement].
  ///
  /// If [delimiter] is missing, returns [defaultValue] when provided,
  /// otherwise the original string.
  String? replaceBefore(
    String delimiter,
    String replacement, [
    String? defaultValue,
  ]) {
    if (isBlank) return this;

    final index = this!.indexOf(delimiter);

    return (index == -1)
        ? (defaultValue ?? this)
        : this!.replaceRange(0, index, replacement);
  }

  /// Returns start indexes for all occurrences of [pattern].
  ///
  /// ### Example
  /// ```dart
  /// String foo = 'abracadabra';
  /// String result = foo.findPatterns(pattern:'abr'); // returns '[0, 7]'
  /// ```
  List<int> findPattern({required String pattern}) {
    if (isBlank || pattern.isEmpty) return [];

    final List<int> occurrences = [];

    for (var i = 0; i + pattern.length <= this!.length; i++) {
      if (this!.startsWith(pattern, i)) occurrences.add(i);
    }

    return occurrences;
  }

  /// Squeezes duplicate runs of [char] down to a single [char].
  ///
  /// ### Example
  /// ```dart
  /// String foo = 'foofoofoofoofoo';
  /// String fooSqueezed = foo.squeeze('o'); // 'fofofofofo';
  /// ```
  String? squeeze(String char) {
    if (isBlank) return this;

    var sb = '';
    for (var i = 0; i < this!.length; i++) {
      if (i == 0 ||
          this![i - 1] != this![i] ||
          (this![i - 1] == this![i] && this![i] != char)) {
        sb += this![i];
      }
    }
    return sb;
  }

  /// The character at [index], or `null` when this value is `null` or
  /// [index] is out of range.
  ///
  /// ```dart
  /// 'abc'.charAt(1); // b
  /// 'abc'.charAt(5); // null
  /// ```
  String? charAt(int index) {
    if (this == null || index < 0 || index >= this!.length) return null;
    return this![index];
  }

  /// Returns substring to the left of the first [pattern].
  ///
  /// If [pattern] doesn't exist, `null` is returned.
  /// ### Example
  ///
  /// ```dart
  ///  String test = 'hello brother what a day today';
  ///  String result = test.leftOf('brother'); // returns 'hello ';
  /// ```
  String? leftOf(String pattern) {
    if (isBlank) return this;

    final int index = this!.indexOf(pattern);

    if (index == -1) return null;

    return this!.substring(0, index);
  }

  /// Returns substring to the right of the first [pattern].
  ///
  /// If [pattern] doesn't exist, `null` is returned.
  ///
  /// ### Example
  ///
  /// ```dart
  ///  String test = 'hello brother what a day today';
  ///  String result = test.rightOf('brother'); // returns ' what a day today';
  /// ```
  String? rightOf(String pattern) {
    if (isBlank) return this;

    final int index = this!.indexOf(pattern);

    if (index == -1) return null;

    return this!.substring(index + pattern.length, this!.length);
  }

  /// Inserts [addition] immediately after first [pattern] match.
  ///
  /// If there is no match, the `String` is returned unchanged.
  ///
  /// ### Example
  ///
  /// ```dart
  /// String test = 'hello brother what a day today';
  /// String afterString = test.addAfter('brother', ' sam '); // returns 'hello brother sam what a day today ';
  /// ```
  String? addAfter(String pattern, String addition) {
    if (isBlank || pattern.isEmpty) return this;

    final index = this!.indexOf(pattern);
    if (index == -1) return this;

    final insertAt = index + pattern.length;
    return this!.substring(0, insertAt) +
        addition +
        this!.substring(insertAt, this!.length);
  }

  /// Inserts [addition] immediately before first [pattern] match.
  ///
  /// If there is no match, the `String` is returned unchanged.
  ///
  /// ### Example
  /// ```dart
  /// String test = 'hello brother what a day today';
  /// String afterString = test.addBefore('brother', 'big '); // returns 'hello big brother what a day today';
  /// ```
  String? addBefore(String pattern, String addition) {
    if (isBlank || pattern.isEmpty) return this;

    final int indexOfFirstPatternWord = this!.indexOf(pattern);
    if (indexOfFirstPatternWord == -1) return this;

    return this!.substring(0, indexOfFirstPatternWord) +
        addition +
        this!.substring(indexOfFirstPatternWord, this!.length);
  }

  /// Wraps this value with [char] on both sides.
  String? wrap(String char) {
    if (isBlank) return this;

    return '$char$this$char';
  }

  /// Returns a new string with the current string centered in a string of length [width].
  ///
  /// If the current string is already longer than [width], the original string is returned.
  ///
  /// The optional [char] parameter specifies the character to use for padding.
  /// Defaults to a space character.
  ///
  /// Example:
  /// ```dart
  /// print('hello'.center(11)); // Output: '   hello   '
  /// print('hello'.center(11, '-')); // Output: '---hello---'
  /// ```
  String? center(int width, [String char = ' ']) {
    if (isBlank) return this;

    if (width <= this!.length) return this;

    final int totalPadding = width - this!.length;
    final int leftPadding = totalPadding ~/ 2;
    final int rightPadding = totalPadding - leftPadding;

    return char * leftPadding + this! + char * rightPadding;
  }

  /// Measures similarity to [other] using the selected [algorithm].
  ///
  /// Delegates to [StringSimilarity.compare].
  double compareWith(
    String other,
    SimilarityAlgorithm algorithm, {
    StringSimilarityConfig config = const StringSimilarityConfig(),
  }) => isBlank
      ? 0.0
      : StringSimilarity.compare(this!, other, algorithm, config: config);
}
