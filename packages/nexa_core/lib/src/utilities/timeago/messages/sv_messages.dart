part of '../timeago.dart';

/// Swedish messages
class _SvMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'för';
  @override
  String get prefixFromNow => 'om';
  @override
  String get suffixAgo => 'sedan';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'en stund';

  @override
  String minutes(int minutes) => minutes == 1 ? '1 minut' : '$minutes minuter';

  @override
  String hours(int hours) => hours == 1 ? '1 timme' : '$hours timmar';

  @override
  String days(int days) => days == 1 ? '1 dag' : '$days dagar';

  @override
  String months(int months) => months == 1 ? '1 månad' : '$months månader';

  @override
  String years(int years) => '$years år';

  @override
  String get wordSeparator => ' ';
}

/// Swedish Short messages
class _SvShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'för';
  @override
  String get prefixFromNow => 'om';
  @override
  String get suffixAgo => 'sedan';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'nu';

  @override
  String minutes(int minutes) => '$minutes min';

  @override
  String hours(int hours) => '$hours h';

  @override
  String days(int days) => '$days d';

  @override
  String months(int months) => '$months må';

  @override
  String years(int years) => '$years år';

  @override
  String get wordSeparator => ' ';
}
