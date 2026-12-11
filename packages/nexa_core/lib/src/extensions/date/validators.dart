import 'converters.dart';
import 'operators.dart';
import 'sanitizers.dart';

/// Checks on a nullable [DateTime].
///
/// Every check returns `false` when this value, or a date it is compared
/// with, is `null`.
extension MyDateValidators on DateTime? {
  /// This value in local time, for checks against today's local date. A UTC
  /// value late in the day can already be tomorrow (or still yesterday) in
  /// UTC, so comparing its UTC fields with the local date would be wrong.
  DateTime? get _local => this?.toLocal();

  DateTime? _utcDateOnly(DateTime? value) {
    if (value == null) return null;
    return DateTime.utc(value.year, value.month, value.day);
  }

  /// Returns `true` if the time is exactly midnight: the hour and every
  /// smaller field are zero.
  bool get isTimeZero =>
      this != null &&
      this!.hour == 0 &&
      this!.minute == 0 &&
      this!.second == 0 &&
      this!.millisecond == 0 &&
      this!.microsecond == 0;

  /// Returns `true` if this date's year is a leap year.
  bool get isLeapYear {
    if (this == null) return false;
    final int year = this!.year;
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
  }

  /// Returns `true` if this date is a Saturday or a Sunday.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 1, 7).isWeekend; // true (Saturday)
  /// DateTime(2023, 1, 9).isWeekend; // false (Monday)
  /// ```
  bool get isWeekend =>
      this != null &&
      (this!.weekday == DateTime.saturday || this!.weekday == DateTime.sunday);

  /// Returns `true` if this date is a Monday to Friday.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 1, 6).isWorkday; // true (Friday)
  /// DateTime(2023, 1, 8).isWorkday; // false (Sunday)
  /// ```
  bool get isWorkday => this != null && !isWeekend;

  /// Returns `true` if the hour is before noon (`00:00` to `11:59`).
  ///
  /// Uses this value's own hour, so a UTC value is checked in UTC.
  bool get isAm => this != null && this!.hour < 12;

  /// Returns `true` if the hour is noon or later (`12:00` to `23:59`).
  ///
  /// Uses this value's own hour, so a UTC value is checked in UTC.
  bool get isPm => this != null && this!.hour >= 12;

  /// Returns `true` if the time is in the morning (`05:00` to `11:59`), see
  /// [MyDateConverters.dayPeriod].
  bool get isMorning => this?.dayPeriod == MyDayPeriod.morning;

  /// Returns `true` if the time is in the afternoon (`12:00` to `16:59`).
  bool get isAfternoon => this?.dayPeriod == MyDayPeriod.afternoon;

  /// Returns `true` if the time is in the evening (`17:00` to `20:59`).
  bool get isEvening => this?.dayPeriod == MyDayPeriod.evening;

  /// Returns `true` if the time is at night (`21:00` to `04:59`).
  bool get isNight => this?.dayPeriod == MyDayPeriod.night;

  /// Same as [DateTime.isAfter], but `false` when either date is `null`.
  bool isAfter(DateTime? other) {
    if (this == null || other == null) return false;

    return this!.isAfter(other);
  }

  /// Same as [DateTime.isBefore], but `false` when either date is `null`.
  bool isBefore(DateTime? other) {
    if (this == null || other == null) return false;

    return this!.isBefore(other);
  }

  /// Returns `true` if this is after [other] or at the same moment.
  bool isAfterOrEqualTo(DateTime? other) {
    return isAfter(other) || equals(other);
  }

  /// Returns `true` if this is before [other] or at the same moment.
  bool isBeforeOrEqualTo(DateTime? other) {
    if (this == null || other == null) return false;

    return isBefore(other) || equals(other);
  }

  /// Returns `true` if this falls between [date1] and [date2], in either
  /// order.
  ///
  /// With [inclusive] (the default), being at the same moment as either bound
  /// counts; without it, this must be strictly between them.
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2024, 6, 15);
  /// date.isBetween(DateTime(2024, 6, 30), DateTime(2024, 6, 1)); // true
  /// date.isBetween(date, DateTime(2024, 6, 30), inclusive: false); // false
  /// ```
  bool isBetween(DateTime? date1, DateTime? date2, {bool inclusive = true}) {
    if (this == null || date1 == null || date2 == null) return false;

    final start = date1.isBefore(date2) ? date1 : date2;
    final end = date1.isBefore(date2) ? date2 : date1;

    return inclusive
        ? (isAfterOrEqualTo(start) && isBeforeOrEqualTo(end))
        : (isAfter(start) && isBefore(end));
  }

  /// Returns `true` if this date's calendar day is before [other]'s, ignoring
  /// the time of day.
  ///
  /// Each value's own year, month and day are compared, without converting
  /// between UTC and local time.
  bool isBeforeDate(DateTime? other) {
    final DateTime? a = _utcDateOnly(this);
    final DateTime? b = _utcDateOnly(other);
    if (a == null || b == null) return false;

    return a.isBefore(b);
  }

  /// Returns `true` if this date's calendar day is after [other]'s, ignoring
  /// the time of day. Compares like [isBeforeDate].
  bool isAfterDate(DateTime? other) {
    final DateTime? a = _utcDateOnly(this);
    final DateTime? b = _utcDateOnly(other);
    if (a == null || b == null) return false;

    return a.isAfter(b);
  }

  /// Returns `true` if this and [other] have the same year, month and day,
  /// ignoring the time of day.
  ///
  /// Each value's own fields are compared, without converting between UTC and
  /// local time.
  bool isSameDate(DateTime? other) {
    final DateTime? a = _utcDateOnly(this);
    final DateTime? b = _utcDateOnly(other);
    if (a == null || b == null) return false;

    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Returns `true` if this and [other] have the same hour and minute,
  /// ignoring the date, the seconds and smaller fields.
  ///
  /// Each value's own fields are compared, without converting between UTC and
  /// local time.
  bool isSameTime(DateTime? other) {
    if (this == null || other == null) return false;

    final date = this!;
    return date.hour == other.hour && date.minute == other.minute;
  }

  /// Returns `true` if this and [other] have the same date, hour and minute.
  /// Combines [isSameDate] and [isSameTime].
  bool isSameDateAndTime(DateTime? other) {
    return isSameDate(other) && isSameTime(other);
  }

  /// Returns `true` if this and [other] fall in the same Monday-to-Sunday week
  /// (ISO 8601), whatever the locale.
  ///
  /// Compares calendar days like [isSameDate], so the time of day and daylight
  /// saving changes don't matter, and the same week number in different years
  /// doesn't match.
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

  /// Same as [DateTime.isAtSameMomentAs], but `false` when either date is
  /// `null`.
  bool equals(DateTime? other) {
    if (this == null || other == null) return false;

    return this!.isAtSameMomentAs(other);
  }

  /// Returns `true` if this date is the 1st of its month.
  bool get isFirstDayOfMonth => this != null && isSameDate(this!.startOfMonth);

  /// Returns `true` if this date is the last day of its month.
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

  /// Returns `true` if this date falls in next week, from Monday 00:00 to
  /// Sunday 23:59:59.999999 on the local calendar.
  ///
  /// Example:
  /// ```dart
  /// final nextMonday = DateTime.now().startOfWeek.addDays(7);
  /// nextMonday.isNextWeek; // true
  /// ```
  bool get isNextWeek {
    if (this == null) return false;

    final DateTime now = DateTime.now();
    final DateTime startOfNextWeek = now.startOfWeek.addDays(7);
    final DateTime endOfNextWeek = startOfNextWeek.endOfWeek;

    return isBetween(startOfNextWeek.startOfDay, endOfNextWeek.endOfDay);
  }

  /// Returns `true` if this date falls in last week, from Monday 00:00 to
  /// Sunday 23:59:59.999999 on the local calendar.
  ///
  /// Example:
  /// ```dart
  /// final lastWednesday = DateTime.now().startOfWeek.subtractDays(5);
  /// lastWednesday.isLastWeek; // true
  /// ```
  bool get isLastWeek {
    if (this == null) return false;

    final DateTime now = DateTime.now();
    final DateTime startOfLastWeek = now.startOfWeek.subtractDays(7);
    final DateTime endOfLastWeek = startOfLastWeek.endOfWeek;

    return isBetween(startOfLastWeek.startOfDay, endOfLastWeek.endOfDay);
  }

  /// Returns `true` if this moment is before [DateTime.now].
  ///
  /// Example:
  /// ```dart
  /// DateTime(2000).isPast; // true
  /// ```
  bool get isPast => isBefore(DateTime.now());

  /// Returns `true` if this moment is after [DateTime.now].
  ///
  /// Example:
  /// ```dart
  /// DateTime(3000).isFuture; // true
  /// ```
  bool get isFuture => isAfter(DateTime.now());

  /// Returns `true` if this date is in last calendar month. Converts to
  /// local time first, like [isToday].
  bool get isInPreviousMonth =>
      _local.isSameMonth(DateTime.now().startOfMonth.addMonths(-1));

  /// Returns `true` if this date is in next calendar month. Converts to
  /// local time first, like [isToday].
  bool get isInNextMonth =>
      _local.isSameMonth(DateTime.now().startOfMonth.addMonths(1));

  /// Returns `true` if this date is in last calendar year. Converts to local
  /// time first, like [isToday].
  bool get isInPreviousYear =>
      this != null && _local!.year == DateTime.now().year - 1;

  /// Returns `true` if this date is in next calendar year. Converts to local
  /// time first, like [isToday].
  bool get isInNextYear =>
      this != null && _local!.year == DateTime.now().year + 1;

  /// Returns `true` once [duration] has passed since this date, that is when
  /// [DateTime.now] is after `this + duration`.
  ///
  /// Example:
  /// ```dart
  /// final sentAt = DateTime.now().subtract(const Duration(minutes: 10));
  /// sentAt.hasDurationPassed(const Duration(minutes: 5)); // true
  /// sentAt.hasDurationPassed(const Duration(hours: 1)); // false
  /// ```
  bool hasDurationPassed(Duration duration) {
    if (this == null) return false;

    return DateTime.now().isAfter(this!.add(duration));
  }
}
