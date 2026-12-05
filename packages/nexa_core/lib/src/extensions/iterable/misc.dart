import '../../constants/types.dart';

/// String-building helpers for iterables.
///
/// Provides a configurable alternative to [Iterable.join] with support for
/// element transforms, limits, and truncation markers.
extension IterableJoinToString<T> on Iterable<T> {
  /// Creates a string from all the elements separated using [separator] and
  /// using the given [prefix] and [postfix] if supplied.
  ///
  /// If the collection could be huge, you can specify a non-negative value of
  /// [limit], in which case only the first [limit] elements will be appended,
  /// followed by the [truncated] string (which defaults to `'...'`).
  String joinToString({
    String separator = ', ',
    Transformer<T, String>? transform,
    String prefix = '',
    String postfix = '',
    int? limit,
    String truncated = '...',
  }) {
    final buffer = StringBuffer(prefix);
    var count = 0;

    for (final element in this) {
      if (count > 0) buffer.write(separator);

      if (limit != null && count >= limit) {
        buffer.write(truncated);
        break;
      }

      buffer.write(transform != null ? transform(element) : element.toString());
      count++;
    }

    buffer.write(postfix);
    return buffer.toString();
  }
}
