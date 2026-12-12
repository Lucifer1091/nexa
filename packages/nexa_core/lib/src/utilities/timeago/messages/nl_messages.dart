part of '../timeago.dart';

/// Dutch messages
class _NlMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => 'over';
  @override
  String get suffixAgo => 'geleden';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'een moment';

  @override
  String minutes(int minutes) => minutes == 1 ? '1 minuut' : '$minutes minuten';

  @override
  String hours(int hours) => '$hours uur';

  @override
  String days(int days) => days == 1 ? '1 dag' : '$days dagen';

  @override
  String months(int months) => months == 1 ? '1 maand' : '$months maanden';

  @override
  String years(int years) => '$years jaar';

  @override
  String get wordSeparator => ' ';
}

/// Dutch short messages
class _NlShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'nu';

  @override
  String minutes(int minutes) => '$minutes min';

  @override
  String hours(int hours) => '$hours u';

  @override
  String days(int days) => '$days d';

  @override
  String months(int months) => '$months ma';

  @override
  String years(int years) => '$years jr';

  @override
  String get wordSeparator => ' ';
}
