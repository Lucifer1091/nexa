/// [LookupMessages] template for any language
abstract class LookupMessages {
  /// Example: `prefixAgo()` 1 min `suffixAgo()`
  String prefixAgo();

  /// Example: `prefixFromNow()` 1 min `suffixFromNow()`
  String prefixFromNow();

  /// Example: `prefixAgo()` 1 min `suffixAgo()`
  String suffixAgo();

  /// Example: `prefixFromNow()` 1 min `suffixFromNow()`
  String suffixFromNow();

  /// Format when time is less than a minute
  String lessThanOneMinute(int seconds);

  /// Format when time is in minutes
  String minutes(int minutes);

  /// Format when time is in hours
  String hours(int hours);

  /// Format when time is in days
  String days(int days);

  /// Format when time is in months
  String months(int months);

  /// Format when time is in years
  String years(int years);

  /// word separator when words are concatenated
  String wordSeparator() => ' ';
}

/// Extra texts for languages whose words change form for future dates.
///
/// `MyTimeAgo.format` uses these instead of the [LookupMessages] units when
/// the date is in the future. Czech, for example, says "před 2 hodinami"
/// (2 hours ago) but "za 2 hodiny" (in 2 hours).
abstract interface class FutureLookupMessages implements LookupMessages {
  /// Format when a future time is less than a minute away.
  String lessThanOneMinuteFromNow(int seconds);

  /// Format when a future time is minutes away.
  String minutesFromNow(int minutes);

  /// Format when a future time is hours away.
  String hoursFromNow(int hours);

  /// Format when a future time is days away.
  String daysFromNow(int days);

  /// Format when a future time is months away.
  String monthsFromNow(int months);

  /// Format when a future time is years away.
  String yearsFromNow(int years);
}
