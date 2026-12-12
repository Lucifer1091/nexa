part of '../timeago.dart';

/// Vietnamese messages
class _ViMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => 'trước';
  @override
  String get suffixFromNow => 'nữa';
  @override
  String lessThanOneMinute(int seconds) => 'vài giây';

  @override
  String minutes(int minutes) => '$minutes phút';

  @override
  String hours(int hours) => '$hours tiếng';

  @override
  String days(int days) => '$days ngày';

  @override
  String months(int months) => '$months tháng';

  @override
  String years(int years) => '$years năm';

  @override
  String get wordSeparator => ' ';
}

/// Vietnamese short messages
class _ViShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'bây giờ';

  @override
  String minutes(int minutes) => '$minutes ph';

  @override
  String hours(int hours) => '$hours h';

  @override
  String days(int days) => '$days ngày';

  @override
  String months(int months) => '$months tháng';

  @override
  String years(int years) => '$years năm';

  @override
  String get wordSeparator => ' ';
}
