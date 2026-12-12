part of '../timeago.dart';

/// French messages
class _FrMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'il y a';
  @override
  String get prefixFromNow => "d'ici";
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => "moins d'une minute";

  @override
  String minutes(int minutes) =>
      minutes == 1 ? 'une minute' : 'environ $minutes minutes';

  @override
  String hours(int hours) => hours == 1 ? 'une heure' : '$hours heures';

  @override
  String days(int days) => days == 1 ? 'un jour' : 'environ $days jours';

  @override
  String months(int months) => months == 1 ? 'un mois' : 'environ $months mois';

  @override
  String years(int years) => years == 1 ? 'un an' : '$years ans';

  @override
  String get wordSeparator => ' ';
}

/// French short messages
class _FrShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'il y a';
  @override
  String get prefixFromNow => "d'ici";
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => "moins d'une minute";

  @override
  String minutes(int minutes) => minutes == 1 ? '1 minute' : '$minutes minutes';

  @override
  String hours(int hours) => hours == 1 ? '1 heure' : '$hours heures';

  @override
  String days(int days) => days == 1 ? '1 jour' : '$days jours';

  @override
  String months(int months) => '$months mois';

  @override
  String years(int years) => years == 1 ? '1 an' : '$years ans';

  @override
  String get wordSeparator => ' ';
}
