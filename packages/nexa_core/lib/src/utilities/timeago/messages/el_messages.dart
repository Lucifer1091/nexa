part of '../timeago.dart';

/// Greek messages
class _ElMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => 'πριν';
  @override
  String get suffixFromNow => 'από τώρα';
  @override
  String lessThanOneMinute(int seconds) => 'μια στιγμή';

  @override
  String minutes(int minutes) => minutes == 1 ? 'ένα λεπτό' : '$minutes λεπτά';

  @override
  String hours(int hours) => hours == 1 ? 'μία ώρα' : '$hours ώρες';

  @override
  String days(int days) => days == 1 ? 'μία μέρα' : '$days μέρες';

  @override
  String months(int months) => months == 1 ? 'έναν μήνα' : '$months μήνες';

  @override
  String years(int years) => years == 1 ? 'έναν χρόνο' : '$years χρόνια';

  @override
  String get wordSeparator => ' ';
}

/// Greek short messages
class _ElShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'τώρα';

  @override
  String minutes(int minutes) => '$minutes λπτ';

  @override
  String hours(int hours) => hours == 1 ? 'μία ώρα' : '$hours ώρες';

  @override
  String days(int days) => '$days μρς';

  @override
  String months(int months) => '$months μνς';

  @override
  String years(int years) => '$years χρ';

  @override
  String get wordSeparator => ' ';
}
