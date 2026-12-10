/// Aggregate and utility helpers for [Iterable<DateTime>].
extension IterableDateTimeHelper on Iterable<DateTime> {
  /// Get the maximum date in the iterable.
  ///
  /// Throws [StateError] if the iterable is empty.
  DateTime max() => reduce((a, b) => a.isAfter(b) ? a : b);

  /// Get the minimum date in the iterable.
  ///
  /// Throws [StateError] if the iterable is empty.
  DateTime min() => reduce((a, b) => a.isBefore(b) ? a : b);

  /// Get the span between the earliest and latest dates.
  ///
  /// Throws [StateError] if the iterable is empty.
  ///
  /// Example:
  /// ```dart
  /// final dates = [
  ///   DateTime(2023, 1, 1),
  ///   DateTime(2023, 1, 10),
  ///   DateTime(2023, 1, 5),
  /// ];
  /// print(dates.span); // Duration(days: 9)
  /// ```
  Duration get span => max().difference(min());
}
