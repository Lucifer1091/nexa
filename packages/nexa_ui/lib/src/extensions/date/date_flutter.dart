import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import 'range.dart';

/// Conversions between [DateTime] and Flutter's [TimeOfDay] and
/// [DateTimeRange].
extension MyDateTimeFlutterConversions on DateTime {
  /// Converts the [DateTime] value to a [TimeOfDay] object.
  ///
  /// Returns the [TimeOfDay] object.
  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);

  /// Creates a [DateTimeRange] from this to [other].
  ///
  /// If this is after [other], the range is swapped to maintain chronological order.
  /// Returns a [DateTimeRange] with the correct start and end dates.
  DateTimeRange toRange(DateTime other) {
    if (this <= other) return DateTimeRange(start: this, end: other);

    return DateTimeRange(start: other, end: this);
  }

  /// Returns a copy using [time] for hour/minute while preserving the date.
  ///
  /// If [time] is omitted, the original time is preserved.
  DateTime copyTime([TimeOfDay? time]) {
    return (isUtc ? DateTime.utc : DateTime.new)(
      year,
      month,
      day,
      time?.hour ?? hour,
      time?.minute ?? minute,
    );
  }
}

/// [DateTimeRange] checks for nullable [DateTime] values.
extension MyDateTimeWithinRange on DateTime? {
  /// Checks if a [DateTime] is within a given [DateTimeRange].
  ///
  /// Returns `true` if this [DateTime] is not null and falls within the provided
  /// [range], inclusive of the start and end dates. Returns `false` if the
  /// [DateTime] is `null`.
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime.now();
  /// final range = DateTimeRange(
  ///   start: DateTime.now().subtract(const Duration(days: 1)),
  ///   end: DateTime.now().add(const Duration(days: 1)),
  /// );
  /// print(date.isWithinRange(range)); // Outputs: true
  /// ```
  bool isWithinRange(DateTimeRange range) =>
      this != null && range.includes(this!);
}

/// Parses strings into Flutter's [TimeOfDay].
extension MyParseTimeOfDay on String? {
  /// Converts the string to a [TimeOfDay] object using the 'hh:mm a' format.
  ///
  /// The string must be in the format 'hh:mm a', for example, '02:30 PM'.
  ///
  /// Throws a [FormatException] if the string does not conform to the expected format.
  ///
  /// Returns a [TimeOfDay] object representing the parsed time.
  TimeOfDay? toTime() {
    if (isBlank) return null;

    final format = DateFormat.jm();
    return TimeOfDay.fromDateTime(format.parse(this!));
  }
}
