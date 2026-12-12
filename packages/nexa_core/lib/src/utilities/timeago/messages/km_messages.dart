part of '../timeago.dart';

/// Cambodian messages
class _KmMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'មុននេះ';
  @override
  String get prefixFromNow => 'ក្រោយពីនេះ';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'បន្ដិច';

  @override
  String minutes(int minutes) => ' $minutes នាទី';

  @override
  String hours(int hours) => ' $hours ម៉ោង';

  @override
  String days(int days) => ' $days ថ្ងៃ';

  @override
  String months(int months) => ' $months ខែ';

  @override
  String years(int years) => ' $years ឆ្នាំ';

  @override
  String get wordSeparator => '​';
}

/// Cambodian short messages
class _KmShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'មិញ';

  @override
  String minutes(int minutes) => '$minutes ន';

  @override
  String hours(int hours) => '$hours ម';

  @override
  String days(int days) => '$days ថ';

  @override
  String months(int months) => '$months ខ';

  @override
  String years(int years) => '$years ឆ';

  @override
  String get wordSeparator => '';
}
