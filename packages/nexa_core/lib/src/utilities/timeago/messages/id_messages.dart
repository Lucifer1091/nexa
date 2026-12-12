part of '../timeago.dart';

/// Indonesian messages
class _IdMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => 'yang lalu';
  @override
  String get suffixFromNow => 'dari sekarang';
  @override
  String lessThanOneMinute(int seconds) => 'kurang dari semenit';

  @override
  String minutes(int minutes) => '$minutes menit';

  @override
  String hours(int hours) => '$hours jam';

  @override
  String days(int days) => '$days hari';

  @override
  String months(int months) => '$months bulan';

  @override
  String years(int years) => '$years tahun';

  @override
  String get wordSeparator => ' ';
}

/// Indonesian short Messages

class _IdShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'baru saja';
  @override
  String minutes(int minutes) => '$minutes mnt';

  @override
  String hours(int hours) => '$hours jam';

  @override
  String days(int days) => '$days hr';

  @override
  String months(int months) => '$months bln';

  @override
  String years(int years) => '$years thn';

  @override
  String get wordSeparator => ' ';
}
