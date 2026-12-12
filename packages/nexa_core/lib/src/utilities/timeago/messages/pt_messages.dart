part of '../timeago.dart';

/// Portuguese messages: "há 5 minutos", "em 2 semanas".
class _PtMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'há';
  @override
  String get prefixFromNow => 'em';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'alguns segundos';
  @override
  String minutes(int minutes) =>
      minutes == 1 ? 'um minuto' : '$minutes minutos';
  @override
  String hours(int hours) => hours == 1 ? 'uma hora' : '$hours horas';
  @override
  String days(int days) => days == 1 ? 'um dia' : '$days dias';
  @override
  String weeks(int weeks) => weeks == 1 ? 'uma semana' : '$weeks semanas';
  @override
  String months(int months) => months == 1 ? 'um mês' : '$months meses';
  @override
  String years(int years) => years == 1 ? 'um ano' : '$years anos';
}

/// Short Portuguese messages: "5 min", "2 sem".
class _PtShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'agora';
  @override
  String minutes(int minutes) => '$minutes min';
  @override
  String hours(int hours) => '$hours h';
  @override
  String days(int days) => '$days d';
  @override
  String weeks(int weeks) => '$weeks sem';
  @override
  String months(int months) => '$months mês';
  @override
  String years(int years) => '$years a';
}
