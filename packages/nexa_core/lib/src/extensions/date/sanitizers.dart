import 'operators.dart';

/// Period boundaries and next/previous values for [DateTime].
///
/// Every result keeps this value's UTC or local mode. Day, week, month and
/// year steps use calendar fields, so they keep the time of day across
/// daylight saving changes. Weeks run Monday to Sunday (ISO 8601), whatever
/// the locale.
extension MyDatePeriods on DateTime {
  /// January 1st of this date's year, at midnight.
  DateTime get startOfYear => (isUtc ? DateTime.utc : DateTime.new)(year);

  /// The first day of this date's month, at midnight.
  DateTime get startOfMonth =>
      (isUtc ? DateTime.utc : DateTime.new)(year, month);

  /// The Monday of this date's week, at midnight.
  DateTime get startOfWeek => addDays(1 - weekday).startOfDay;

  /// This date at midnight (`00:00:00.000000`).
  DateTime get startOfDay =>
      copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);

  /// This date with the minutes and smaller fields set to zero.
  DateTime get startOfHour =>
      copyWith(minute: 0, second: 0, millisecond: 0, microsecond: 0);

  /// December 31st of this date's year, at `23:59:59.999999`.
  DateTime get endOfYear =>
      copyWith(month: DateTime.december, day: 31).endOfDay;

  /// The last day of this date's month, at `23:59:59.999999`.
  DateTime get endOfMonth =>
      (isUtc ? DateTime.utc : DateTime.new)(year, month + 1, 0).endOfDay;

  /// The Sunday of this date's week, at `23:59:59.999999`.
  DateTime get endOfWeek => addDays(DateTime.daysPerWeek - weekday).endOfDay;

  /// This date at `23:59:59.999999`.
  DateTime get endOfDay => copyWith(
    hour: 23,
    minute: 59,
    second: 59,
    millisecond: 999,
    microsecond: 999,
  );

  /// This date at the last microsecond of its hour (`HH:59:59.999999`).
  DateTime get endOfHour =>
      copyWith(minute: 59, second: 59, millisecond: 999, microsecond: 999);

  /// This date one calendar year later, see [MyDateArithmetic.addYears].
  DateTime get nextYear => addYears(1);

  /// This date one calendar year earlier, see
  /// [MyDateArithmetic.addYears].
  DateTime get previousYear => addYears(-1);

  /// This date one calendar month later, see
  /// [MyDateArithmetic.addMonths].
  DateTime get nextMonth => addMonths(1);

  /// This date one calendar month earlier, see
  /// [MyDateArithmetic.addMonths].
  DateTime get previousMonth => addMonths(-1);

  /// This date seven calendar days later. For the start of next week, use
  /// `nextWeek.startOfWeek`.
  DateTime get nextWeek => addDays(7);

  /// This date seven calendar days earlier. For the start of last week, use
  /// `previousWeek.startOfWeek`.
  DateTime get previousWeek => addDays(-7);

  /// This date one calendar day later, keeping the time of day.
  DateTime get nextDay => addDays(1);

  /// This date one calendar day earlier, keeping the time of day.
  DateTime get previousDay => addDays(-1);
}

/// Helpers that move a [DateTime] to a weekday or round its time.
extension MyDateAdjusters on DateTime {
  /// Returns the next [weekday] after this date, keeping the time of day.
  ///
  /// If this date is already that weekday, returns the same weekday a week
  /// later. [weekday] must be [DateTime.monday] to [DateTime.sunday] (`1..7`).
  ///
  /// Example:
  /// ```dart
  /// final wednesday = DateTime(2024, 5, 1);
  /// wednesday.nextWeekday(DateTime.friday); // 2024-05-03
  /// wednesday.nextWeekday(DateTime.wednesday); // 2024-05-08
  /// ```
  DateTime nextWeekday(int weekday) {
    assert(
      weekday >= DateTime.monday && weekday <= DateTime.sunday,
      'weekday must be between 1 (Monday) and 7 (Sunday), was $weekday',
    );

    final int requiredDelta = (weekday - this.weekday) % 7;

    return addDays(requiredDelta == 0 ? 7 : requiredDelta);
  }

  /// Returns the last [weekday] before this date, keeping the time of day.
  ///
  /// If this date is already that weekday, returns the same weekday a week
  /// earlier. [weekday] must be [DateTime.monday] to [DateTime.sunday] (`1..7`).
  ///
  /// Example:
  /// ```dart
  /// final wednesday = DateTime(2024, 5, 1);
  /// wednesday.lastWeekday(DateTime.monday); // 2024-04-29
  /// wednesday.lastWeekday(DateTime.wednesday); // 2024-04-24
  /// ```
  DateTime lastWeekday(int weekday) {
    assert(
      weekday >= DateTime.monday && weekday <= DateTime.sunday,
      'weekday must be between 1 (Monday) and 7 (Sunday), was $weekday',
    );

    final int requiredDelta = (this.weekday - weekday) % 7;

    return addDays(-(requiredDelta == 0 ? 7 : requiredDelta));
  }

  /// This date with the seconds, milliseconds and microseconds set to zero.
  DateTime truncateSeconds() =>
      copyWith(second: 0, millisecond: 0, microsecond: 0);

  /// Rounds the time of day to the nearest multiple of [step] minutes, and
  /// sets the seconds and smaller fields to zero.
  ///
  /// Only the hour and minute are rounded, so 14:37:59 rounds like 14:37. A
  /// time near midnight can round up to 00:00 the next day. Built from calendar
  /// fields, so a daylight saving change on the same day doesn't shift the
  /// result by an hour. [step] must be positive.
  ///
  /// Example:
  /// ```dart
  /// final dateTime = DateTime(2024, 6, 23, 14, 38);
  /// dateTime.roundToMinutes(15); // 2024-06-23 14:45
  /// dateTime.roundToMinutes(30); // 2024-06-23 14:30
  /// DateTime(2024, 6, 23, 23, 50).roundToMinutes(30); // 2024-06-24 00:00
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
