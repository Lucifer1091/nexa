part of '../timeago.dart';

/// Korean messages
class _KoMessages extends MyTimeAgoFutureMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '전';
  @override
  String get suffixFromNow => '후';
  @override
  String lessThanOneMinute(int seconds) => '방금';

  @override
  String minutes(int minutes) => '$minutes분';

  @override
  String hours(int hours) => '$hours시간';

  @override
  String days(int days) => '$days일';

  @override
  String months(int months) => '$months개월';

  @override
  String years(int years) => '$years년';

  @override
  String get wordSeparator => ' ';

  // 방금 means "just now", so it can't take 후 (later).
  @override
  String lessThanOneMinuteFromNow(int seconds) => '잠시';
  @override
  String minutesFromNow(int minutes) => this.minutes(minutes);
  @override
  String hoursFromNow(int hours) => this.hours(hours);
  @override
  String daysFromNow(int days) => this.days(days);
  @override
  String monthsFromNow(int months) => this.months(months);
  @override
  String yearsFromNow(int years) => this.years(years);
}

/// Korean short Messages
class _KoShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => '방금';
  @override
  String minutes(int minutes) {
    if (minutes == 1) {
      return '1분';
    } else if (minutes > 1 && minutes < 11) {
      return '~$minutes분';
    } else {
      return '$minutes분';
    }
  }

  @override
  String hours(int hours) {
    if (hours == 1) {
      return '1시간';
    } else if (hours > 1 && hours < 11) {
      return '~$hours시간';
    } else {
      return '$hours시간';
    }
  }

  @override
  String days(int days) {
    if (days == 1) {
      return '1일';
    } else if (days > 1 && days < 11) {
      return '~$days일';
    } else {
      return '$days일';
    }
  }

  @override
  String months(int months) {
    if (months == 1) {
      return '1개월';
    } else if (months > 1 && months < 11) {
      return '~$months개월';
    } else {
      return '$months개월';
    }
  }

  @override
  String years(int years) {
    if (years == 1) {
      return '1년';
    } else if (years > 1 && years < 11) {
      return '~$years년';
    } else {
      return '$years년';
    }
  }

  @override
  String get wordSeparator => ' ';
}
