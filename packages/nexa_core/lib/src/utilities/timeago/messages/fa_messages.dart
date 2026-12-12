part of '../timeago.dart';

/// Farsi Messages
class _FaMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => 'پیش';
  @override
  String get suffixFromNow => 'بعد';
  @override
  String lessThanOneMinute(int seconds) => 'چند لحظه';
  @override
  String minutes(int minutes) => '$minutes دقیقه';

  @override
  String hours(int hours) => '$hours ساعت';

  @override
  String days(int days) => '$days روز';

  @override
  String months(int months) => '$months ماه';

  @override
  String years(int years) => '$years سال';

  @override
  String get wordSeparator => ' ';
}

/// Farsi short Messages
class _FaShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'الان';
  @override
  String minutes(int minutes) => '$minutes دقیقه';

  @override
  String hours(int hours) => '$hours ساعت';

  @override
  String days(int days) => '$days روز';

  @override
  String months(int months) => '$months ماه';

  @override
  String years(int years) => '$years سال';

  @override
  String get wordSeparator => ' ';
}
