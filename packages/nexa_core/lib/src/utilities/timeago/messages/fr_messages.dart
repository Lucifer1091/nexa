import 'lookupmessages.dart';

/// French messages
class FrMessages implements LookupMessages {
  @override
  String prefixAgo() => 'il y a';
  @override
  String prefixFromNow() => "d'ici";
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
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
  String wordSeparator() => ' ';
}

/// French short messages
class FrShortMessages implements LookupMessages {
  @override
  String prefixAgo() => 'il y a';
  @override
  String prefixFromNow() => "d'ici";
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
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
  String wordSeparator() => ' ';
}
