part of '../timeago.dart';

/// Hungarian Messages
class _HuMessages extends MyTimeAgoFutureMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => 'ezelőtt';
  @override
  String get suffixFromNow => 'múlva';
  @override
  String lessThanOneMinute(int seconds) => 'egy pillanattal';

  @override
  String minutes(int minutes) => '$minutes perccel';

  @override
  String hours(int hours) => '$hours órával';

  @override
  String days(int days) => '$days nappal';

  @override
  String months(int months) => '$months hónappal';

  @override
  String years(int years) => '$years évvel';
  @override
  String get wordSeparator => ' ';

  // Future dates take the plain noun before "múlva": "2 óra múlva".
  @override
  String lessThanOneMinuteFromNow(int seconds) => 'egy pillanat';
  @override
  String minutesFromNow(int minutes) => '$minutes perc';
  @override
  String hoursFromNow(int hours) => '$hours óra';
  @override
  String daysFromNow(int days) => '$days nap';
  @override
  String monthsFromNow(int months) => '$months hónap';
  @override
  String yearsFromNow(int years) => '$years év';
}

/// Hungarian short Messages

class _HuShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'most';

  @override
  String minutes(int minutes) => '$minutes perce';

  @override
  String hours(int hours) => '$hours órája';

  @override
  String days(int days) => '$days napja';

  @override
  String months(int months) => '$months hónapja';

  @override
  String years(int years) => '$years éve';

  @override
  String get wordSeparator => ' ';
}
