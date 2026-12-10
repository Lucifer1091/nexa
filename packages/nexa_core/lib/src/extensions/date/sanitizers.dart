import 'operators.dart';

/// Read-only derived values for [DateTime], such as period boundaries
/// and next/previous units.
///
/// Day, week, month and year steps use calendar fields, so they keep the time
/// of day across daylight saving changes.
extension DateTimeGetters on DateTime {
  /// Returns the starting [DateTime] of the current year.
  ///
  /// Returns a new [DateTime] instance set to the start of the year (January 1st, 00:00:00).
  DateTime get startOfYear => (isUtc ? DateTime.utc : DateTime.new)(year);

  /// Returns the starting [DateTime] of the current month.
  ///
  /// Returns a new [DateTime] instance set to the start of the month (first day, 00:00:00).
  DateTime get startOfMonth =>
      (isUtc ? DateTime.utc : DateTime.new)(year, month);

  /// Returns the starting [DateTime] of the current week.
  ///
  /// Returns a new [DateTime] instance set to the start of the week (Monday, 00:00:00).
  DateTime get startOfWeek => addDays(1 - weekday).startOfDay;

  /// Returns the starting [DateTime] of the current day.
  ///
  /// Returns a new [DateTime] instance set to the start of the day (00:00:00).
  DateTime get startOfDay =>
      copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);

  /// Returns the starting [DateTime] of the current hour.
  ///
  /// Returns a new [DateTime] instance set to the start of the hour (HH:00:00).
  DateTime get startOfHour =>
      copyWith(minute: 0, second: 0, millisecond: 0, microsecond: 0);

  /// Returns the end of the year for this date (December 31st,
  /// `23:59:59.999999`).
  DateTime get endOfYear =>
      copyWith(month: DateTime.december, day: 31).endOfDay;

  /// Returns the ending [DateTime] of the current month.
  ///
  /// Returns a new [DateTime] instance set to the end of the month.
  DateTime get endOfMonth =>
      (isUtc ? DateTime.utc : DateTime.new)(year, month + 1, 0).endOfDay;

  /// Returns the ending [DateTime] of the current week.
  ///
  /// Returns a new [DateTime] instance set to the end of the week (Sunday,
  /// `23:59:59.999999`).
  DateTime get endOfWeek => addDays(DateTime.daysPerWeek - weekday).endOfDay;

  /// Returns the end of this day (`23:59:59.999999`).
  DateTime get endOfDay => copyWith(
    hour: 23,
    minute: 59,
    second: 59,
    millisecond: 999,
    microsecond: 999,
  );

  /// Returns the end of this hour (`mm:ss.SSSuuu = 59:59.999999`).
  DateTime get endOfHour =>
      copyWith(minute: 59, second: 59, millisecond: 999, microsecond: 999);

  /// One calendar year after this [DateTime], see [DateTimeOperations.addYears].
  DateTime get nextYear => addYears(1);

  /// One calendar year before this [DateTime], see
  /// [DateTimeOperations.addYears].
  DateTime get previousYear => addYears(-1);

  /// One calendar month after this [DateTime], see
  /// [DateTimeOperations.addMonths].
  DateTime get nextMonth => addMonths(1);

  /// One calendar month before this [DateTime], see
  /// [DateTimeOperations.addMonths].
  DateTime get previousMonth => addMonths(-1);

  /// Seven calendar days after this [DateTime].
  DateTime get nextWeek => addDays(7);

  /// Seven calendar days before this [DateTime].
  DateTime get previousWeek => addDays(-7);

  /// The next calendar day preserving local/UTC mode.
  DateTime get nextDay => addDays(1);

  /// The previous calendar day.
  DateTime get previousDay => addDays(-1);
}

/// Helpers that move or round a [DateTime].
extension DateTimeSetters on DateTime {
  /// Returns the next occurrence of [weekday] after this date, keeping the
  /// time of day.
  ///
  /// If this date already falls on [weekday], returns the same weekday in the
  /// next week. [weekday] must be [DateTime.monday]..[DateTime.sunday]
  /// (`1..7`).
  DateTime nextWeekday(int weekday) {
    assert(
      weekday >= DateTime.monday && weekday <= DateTime.sunday,
      'weekday must be between 1 (Monday) and 7 (Sunday), was $weekday',
    );

    final int requiredDelta = (weekday - this.weekday) % 7;

    return addDays(requiredDelta == 0 ? 7 : requiredDelta);
  }

  /// Returns the previous occurrence of [weekday] before this date, keeping
  /// the time of day.
  ///
  /// If this date already falls on [weekday], returns the same weekday in the
  /// previous week. [weekday] must be [DateTime.monday]..[DateTime.sunday]
  /// (`1..7`).
  DateTime lastWeekday(int weekday) {
    assert(
      weekday >= DateTime.monday && weekday <= DateTime.sunday,
      'weekday must be between 1 (Monday) and 7 (Sunday), was $weekday',
    );

    final int requiredDelta = (this.weekday - weekday) % 7;

    return addDays(-(requiredDelta == 0 ? 7 : requiredDelta));
  }

  /// Removes any information that is equal to or smaller than seconds.
  /// Returned instance will have 0 seconds, milliseconds and microseconds.
  DateTime truncateSeconds() =>
      copyWith(second: 0, millisecond: 0, microsecond: 0);

  /// Rounds the time of day to the nearest multiple of [step] minutes, and
  /// clears the seconds and smaller fields.
  ///
  /// Built from calendar fields, so a daylight saving change on the same day
  /// does not shift the result by an hour. [step] must be positive.
  ///
  /// Example:
  /// ```dart
  /// final dateTime = DateTime(2024, 6, 23, 14, 38);
  /// print(dateTime.roundToMinutes(15)); // 2024-06-23 14:45:00.000
  /// print(dateTime.roundToMinutes(30)); // 2024-06-23 14:30:00.000
  /// ```
  DateTime roundToMinutes(int step) {
    assert(step > 0, 'step must be positive, got $step.');
    final int totalMinutes = hour * 60 + minute;
    final int rounded = (totalMinutes / step).round() * step;
    return copyWith(
      hour: 0,
      minute: rounded,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
  }
}
