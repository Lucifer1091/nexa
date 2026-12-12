import 'dart:async';

/// Conversion, comparison and scheduling helpers for [Duration].
extension MyDurationHelpers on Duration {
  /// The number of whole weeks, cut off like [Duration.inDays].
  ///
  /// ```dart
  /// const Duration(days: 13).inWeeks; // 1
  /// ```
  int get inWeeks => inDays ~/ DateTime.daysPerWeek;

  /// The number of whole 365-day years, ignoring leap years.
  ///
  /// ```dart
  /// const Duration(days: 730).inYears; // 2
  /// ```
  int get inYears => inDays ~/ 365;

  /// The current time plus this duration.
  ///
  /// ```dart
  /// final expiresAt = const Duration(hours: 2).fromNow;
  /// ```
  DateTime get fromNow => DateTime.now().add(this);

  /// The current time minus this duration.
  ///
  /// ```dart
  /// final startedAt = const Duration(minutes: 30).ago;
  /// ```
  DateTime get ago => DateTime.now().subtract(this);

  /// Returns a [Future] that completes after this duration.
  ///
  /// ```dart
  /// await const Duration(seconds: 2).delay();
  /// ```
  Future<void> delay() => Future<void>.delayed(this);

  /// Waits for this duration, then runs [computation] and completes with its
  /// result.
  ///
  /// ```dart
  /// final value = await const Duration(milliseconds: 300).delayThen(() => 42);
  /// ```
  Future<T> delayThen<T>(FutureOr<T> Function() computation) =>
      Future<T>.delayed(this, computation);

  /// Returns this duration limited to the range [min]–[max].
  ///
  /// Either bound may be left out. [min] must not be longer than [max].
  ///
  /// ```dart
  /// const Duration(hours: 18).clamp(
  ///   min: const Duration(days: 5),
  ///   max: const Duration(days: 10),
  /// ); // 5 days
  /// ```
  Duration clamp({Duration? min, Duration? max}) {
    assert(
      min == null || max == null || min <= max,
      'Duration min has to be shorter than max\n(min: $min - max: $max)',
    );
    if (min != null && this < min) return min;
    if (max != null && this > max) return max;
    return this;
  }

  /// `true` when the largest whole unit of this duration is years.
  ///
  /// The `isIn…` getters describe the largest whole unit, so exactly one of
  /// them is `true` for any duration of at least a millisecond. They ignore
  /// the sign.
  ///
  /// ```dart
  /// const Duration(days: 400).isInYears; // true
  /// const Duration(days: 400).isInDays; // false
  /// ```
  bool get isInYears => abs().inYears > 0;

  /// `true` when this duration is at least a day but less than a year.
  bool get isInDays => abs().inDays > 0 && !isInYears;

  /// `true` when this duration is at least an hour but less than a day.
  bool get isInHours => abs().inHours > 0 && abs().inDays == 0;

  /// `true` when this duration is at least a minute but less than an hour.
  bool get isInMinutes => abs().inMinutes > 0 && abs().inHours == 0;

  /// `true` when this duration is at least a second but less than a minute.
  bool get isInSeconds => abs().inSeconds > 0 && abs().inMinutes == 0;

  /// `true` when this duration is at least a millisecond but less than a
  /// second.
  bool get isInMillis => abs().inMilliseconds > 0 && abs().inSeconds == 0;

  /// The hours left over after whole days, with the duration's sign.
  ///
  /// ```dart
  /// const Duration(days: 1, hours: 2).hoursPart; // 2
  /// const Duration(minutes: -90).hoursPart; // -1
  /// ```
  int get hoursPart => inHours.remainder(Duration.hoursPerDay);

  /// The minutes left over after whole hours, with the duration's sign.
  ///
  /// ```dart
  /// const Duration(hours: 1, minutes: 3).minutesPart; // 3
  /// const Duration(minutes: -90).minutesPart; // -30
  /// ```
  int get minutesPart => inMinutes.remainder(Duration.minutesPerHour);

  /// The seconds left over after whole minutes, with the duration's sign.
  ///
  /// ```dart
  /// const Duration(minutes: 1, seconds: 4).secondsPart; // 4
  /// ```
  int get secondsPart => inSeconds.remainder(Duration.secondsPerMinute);
}
