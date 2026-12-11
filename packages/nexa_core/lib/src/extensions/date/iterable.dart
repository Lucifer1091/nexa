/// Aggregate helpers for a collection of [DateTime]s.
///
/// Dates are compared as moments, so UTC and local values can be mixed.
extension MyDateIterable on Iterable<DateTime> {
  /// Returns the latest date.
  ///
  /// Throws a [StateError] if the iterable is empty.
  ///
  /// Example:
  /// ```dart
  /// [DateTime(2024, 1, 5), DateTime(2024, 3, 1)].max(); // 2024-03-01
  /// ```
  DateTime max() => reduce((a, b) => a.isAfter(b) ? a : b);

  /// Returns the earliest date.
  ///
  /// Throws a [StateError] if the iterable is empty.
  ///
  /// Example:
  /// ```dart
  /// [DateTime(2024, 1, 5), DateTime(2024, 3, 1)].min(); // 2024-01-05
  /// ```
  DateTime min() => reduce((a, b) => a.isBefore(b) ? a : b);

  /// Returns the time between the earliest and the latest date.
  ///
  /// Throws a [StateError] if the iterable is empty.
  ///
  /// Example:
  /// ```dart
  /// final dates = [
  ///   DateTime(2023, 1, 1),
  ///   DateTime(2023, 1, 10),
  ///   DateTime(2023, 1, 5),
  /// ];
  /// print(dates.span.inDays); // 9
  /// ```
  Duration get span => max().difference(min());
}
