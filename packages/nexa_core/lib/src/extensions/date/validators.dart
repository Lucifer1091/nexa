import 'converters.dart';
import 'operators.dart';
import 'sanitizers.dart';

/// Validation and boolean checks for nullable [DateTime] values.
///
/// These helpers are null-safe and return `false` for most checks when the
/// receiver is `null`.
extension DateValidators on DateTime? {
  /// This value in local time, for checks against today's local date. A UTC
  /// value late in the day can already be tomorrow (or still yesterday) in
  /// UTC, so comparing its UTC fields with the local date would be wrong.
  DateTime? get _local => this?.toLocal();

  DateTime? _utcDateOnly(DateTime? value) {
    if (value == null) return null;
    return DateTime.utc(value.year, value.month, value.day);
  }

  /// Whether the time of the date is zero/empty.
  ///
  /// Returns `true` when hour/minute/second/millisecond/microsecond are all `0`.
  bool get isTimeZero =>
      this != null &&
      this!.hour == 0 &&
      this!.minute == 0 &&
      this!.second == 0 &&
      this!.millisecond == 0 &&
      this!.microsecond == 0;

  /// Checks if the year of this [DateTime] is a leap year.
  ///
  /// Returns `false` if the [DateTime] is `null`.
  bool get isLeapYear {
    if (this == null) return false;
    final int year = this!.year;
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
  }

  /// Returns `true` if this [DateTime] is a Saturday or a Sunday.
  ///
  /// This getter checks if the day of the week of the [DateTime] is either
  /// Saturday or Sunday. Returns `false` if the [DateTime] is `null`.
  ///
  /// Example:
  /// ```dart
  /// DateTime? saturday = DateTime(2023, 1, 7); // A Saturday
  /// print(saturday.isWeekend); // Outputs: true
  ///
  /// DateTime? monday = DateTime(2023, 1, 9); // A Monday
  /// print(monday.isWeekend); // Outputs: false
  /// ```
  bool get isWeekend =>
      this != null &&
      (this!.weekday == DateTime.saturday || this!.weekday == DateTime.sunday);

  /// Returns `true` if this [DateTime] is not a Saturday or Sunday.
  ///
  /// This getter checks if the day of the week of the [DateTime] is a
  /// workday (Monday through Friday). Returns `false` if the [DateTime] is `null`.
  ///
  /// Example:
  /// ```dart
  /// DateTime? friday = DateTime(2023, 1, 6); // A Friday
  /// print(friday.isWorkday); // Outputs: true
  ///
  /// DateTime? sunday = DateTime(2023, 1, 8); // A Sunday
  /// print(sunday.isWorkday); // Outputs: false
  /// ```
  ///
  /// Returns `false` for `null`.
  bool get isWorkday => this != null && !isWeekend;

  /// Returns whether the [hour] is before noon (ante meridiem) in the current timezone.
  ///
  /// This getter checks if the hour of the [DateTime] is less than 12, indicating AM.
  /// Returns `false` if the [DateTime] is `null`.
  ///
  /// Example:
  /// ```dart
  /// DateTime? morningTime = DateTime(2023, 1, 1, 9, 0); // 9:00 AM
  /// print(morningTime.isAm); // Outputs: true
  /// ```
  bool get isAm => this != null && this!.hour < 12;

  /// Returns whether the [hour] is after noon (post meridiem) in the current timezone.
  ///
  /// This getter checks if the hour of the [DateTime] is 12 or greater, indicating PM.
  /// Returns `false` if the [DateTime] is `null`.
  ///
  /// Example:
  /// ```dart
  /// DateTime? afternoonTime = DateTime(2023, 1, 1, 15, 0); // 3:00 PM
  /// print(afternoonTime.isPm); // Outputs: true
  /// ```
  bool get isPm => this != null && this!.hour >= 12;

  /// Returns `true` if this time is in the morning (`05:00` to `11:59`).
  bool get isMorning => this?.dayPeriod == MyDayPeriod.morning;

  /// Returns `true` if this time is in the afternoon (`12:00` to `16:59`).
  bool get isAfternoon => this?.dayPeriod == MyDayPeriod.afternoon;

  /// Returns `true` if this time is in the evening (`17:00` to `20:59`).
  bool get isEvening => this?.dayPeriod == MyDayPeriod.evening;

  /// Returns `true` if this time is in the night window (`21:00` to `04:59`).
  bool get isNight => this?.dayPeriod == MyDayPeriod.night;

  /// Checks if this [DateTime] is greater than [other].
  ///
  /// Returns `true` if this [DateTime] is later than [other], `false` otherwise.
  /// If this [DateTime] is null, returns `false`.
  bool isAfter(DateTime? other) {
    if (this == null || other == null) return false;

    return this!.isAfter(other);
  }

  /// Checks if this [DateTime] is less than [other].
  ///
  /// Returns `true` if this [DateTime] is earlier than [other], `false` otherwise.
  /// If this [DateTime] is null, returns `false`.
  bool isBefore(DateTime? other) {
    if (this == null || other == null) return false;

    return this!.isBefore(other);
  }

  /// Checks if this [DateTime] is after or equal to [other].
  ///
  /// Returns `true` if this [DateTime] is the same moment or later than [other],
  /// `false` otherwise.
  /// If this [DateTime] is null, returns `false`.
  bool isAfterOrEqualTo(DateTime? other) {
    return isAfter(other) || equals(other);
  }

  /// Checks if this [DateTime] is before or equal to [other].
  ///
  /// Returns `true` if this [DateTime] is the same moment or earlier than [other],
  /// `false` otherwise.
  /// If this [DateTime] is null, returns `false`.
  bool isBeforeOrEqualTo(DateTime? other) {
    if (this == null || other == null) return false;

    return isBefore(other) || equals(other);
  }

  /// Checks if this [DateTime] falls between [date1] and [date2],
  /// regardless of their order in the calendar.
  ///
  /// If [inclusive] is `true`, the boundaries ([date1] and [date2]) are included.
  /// If [inclusive] is `false`, the check is strictly between the two.
  ///
  /// Returns `false` if this [DateTime] is null.
  bool isBetween(DateTime? date1, DateTime? date2, {bool inclusive = true}) {
    if (this == null || date1 == null || date2 == null) return false;

    final start = date1.isBefore(date2) ? date1 : date2;
    final end = date1.isBefore(date2) ? date2 : date1;

    return inclusive
        ? (isAfterOrEqualTo(start) && isBeforeOrEqualTo(end))
        : (isAfter(start) && isBefore(end));
  }

  /// Returns true if the date of [DateTime] occurs before the date of [other].
  ///
  /// The comparison is independent of whether the time is in UTC or
  /// in the local time zone.
  bool isBeforeDate(DateTime? other) {
    final DateTime? a = _utcDateOnly(this);
    final DateTime? b = _utcDateOnly(other);
    if (a == null || b == null) return false;

    return a.isBefore(b);
  }

  /// Returns true if the date of [DateTime] occurs after the date of [other].
  ///
  /// The comparison is independent of whether the time is in UTC or
  /// in the local time zone.
  bool isAfterDate(DateTime? other) {
    final DateTime? a = _utcDateOnly(this);
    final DateTime? b = _utcDateOnly(other);
    if (a == null || b == null) return false;

    return a.isAfter(b);
  }

  /// Checks if this [DateTime] represents the same date as [other].
  ///
  /// Returns `true` if both [DateTime] instances have the same year, month, and day,
  /// `false` otherwise.
  /// If this [DateTime] is null, returns `false`.
  bool isSameDate(DateTime? other) {
    final DateTime? a = _utcDateOnly(this);
    final DateTime? b = _utcDateOnly(other);
    if (a == null || b == null) return false;

    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Checks if this [DateTime] represents the same time as [other].
  ///
  /// Returns `true` if both [DateTime] instances have the same hour, and minute
  /// `false` otherwise.
  /// If this [DateTime] is null, returns `false`.
  bool isSameTime(DateTime? other) {
    if (this == null || other == null) return false;

    final date = this!;
    return date.hour == other.hour && date.minute == other.minute;
  }

  /// Checks if this [DateTime] represents the same date and time as [other].
  ///
  /// Returns `true` if both [DateTime] instances have the same year, month, day, hour,
  /// and minute, `false` otherwise.
  /// If this [DateTime] is null, returns `false`.
  bool isSameDateAndTime(DateTime? other) {
    return isSameDate(other) && isSameTime(other);
  }

  /// Determines if this date falls within the same ISO week as [other].
  ///
  /// Dates are considered to be in the same ISO week if they have the same ISO week
  /// number within their respective years. This method handles daylight savings
  /// by comparing dates based on their UTC representation.
  ///
  /// Returns `true` if this date and [other] are in the same ISO week; otherwise, returns `false`.
  bool isSameWeek(DateTime? other) {
    if (this == null || other == null) return false;

    final DateTime a = DateTime.utc(this!.year, this!.month, this!.day);
    final DateTime b = DateTime.utc(other.year, other.month, other.day);

    // Same ISO week <=> same Monday (also distinguishes equal week numbers
    // in different years).
    return a.subtract(Duration(days: a.weekday - 1)) ==
        b.subtract(Duration(days: b.weekday - 1));
  }

  /// Returns `true` if this date and [other] are in the same month and year.
  ///
  /// Like [isSameDate], it compares the calendar fields of each value as they
  /// are, so a UTC and a local value can match.
  bool isSameMonth(DateTime? other) =>
      this != null &&
      other != null &&
      this!.year == other.year &&
      this!.month == other.month;

  /// Returns `true` if this date and [other] are in the same calendar year.
  bool isSameYear(DateTime? other) =>
      this != null && other != null && this!.year == other.year;

  /// Returns `true` if this and [other] represent the same moment in time.
  bool equals(DateTime? other) {
    if (this == null || other == null) return false;

    return this!.isAtSameMomentAs(other);
  }

  /// Is the given date the first day of a month?
  bool get isFirstDayOfMonth => this != null && isSameDate(this!.startOfMonth);

  /// Is the given date the last day of a month?
  bool get isLastDayOfMonth => this != null && isSameDate(this!.endOfMonth);

  /// Returns `true` if this date is today on the local calendar.
  ///
  /// The value is converted to local time first, so a UTC timestamp counts
  /// for the local day it falls on: 23:30 local is today even when it is
  /// already tomorrow in UTC. A date-only value stored as UTC midnight is a
  /// moment like any other, so outside UTC it can land on the day before;
  /// create date-only values in local time (`DateTime(2024, 3, 15)`).
  ///
  /// Example:
  /// ```dart
  /// DateTime.now().isToday; // true
  /// DateTime.now().toUtc().isToday; // true
  /// ```
  bool get isToday => _local.isSameDate(DateTime.now());

  /// Returns `true` if this date is yesterday on the local calendar. Converts
  /// to local time first, like [isToday].
  bool get isYesterday => _local.isSameDate(DateTime.now().previousDay);

  /// Returns `true` if this date is tomorrow on the local calendar. Converts
  /// to local time first, like [isToday].
  bool get isTomorrow => _local.isSameDate(DateTime.now().nextDay);

  /// Returns `true` if this date falls within the next calendar week.
  ///
  /// The range is from next week's Monday start through next week's Sunday end.
  /// Returns `false` when the receiver is `null`.
  ///
  /// Example:
  /// ```dart
  /// final nextMonday = DateTime.now().startOfWeek.addDays(7);
  /// print(nextMonday.isNextWeek); // true
  /// ```
  bool get isNextWeek {
    if (this == null) return false;

    final DateTime now = DateTime.now();
    final DateTime startOfNextWeek = now.startOfWeek.addDays(7);
    final DateTime endOfNextWeek = startOfNextWeek.endOfWeek;

    return isBetween(startOfNextWeek.startOfDay, endOfNextWeek.endOfDay);
  }

  /// Returns `true` if this date falls within the previous calendar week.
  ///
  /// The range is from last week's Monday start through last week's Sunday end.
  /// Returns `false` when the receiver is `null`.
  ///
  /// Example:
  /// ```dart
  /// final lastWednesday = DateTime.now().startOfWeek.subtractDays(5);
  /// print(lastWednesday.isLastWeek); // true
  /// ```
  bool get isLastWeek {
    if (this == null) return false;

    final DateTime now = DateTime.now();
    final DateTime startOfLastWeek = now.startOfWeek.subtractDays(7);
    final DateTime endOfLastWeek = startOfLastWeek.endOfWeek;

    return isBetween(startOfLastWeek.startOfDay, endOfLastWeek.endOfDay);
  }

  /// Checks if the current DateTime instance is in the past.
  ///
  /// Returns `true` if the current DateTime instance represents a moment
  /// before the current date and time as returned by [DateTime.now],
  /// otherwise returns `false`.
  ///
  /// Example:
  /// ```dart
  /// final dateTime = DateTime(2000);
  /// final bool result = dateTime.isPast;
  /// print(result); // true, since 2000 is in the past
  /// ```
  bool get isPast => isBefore(DateTime.now());

  /// Checks if the current DateTime instance is in the future.
  ///
  /// Returns `true` if the current DateTime instance represents a moment
  /// after the current date and time as returned by [DateTime.now],
  /// otherwise returns `false`.
  ///
  /// Example:
  /// ```dart
  /// final dateTime = DateTime(3000);
  /// final bool result = dateTime.isFuture;
  /// print(result); // true, since 3000 is in the future
  /// ```
  bool get isFuture => isAfter(DateTime.now());

  /// Returns `true` if this date is in the previous calendar month, in local
  /// time. Converts to local time first, like [isToday].
  bool get isInPreviousMonth =>
      _local.isSameMonth(DateTime.now().startOfMonth.addMonths(-1));

  /// Returns `true` if this date is in the next calendar month, in local
  /// time. Converts to local time first, like [isToday].
  bool get isInNextMonth =>
      _local.isSameMonth(DateTime.now().startOfMonth.addMonths(1));

  /// Returns `true` if this date is in the previous calendar year, in local
  /// time. Converts to local time first, like [isToday].
  bool get isInPreviousYear =>
      this != null && _local!.year == DateTime.now().year - 1;

  /// Returns `true` if this date is in the next calendar year, in local
  /// time. Converts to local time first, like [isToday].
  bool get isInNextYear =>
      this != null && _local!.year == DateTime.now().year + 1;

  /// Checks if the datetime has passed a specified duration.
  ///
  /// Returns `true` if `DateTime.now()` is after `this + duration`.
  /// Otherwise, returns `false`.
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime.parse('2024-05-27T14:31:57.505Z');
  /// final bool result = date.hasDurationPassed(Duration(hours: 5, minutes: 30));
  /// print(result); // Returns true if the current time is past 20:01:57.505Z on 2024-05-27
  /// ```
  bool hasDurationPassed(Duration duration) {
    if (this == null) return false;

    return DateTime.now().isAfter(this!.add(duration));
  }
}
