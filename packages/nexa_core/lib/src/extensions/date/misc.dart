import 'operators.dart';
import 'sanitizers.dart';

/// Range and nearest-date helpers for [DateTime].
extension MyDateRanges on DateTime {
  /// Returns the dates from this one to [end], one [by] step apart.
  ///
  /// When [inclusive] is `true` (the default), the sequence starts with this
  /// date and includes [end] if a step lands exactly on it. When [inclusive] is
  /// `false`, both ends are left out: the sequence starts one step after this
  /// date and stops before [end].
  ///
  /// If [forceIncludeLast] is `true` and the last step overshoots [end], [end]
  /// is added as the final value, also when [inclusive] is `false`.
  ///
  /// When this date is after [end], the dates count down. A whole-day step
  /// (the default is one day) moves by calendar days, so local dates keep their
  /// time of day across daylight saving changes; any other step adds an exact
  /// duration.
  ///
  /// Throws an [ArgumentError] if [by] is not positive.
  ///
  /// The sequence is lazy, so it is only computed as you iterate it.
  ///
  /// Example:
  /// ```dart
  /// final start = DateTime(2024, 6, 1);
  /// start.to(DateTime(2024, 6, 4)); // Jun 1, 2, 3, 4
  /// start.to(DateTime(2024, 6, 4), inclusive: false); // Jun 2, 3
  /// start.to(
  ///   DateTime(2024, 6, 10),
  ///   by: const Duration(days: 4),
  ///   forceIncludeLast: true,
  /// ); // Jun 1, 5, 9, 10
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

  /// Returns this date limited to the range from [min] to [max].
  ///
  /// Returns [min] when this date is before it, [max] when this date is after
  /// it, and this date otherwise. Either bound can be left out. Dates are
  /// compared as moments, and [min] must not be after [max] (checked by an
  /// assert).
  ///
  /// Example:
  /// ```dart
  /// final min = DateTime(2022, 9, 1);
  /// final max = DateTime(2022, 9, 30);
  /// DateTime(2022, 10, 15).clamp(min: min, max: max); // 2022-09-30
  /// DateTime(2022, 8, 21).clamp(min: min, max: max); // 2022-09-01
  /// DateTime(2022, 9, 10).clamp(min: min, max: max); // 2022-09-10
  /// DateTime(2022, 8, 21).clamp(max: max); // 2022-08-21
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

  /// Returns the date in [dates] nearest to this one, or `null` if [dates]
  /// is empty. When two dates are equally close, the first one wins.
  ///
  /// Example:
  /// ```dart
  /// final dates = [DateTime(2024, 1, 1), DateTime(2024, 6, 15)];
  /// DateTime(2024, 5, 1).closestTo(dates); // 2024-06-15
  /// ```
  DateTime? closestTo(Iterable<DateTime> dates) {
    DateTime? closest;
    Duration? best;
    for (final DateTime date in dates) {
      final Duration gap = date.difference(this).abs();
      if (best == null || gap < best) (closest, best) = (date, gap);
    }
    return closest;
  }
}

/// Static helpers for common [DateTime] values, called on the extension name,
/// such as `MyDate.tomorrow()`.
extension MyDate on DateTime {
  /// The current date and time. Same as [DateTime.now].
  static DateTime now() => DateTime.now();

  /// Tomorrow at the current time of day, one calendar day after
  /// [DateTime.now].
  static DateTime tomorrow() => DateTime.now().nextDay;

  /// Yesterday at the current time of day, one calendar day before
  /// [DateTime.now].
  static DateTime yesterday() => DateTime.now().previousDay;

  /// Returns the earlier of [left] and [right], or [left] when they are the
  /// same moment.
  static DateTime min(DateTime left, DateTime right) =>
      left.isAfter(right) ? right : left;

  /// Returns the later of [left] and [right], or [left] when they are the
  /// same moment.
  static DateTime max(DateTime left, DateTime right) =>
      left.isBefore(right) ? right : left;
}
