import 'lookupmessages.dart';

/// Hungarian Messages
class HuMessages implements FutureLookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => 'ezelőtt';
  @override
  String suffixFromNow() => 'múlva';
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
  String wordSeparator() => ' ';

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

class HuShortMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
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
  String wordSeparator() => ' ';
}
