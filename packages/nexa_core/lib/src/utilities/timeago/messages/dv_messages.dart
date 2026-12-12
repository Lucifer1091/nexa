part of '../timeago.dart';

/// Divehi Messages
class _DvMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => 'ކުރިން';
  @override
  String get suffixFromNow => 'ފަހުން';
  @override
  String lessThanOneMinute(int seconds) => 'ހިނދުކޮޅެއް';

  @override
  String minutes(int minutes) => '$minutes މިނެޓު';

  @override
  String hours(int hours) => '$hours ގަޑިއިރު';

  @override
  String days(int days) => '$days ދުވަސް';

  @override
  String months(int months) => '$months މަސް';

  @override
  String years(int years) => '$years އަހަރު';

  @override
  String get wordSeparator => ' ';
}

/// Divehi short Messages
class _DvShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'މިހާރު';

  @override
  String minutes(int minutes) => '$minutes މިނެޓް';

  @override
  String hours(int hours) => '$hours ގ';

  @override
  String days(int days) => '$days ދުވަސް';

  @override
  String months(int months) => '$months މަސް';

  @override
  String years(int years) => '$years އަހަރު';

  @override
  String get wordSeparator => ' ';
}
