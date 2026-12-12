import './validators.dart';

final _whitespace = RegExp(r'\s+');
final _letter = RegExp(r'\p{L}', unicode: true);

/// Counting and character-analysis helpers for nullable strings.
extension MyStringMisc on String? {
  /// The estimated reading time in seconds, at [wordsPerMinute].
  ///
  /// Throws an [ArgumentError] when [wordsPerMinute] is not positive.
  ///
  /// ```dart
  /// 'Hello dear friend how you doing ?'.readTime(); // 3
  /// ```
  int readTime({int wordsPerMinute = 200}) {
    if (wordsPerMinute <= 0) {
      throw ArgumentError.value(
        wordsPerMinute,
        'wordsPerMinute',
        'must be greater than zero',
      );
    }
    if (isBlank) return 0;
    final words = this!.trim().split(_whitespace).length;
    return (words / wordsPerMinute * 60).ceil();
  }

  /// The number of words, counting whitespace-separated pieces that contain
  /// at least one letter in any alphabet. Numbers and symbols alone do not
  /// count.
  ///
  /// ```dart
  /// 'Hello world 42 !'.wordCount; // 2
  /// 'مرحبا بالعالم'.wordCount; // 2
  /// ```
  int get wordCount => isBlank
      ? 0
      : this!.trim().split(_whitespace).where(_letter.hasMatch).length;

  /// The number of digits `0`–`9`.
  int get digitCount => isBlank ? 0 : RegExp(r'\d').allMatches(this!).length;

  /// The number of lines, splitting on `\n` or `\r\n`.
  int get linesCount => isBlank ? 0 : this!.split(RegExp(r'\r?\n')).length;

  /// How many times the single character [char] appears.
  int charCount(String char) =>
      isBlank ? 0 : this!.split('').where((c) => c == char).length;

  /// How many times [word] appears as a whole word, ignoring case.
  ///
  /// ```dart
  /// 'The cat and the hat'.countWords('the'); // 2
  /// ```
  int countWords(String word) {
    if (isBlank || word.isEmpty) return 0;
    final pattern = RegExp(
      r'\b' + RegExp.escape(word) + r'\b',
      caseSensitive: false,
    );
    return pattern.allMatches(this!).length;
  }

  /// How often each character appears, with the characters in sorted order.
  ///
  /// ```dart
  /// 'hello'.charOccurrences; // {e: 1, h: 1, l: 2, o: 1}
  /// ```
  Map<String, int> get charOccurrences {
    if (isBlank) return {};
    final counts = <String, int>{};
    for (final char in this!.split('')..sort()) {
      counts[char] = (counts[char] ?? 0) + 1;
    }
    return counts;
  }

  /// The character that appears most often. On a tie, the one that sorts
  /// first wins. Spaces are skipped when [ignoreSpaces] is `true`.
  ///
  /// ```dart
  /// 'hello'.mostFrequent(); // l
  /// ```
  String? mostFrequent({bool ignoreSpaces = false}) {
    if (isBlank) return this;
    final source = ignoreSpaces ? this!.replaceAll(' ', '') : this!;
    String? best;
    var bestCount = 0;
    source.charOccurrences.forEach((char, count) {
      if (count > bestCount) (best, bestCount) = (char, count);
    });
    return best ?? '';
  }

  /// The characters that appear in both this value and [otherString].
  ///
  /// With [sort] `true`, the result is in sorted order.
  Set<String> commonCharacters(
    String otherString, {
    bool caseSensitive = true,
    bool sort = true,
    bool includeSpaces = false,
  }) {
    if (isBlank) return {};
    final common = _charSet(
      this!,
      caseSensitive,
      includeSpaces,
    ).intersection(_charSet(otherString, caseSensitive, includeSpaces));
    return sort ? (common.toList()..sort()).toSet() : common;
  }

  /// The characters that appear in exactly one of this value and
  /// [otherString].
  Set<String> uncommonCharacters(
    String otherString, {
    bool caseSensitive = true,
    bool includeSpaces = false,
  }) {
    if (isBlank) return {};
    final mine = _charSet(this!, caseSensitive, includeSpaces);
    final theirs = _charSet(otherString, caseSensitive, includeSpaces);
    return mine.union(theirs).difference(mine.intersection(theirs));
  }

  static Set<String> _charSet(
    String input,
    bool caseSensitive,
    bool includeSpaces,
  ) => (caseSensitive ? input : input.toLowerCase())
      .split('')
      .where((char) => includeSpaces || char != ' ')
      .toSet();
}
