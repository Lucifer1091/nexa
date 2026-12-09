import 'lookupmessages.dart';

/// Farsi Messages
class FaMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => 'پیش';
  @override
  String suffixFromNow() => 'بعد';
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
  String wordSeparator() => ' ';
}

/// Farsi short Messages
class FaShortMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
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
  String wordSeparator() => ' ';
}
