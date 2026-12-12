part of '../timeago.dart';

/// Italian messages
class _ItMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => 'tra';
  @override
  String get suffixAgo => 'fa';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'meno di un minuto';

  @override
  String minutes(int minutes) => minutes == 1 ? 'un minuto' : '$minutes minuti';

  @override
  String hours(int hours) => hours == 1 ? "un'ora" : '$hours ore';

  @override
  String days(int days) => days == 1 ? 'un giorno' : '$days giorni';

  @override
  String months(int months) => months == 1 ? 'un mese' : '$months mesi';

  @override
  String years(int years) => years == 1 ? 'un anno' : '$years anni';

  @override
  String get wordSeparator => ' ';
}

/// Italian short messages
class _ItShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'ora';

  @override
  String minutes(int minutes) => '$minutes m';

  @override
  String hours(int hours) => '$hours o';

  @override
  String days(int days) => '$days g';

  @override
  String months(int months) => '$months m';

  @override
  String years(int years) => '$years a';

  @override
  String get wordSeparator => ' ';
}
