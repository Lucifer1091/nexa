part of '../timeago.dart';

/// Thai messages
class _ThMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'เมื่อ';
  @override
  String get prefixFromNow => 'ใน';
  @override
  String get suffixAgo => 'ที่แล้ว';
  @override
  String get suffixFromNow => 'จากนี้';
  @override
  String lessThanOneMinute(int seconds) => 'ไม่กี่วินาที';

  @override
  String minutes(int minutes) => '$minutes นาที';

  @override
  String hours(int hours) => '$hours ชั่วโมง';

  @override
  String days(int days) => '$days วัน';

  @override
  String months(int months) => '$months เดือน';

  @override
  String years(int years) => '$years ปี';

  @override
  String get wordSeparator => ' ';
}

/// Thai short messages
class _ThShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'เมื่อครู่';

  @override
  String minutes(int minutes) => '$minutes นาที';

  @override
  String hours(int hours) => '$hours ชม';

  @override
  String days(int days) => '$days ว';

  @override
  String months(int months) => '$months ด';

  @override
  String years(int years) => '$years ป';

  @override
  String get wordSeparator => ' ';
}
