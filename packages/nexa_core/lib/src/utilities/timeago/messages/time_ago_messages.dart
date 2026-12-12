/// The texts `MyTimeAgo` uses for one language.
///
/// Extend it to add a language, or to change one, then register it with
/// `MyTimeAgo.setLocaleMessages`. `MyTimeAgo.format` builds
/// `prefix + amount + suffix`, joined by [wordSeparator] and skipping empty
/// parts: English uses no prefix and the suffix "ago", Spanish the prefix
/// "hace" and no suffix.
///
/// ```dart
/// class MyEnglish extends MyTimeAgoMessages {
///   @override
///   String get prefixAgo => '';
///   @override
///   String get prefixFromNow => 'in';
///   @override
///   String get suffixAgo => 'ago';
///   @override
///   String get suffixFromNow => '';
///   @override
///   String lessThanOneMinute(int seconds) => 'a moment';
///   @override
///   String minutes(int minutes) => minutes == 1 ? 'a minute' : '$minutes minutes';
///   // … hours, days, months and years in the same way.
/// }
///
/// MyTimeAgo.setLocaleMessages('en', MyEnglish());
/// ```
abstract class MyTimeAgoMessages {
  /// Creates the texts for one language.
  const MyTimeAgoMessages();

  /// The text before the amount for past dates, such as "hace" in Spanish.
  String get prefixAgo;

  /// The text before the amount for future dates, such as "in".
  String get prefixFromNow;

  /// The text after the amount for past dates, such as "ago".
  String get suffixAgo;

  /// The text after the amount for future dates, such as "from now".
  String get suffixFromNow;

  /// The amount for less than a minute, such as "a moment".
  String lessThanOneMinute(int seconds);

  /// The amount in minutes, such as "5 minutes".
  String minutes(int minutes);

  /// The amount in hours, such as "5 hours".
  String hours(int hours);

  /// The amount in days, such as "5 days".
  String days(int days);

  /// The amount in weeks, such as "2 weeks", or `null` (the default) to
  /// show days instead. Used from 7 to 29 days.
  String? weeks(int weeks) => null;

  /// The amount in months, such as "5 months".
  String months(int months);

  /// The amount in years, such as "5 years".
  String years(int years);

  /// The text between the prefix, the amount and the suffix.
  String get wordSeparator => ' ';
}

/// [MyTimeAgoMessages] for languages whose words change form for future
/// dates.
///
/// `MyTimeAgo.format` uses these instead of the [MyTimeAgoMessages] amounts
/// when the date is in the future. Czech, for example, says "před 2
/// hodinami" (2 hours ago) but "za 2 hodiny" (in 2 hours).
abstract class MyTimeAgoFutureMessages extends MyTimeAgoMessages {
  /// Creates the texts for one language.
  const MyTimeAgoFutureMessages();

  /// The amount when a future time is less than a minute away.
  String lessThanOneMinuteFromNow(int seconds);

  /// The amount when a future time is minutes away.
  String minutesFromNow(int minutes);

  /// The amount when a future time is hours away.
  String hoursFromNow(int hours);

  /// The amount when a future time is days away.
  String daysFromNow(int days);

  /// The amount when a future time is weeks away, or `null` (the default)
  /// to use [weeks].
  String? weeksFromNow(int weeks) => null;

  /// The amount when a future time is months away.
  String monthsFromNow(int months);

  /// The amount when a future time is years away.
  String yearsFromNow(int years);
}
