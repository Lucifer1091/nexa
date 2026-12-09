import 'lookupmessages.dart';

/// Indonesian messages
class IdMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => 'yang lalu';
  @override
  String suffixFromNow() => 'dari sekarang';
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
  String wordSeparator() => ' ';
}

/// Indonesian short Messages

class IdShortMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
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
  String wordSeparator() => ' ';
}
