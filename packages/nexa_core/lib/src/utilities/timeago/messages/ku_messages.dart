part of '../timeago.dart';

/// Kurdish messages
class _KuMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => 'لەمەوپێش';
  @override
  String get suffixFromNow => 'لە ئێستاوە';
  @override
  String lessThanOneMinute(int seconds) => 'چەند چرکەیەک';

  @override
  String minutes(int minutes) {
    if (minutes == 1) {
      return 'خولەکێک';
    }
    return '$minutes خولەک';
  }

  @override
  String hours(int hours) {
    if (hours == 1) {
      return 'کاژێرێک';
    }
    return '$hours کاژێر';
  }

  @override
  String days(int days) {
    if (days == 1) {
      return 'ڕۆژێک';
    }
    return '$days ڕۆژ';
  }

  @override
  String months(int months) {
    if (months == 1) {
      return 'مانگێک';
    }
    return '$months مانگ';
  }

  @override
  String years(int years) {
    if (years == 1) {
      return 'ساڵێک';
    }
    return '$years ساڵ';
  }

  @override
  String get wordSeparator => ' ';
}

/// Kurdish short messages
class _KuShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'ئێستا';

  @override
  String minutes(int minutes) => 'خولەک $minutes';

  @override
  String hours(int hours) => 'کاژێر $hours';

  @override
  String days(int days) => 'رۆژ $days';

  @override
  String months(int months) => 'مانگ $months';

  @override
  String years(int years) => 'ساڵ $years';

  @override
  String get wordSeparator => ' ';
}
