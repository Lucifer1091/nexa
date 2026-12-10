import 'operators.dart';
import 'sanitizers.dart';

/// Sequence and comparison helpers for [DateTime].
extension DateTimeIterables on DateTime {
  /// Generates the dates from `this` towards [end], stepping by [by].
  ///
  /// When [inclusive] is `true` (the default) both `this` and [end] (if a
  /// step lands on it) are yielded. When [inclusive] is `false` both
  /// boundaries are excluded: the sequence starts one step after `this` and
  /// stops before [end].
  ///
  /// If [forceIncludeLast] is `true` and the last step overshoots [end],
  /// [end] is yielded as the final value (also when [inclusive] is `false`).
  ///
  /// When `this` is after [end] the dates are yielded in descending order.
  /// A step of whole days (the default) moves by calendar days, so local dates
  /// keep their time of day across daylight saving changes. Any other step is
  /// an exact duration ([DateTime.add]).
  ///
  /// Throws an [ArgumentError] if [by] is not positive.
  ///
  /// Example:
  /// ```dart
  /// final startDate = DateTime(2024, 6, 1);
  /// final endDate = startDate.endOfMonth;
  ///
  /// final dates = startDate.to(
  ///   endDate,
  ///   inclusive: false,
  ///   by: const Duration(days: 5),
  /// );
  ///
  /// for (final date in dates) {
  ///   print(date.toIso8601String());
  /// }
  /// ```
  Iterable<DateTime> to(
    DateTime end, {
    Duration by = const Duration(days: 1),
    bool inclusive = true,
    bool forceIncludeLast = false,
  }) sync* {
    if (by <= Duration.zero) {
      throw ArgumentError.value(by, 'by', 'Step duration must be positive');
    }

    // Whole-day steps use calendar days so daylight saving changes do not
    // shift the time of day.
    final int? days = by.inMicroseconds % Duration.microsecondsPerDay == 0
        ? by.inDays
        : null;
    DateTime forward(DateTime d) => days != null ? d.addDays(days) : d.add(by);
    DateTime backward(DateTime d) =>
        days != null ? d.addDays(-days) : d.subtract(by);

    DateTime current = this;
    DateTime? last;

    if (current.isAtSameMomentAs(end) && !inclusive) return;
    final bool ascending =
        current.isBefore(end) || current.isAtSameMomentAs(end);

    if (!inclusive) {
      // Exclusive ranges skip the start as well as the end.
      current = ascending ? forward(current) : backward(current);
    }

    if (ascending) {
      while (current.isBefore(end) ||
          (inclusive && current.isAtSameMomentAs(end))) {
        yield last = current;
        current = forward(current);
      }
    } else {
      while (current.isAfter(end) ||
          (inclusive && current.isAtSameMomentAs(end))) {
        yield last = current;
        current = backward(current);
      }
    }

    final bool overshot = ascending
        ? current.isAfter(end)
        : current.isBefore(end);

    // Only add [end] when it was not yielded already (a step that lands
    // exactly on [end] would otherwise produce it twice).
    if (forceIncludeLast &&
        overshot &&
        (last == null || !last.isAtSameMomentAs(end))) {
      yield end;
    }
  }

  /// Returns this [DateTime] clamped to be in the range [min]-[max].
  ///
  /// The comparison is done using [compareTo].
  ///
  /// The arguments [min] and [max] must form a valid range where
  /// `min.compareTo(max) <= 0`.
  ///
  /// Example:
  /// ```dart
  /// var result = DateTime(2022, DateTime.october, 15).clamp(
  ///   min: DateTime(2022, DateTime.september, 1),
  ///   max: DateTime(2022, DateTime.september, 30),
  /// ); // DateTime(2022, DateTime.september, 30);
  /// result = DateTime(2022, DateTime.august, 21).clamp(
  ///   min: DateTime(2022, DateTime.september, 15),
  ///   max: DateTime(2022, DateTime.september, 30),
  /// ); // DateTime(2022, DateTime.september, 15);
  /// result = DateTime(2022, DateTime.september, 1).clamp(
  ///   min: DateTime(2022, DateTime.august, 1),
  ///   max: DateTime(2022, DateTime.september, 30),
  /// ); // DateTime(2022, DateTime.september, 1);
  /// ```
  DateTime clamp({DateTime? min, DateTime? max}) {
    assert(
      min == null ||
          max == null ||
          min.isBefore(max) ||
          min.isAtSameMomentAs(max),
      'DateTime min has to be before or equal to max\n(min: $min - max: $max)',
    );
    if ((min != null) && isBefore(min)) {
      return min;
    } else if ((max != null) && isAfter(max)) {
      return max;
    }
    return this;
  }

  /// Returns the index of the closest date to the current [DateTime]
  /// from the given [Iterable] of dates. Returns `null` if the iterable is empty.
  ///
  /// Example:
  /// ```dart
  /// final today = DateTime.now();
  /// final dates = [DateTime(2024, 1, 1), DateTime(2024, 6, 15)];
  /// final closestIndex = today.closestIndexTo(dates);
  /// ```
  int? closestIndexTo(Iterable<DateTime> datesArray) {
    if (datesArray.isEmpty) return null;

    int? index;
    Duration? minDifference;
    int i = 0;
    for (final DateTime date in datesArray) {
      final Duration difference = date.difference(this).abs();
      if (minDifference == null || difference < minDifference) {
        minDifference = difference;
        index = i;
      }
      i++;
    }

    return index;
  }

  /// Returns the closest date to the current [DateTime] from the given
  /// [Iterable] of dates. Returns `null` if the iterable is empty.
  ///
  /// Example:
  /// ```dart
  /// final today = DateTime.now();
  /// final dates = [DateTime(2024, 1, 1), DateTime(2024, 6, 15)];
  /// final closestDate = today.closestTo(dates);
  /// ```
  DateTime? closestTo(Iterable<DateTime> datesArray) {
    if (datesArray.isEmpty) return null;

    DateTime? closest;
    Duration? minDifference;
    for (final DateTime date in datesArray) {
      final Duration difference = date.difference(this).abs();
      if (minDifference == null || difference < minDifference) {
        minDifference = difference;
        closest = date;
      }
    }
    return closest;
  }
}

/// Static helpers for common [DateTime] values.
extension MyDate on DateTime {
  /// Current date/time (same as [DateTime.now]).
  static DateTime now() => DateTime.now();

  /// Tomorrow at the same hour/minute/second as now.
  static DateTime tomorrow() => DateTime.now().nextDay;

  /// Yesterday at the same hour/minute/second as now.
  static DateTime yesterday() => DateTime.now().previousDay;

  /// Returns the earlier of [left] and [right].
  static DateTime min(DateTime left, DateTime right) =>
      left.isAfter(right) ? right : left;

  /// Returns the later of [left] and [right].
  static DateTime max(DateTime left, DateTime right) =>
      left.isBefore(right) ? right : left;
}
