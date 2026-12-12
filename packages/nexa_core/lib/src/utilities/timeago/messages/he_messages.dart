part of '../timeago.dart';

/// Hebrew Messages
class _HeMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'לפני';
  @override
  String get prefixFromNow => 'בעוד';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'כמה רגעים';

  @override
  String minutes(int minutes) => _count(minutes, 'דקה', 'שתי דקות', 'דקות');

  @override
  String hours(int hours) => _count(hours, 'שעה', 'שעתיים', 'שעות');

  @override
  String days(int days) => _count(days, 'יום', 'יומיים', 'ימים');

  @override
  String months(int months) => _count(months, 'חודש', 'חודשיים', 'חודשים');

  @override
  String years(int years) => _count(years, 'שנה', 'שנתיים', 'שנים');

  @override
  String get wordSeparator => ' ';
}

/// Hebrew short Messages
class _HeShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => 'בעוד';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'כעת';

  @override
  String minutes(int minutes) => _count(minutes, 'דקה', 'שתי דקות', 'דקות');

  @override
  String hours(int hours) => _count(hours, 'שעה', 'שעתיים', 'שעות');

  @override
  String days(int days) => _count(days, 'יום', 'יומיים', 'ימים');

  @override
  String months(int months) => _count(months, 'חודש', 'חודשיים', 'חודשים');

  @override
  String years(int years) => _count(years, 'שנה', 'שנתיים', 'שנים');

  @override
  String get wordSeparator => ' ';
}

/// Hebrew uses a bare noun for one ("שעה") and a dual form for two
/// ("שעתיים").
String _count(int n, String one, String two, String plural) => switch (n) {
  1 => one,
  2 => two,
  _ => '$n $plural',
};
