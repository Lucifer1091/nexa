import 'validators.dart';

/// Comparison and arithmetic operators for [DateTime].
///
/// The comparison operators compare moments, like [DateTime.isBefore], so a
/// UTC and a local value for the same instant pass both `<=` and `>=`.
/// [DateTime.==] is stricter: it also needs the same time zone. To test
/// equality alongside these operators, use [DateTime.isAtSameMomentAs].
extension MyDateOperators on DateTime {
  /// Whether this is strictly before [other]. Same as [DateTime.isBefore].
  bool operator <(DateTime other) => isBefore(other);

  /// Whether this is strictly after [other]. Same as [DateTime.isAfter].
  bool operator >(DateTime other) => isAfter(other);

  /// Whether this is before [other] or at the same moment.
  bool operator <=(DateTime other) => isBeforeOrEqualTo(other);

  /// Whether this is after [other] or at the same moment.
  bool operator >=(DateTime other) => isAfterOrEqualTo(other);

  /// Adds [duration]. Same as [DateTime.add].
  ///
  /// This is an exact duration, so across a daylight saving change
  /// `date + Duration(days: 1)` can land at a different time of day. Use
  /// [MyDateArithmetic.addDays] for calendar days.
  DateTime operator +(Duration duration) => add(duration);

  /// Subtracts [duration]. Same as [DateTime.subtract].
  ///
  /// Like `+`, this is an exact duration; use [MyDateArithmetic.addDays] with
  /// a negative number for calendar days.
  DateTime operator -(Duration duration) => subtract(duration);
}

/// Calendar-style add and subtract helpers for [DateTime].
///
/// Day, week, month, quarter and year steps change calendar fields and keep
/// the time of day, also across daylight saving changes. Hour and minute steps
/// add exact durations. Every result keeps this value's UTC or local mode, and
/// a negative number moves the other way.
extension MyDateArithmetic on DateTime {
  /// Returns this date moved by [years] calendar years, keeping the time of
  /// day.
  ///
  /// When the day doesn't exist in the target year (February 29th), it is
  /// clamped to the last day of the month.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31).addYears(2); // 2022-12-31
  /// DateTime(2020, 2, 29).addYears(1); // 2021-02-28
  /// ```
  DateTime addYears(int years) => addMonths(years * 12);

  /// Returns this date moved by [months] calendar months, keeping the time of
  /// day.
  ///
  /// When the day doesn't exist in the target month, it is clamped to that
  /// month's last day.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31).addMonths(1); // 2021-01-31
  /// DateTime(2020, 12, 31).addMonths(2); // 2021-02-28
  /// ```
  DateTime addMonths(int months) {
    final int total = year * 12 + month - 1 + months;
    final int targetYear = (total - total % 12) ~/ 12;
    final int targetMonth = total % 12 + 1;
    final int lastDay = DateTime.utc(targetYear, targetMonth + 1, 0).day;
    return copyWith(
      year: targetYear,
      month: targetMonth,
      day: day > lastDay ? lastDay : day,
    );
  }

  /// Returns this date moved by [quarters] quarters of three months each, see
  /// [addMonths].
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31).addQuarters(1); // 2021-03-31
  /// DateTime(2020, 12, 31).addQuarters(2); // 2021-06-30
  /// ```
  DateTime addQuarters(int quarters) => addMonths(quarters * 3);

  /// Returns this date moved by [weeks] weeks of seven calendar days, keeping
  /// the time of day.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31).addWeeks(1); // 2021-01-07
  /// DateTime(2020, 12, 31).addWeeks(14); // 2021-04-08
  /// ```
  DateTime addWeeks(int weeks) => addDays(DateTime.daysPerWeek * weeks);

  /// Returns this date moved by [days] calendar days, keeping the time of day.
  ///
  /// Unlike `add(Duration(days: days))`, the time of day stays the same across
  /// a daylight saving change.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31).addDays(2); // 2021-01-02
  /// DateTime(2020, 12, 31).addDays(14); // 2021-01-14
  /// ```
  DateTime addDays(int days) => copyWith(day: day + days);

  /// Returns this date moved by [days] working days (Monday to Friday),
  /// keeping the time of day.
  ///
  /// Saturdays and Sundays are skipped. From a weekend, the first working day
  /// counts as one, so Saturday plus one working day is Monday. Zero returns
  /// this date unchanged, even on a weekend.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2024, 5, 1).addWorkingDays(10); // 2024-05-15
  /// DateTime(2024, 5, 4).addWorkingDays(1); // Saturday -> 2024-05-06
  /// ```
  DateTime addWorkingDays(int days) {
    final int step = days < 0 ? -1 : 1;
    int remaining = days.abs();
    DateTime result = this;
    while (remaining > 0) {
      result = result.addDays(step);
      if (result.weekday != DateTime.saturday &&
          result.weekday != DateTime.sunday) {
        remaining--;
      }
    }
    return result;
  }

  /// Adds [hours] exact hours. Same as `add(Duration(hours: hours))`.
  ///
  /// Across a daylight saving change the clock time shifts too; use [addDays]
  /// for calendar days.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31, 12).addHours(2); // 2020-12-31 14:00
  /// DateTime(2020, 12, 31, 23).addHours(5); // 2021-01-01 04:00
  /// ```
  DateTime addHours(int hours) => add(Duration(hours: hours));

  /// Adds [minutes] exact minutes. Same as `add(Duration(minutes: minutes))`.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31, 12).addMinutes(30); // 2020-12-31 12:30
  /// DateTime(2020, 12, 31, 23, 45).addMinutes(15); // 2021-01-01 00:00
  /// ```
  DateTime addMinutes(int minutes) => add(Duration(minutes: minutes));

  /// Returns this date moved back by [years] calendar years. Same as
  /// `addYears(-years)`.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2022, 12, 31).subtractYears(2); // 2020-12-31
  /// DateTime(2024, 2, 29).subtractYears(1); // 2023-02-28
  /// ```
  DateTime subtractYears(int years) => addYears(-years);

  /// Returns this date moved back by [months] calendar months. Same as
  /// `addMonths(-months)`.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2021, 2, 28).subtractMonths(2); // 2020-12-28
  /// DateTime(2021, 3, 31).subtractMonths(1); // 2021-02-28
  /// ```
  DateTime subtractMonths(int months) => addMonths(-months);

  /// Returns this date moved back by [quarters] quarters. Same as
  /// `addQuarters(-quarters)`.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2021, 3, 31).subtractQuarters(1); // 2020-12-31
  /// DateTime(2021, 6, 30).subtractQuarters(2); // 2020-12-30
  /// ```
  DateTime subtractQuarters(int quarters) => addMonths(-quarters * 3);

  /// Returns this date moved back by [days] calendar days. Same as
  /// `addDays(-days)`.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2021, 1, 2).subtractDays(2); // 2020-12-31
  /// DateTime(2021, 1, 15).subtractDays(14); // 2021-01-01
  /// ```
  DateTime subtractDays(int days) => addDays(-days);

  /// Returns this date moved back by [days] working days. Same as
  /// `addWorkingDays(-days)`.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2024, 5, 31).subtractWorkingDays(10); // 2024-05-17
  /// ```
  DateTime subtractWorkingDays(int days) => addWorkingDays(-days);

  /// Subtracts [hours] exact hours. Same as `subtract(Duration(hours: hours))`.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31, 14).subtractHours(2); // 2020-12-31 12:00
  /// DateTime(2021, 1, 1, 4).subtractHours(5); // 2020-12-31 23:00
  /// ```
  DateTime subtractHours(int hours) => subtract(Duration(hours: hours));

  /// Subtracts [minutes] exact minutes. Same as
  /// `subtract(Duration(minutes: minutes))`.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 12, 31, 12, 30).subtractMinutes(30); // 2020-12-31 12:00
  /// DateTime(2020, 12, 31, 23, 59).subtractMinutes(15); // 2020-12-31 23:44
  /// ```
  DateTime subtractMinutes(int minutes) => subtract(Duration(minutes: minutes));
}
