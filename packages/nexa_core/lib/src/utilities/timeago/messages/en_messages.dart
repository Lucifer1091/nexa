part of '../timeago.dart';

/// English messages: "5 minutes ago", "2 weeks from now".
class _EnMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => 'ago';
  @override
  String get suffixFromNow => 'from now';
  @override
  String lessThanOneMinute(int seconds) => 'a moment';
  @override
  String minutes(int minutes) => minutes == 1 ? 'a minute' : '$minutes minutes';
  @override
  String hours(int hours) => hours == 1 ? 'an hour' : '$hours hours';
  @override
  String days(int days) => days == 1 ? 'a day' : '$days days';
  @override
  String weeks(int weeks) => weeks == 1 ? 'a week' : '$weeks weeks';
  @override
  String months(int months) => months == 1 ? 'a month' : '$months months';
  @override
  String years(int years) => years == 1 ? 'a year' : '$years years';
}

/// Short English messages: "5 mins", "2 wks".
class _EnShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'now';
  @override
  String minutes(int minutes) => minutes == 1 ? '1 m' : '$minutes mins';
  @override
  String hours(int hours) => hours == 1 ? '1 h' : '$hours hrs';
  @override
  String days(int days) => days == 1 ? '1 d' : '$days days';
  @override
  String weeks(int weeks) => weeks == 1 ? '1 w' : '$weeks wks';
  @override
  String months(int months) => months == 1 ? '1 mo' : '$months mos';
  @override
  String years(int years) => years == 1 ? '1 y' : '$years yrs';
}
