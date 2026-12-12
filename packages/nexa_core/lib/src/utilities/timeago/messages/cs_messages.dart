part of '../timeago.dart';

/// Czech Messages
class _CsMessages extends MyTimeAgoFutureMessages {
  @override
  String get prefixAgo => 'před';
  @override
  String get prefixFromNow => 'za';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'chvílí';
  @override
  String minutes(int minutes) {
    if (minutes == 1) {
      return '1 minutou';
    } else if (minutes > 1 && minutes < 5) {
      return '$minutes minutami';
    }
    return '$minutes minutami';
  }

  @override
  String hours(int hours) {
    if (hours == 1) {
      return '1 hodinou';
    } else if (hours > 1 && hours < 5) {
      return '$hours hodinami';
    }
    return '$hours hodinami';
  }

  @override
  String days(int days) {
    if (days == 1) {
      return '1 dnem';
    } else if (days > 1 && days < 5) {
      return '$days dny';
    }
    return '$days dny';
  }

  @override
  String months(int months) {
    if (months == 1) {
      return '1 měsícem';
    } else if (months > 1 && months < 5) {
      return '$months měsíci';
    }
    return '$months měsíci';
  }

  @override
  String years(int years) {
    if (years == 1) {
      return '1 rokem';
    } else if (years > 1 && years < 5) {
      return '$years roky';
    }
    return '$years lety';
  }

  @override
  String get wordSeparator => ' ';

  // Future dates take the accusative after "za": "za 2 hodiny", "za 5 hodin".
  @override
  String lessThanOneMinuteFromNow(int seconds) => 'chvíli';
  @override
  String minutesFromNow(int minutes) =>
      _count(minutes, 'minutu', 'minuty', 'minut');
  @override
  String hoursFromNow(int hours) => _count(hours, 'hodinu', 'hodiny', 'hodin');
  @override
  String daysFromNow(int days) => _count(days, 'den', 'dny', 'dní');
  @override
  String monthsFromNow(int months) =>
      _count(months, 'měsíc', 'měsíce', 'měsíců');
  @override
  String yearsFromNow(int years) => _count(years, 'rok', 'roky', 'let');

  /// Czech uses one form for 1, another for 2 to 4, and a third from 5.
  String _count(int n, String one, String few, String many) {
    if (n == 1) return one;
    if (n >= 2 && n <= 4) return '$n $few';
    return '$n $many';
  }
}

/// Czech short Messages
class _CsShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'teď';
  @override
  String minutes(int minutes) {
    if (minutes == 1) {
      return '1 min';
    } else if (minutes > 1 && minutes < 5) {
      return '$minutes min';
    }
    return '$minutes min';
  }

  @override
  String hours(int hours) {
    if (hours == 1) {
      return '1 h';
    } else if (hours > 1 && hours < 5) {
      return '$hours h';
    }
    return '$hours h';
  }

  @override
  String days(int days) {
    if (days == 1) {
      return '1 den';
    } else if (days > 1 && days < 5) {
      return '$days dny';
    }
    return '$days dní';
  }

  @override
  String months(int months) {
    if (months == 1) {
      return '1 měsíc';
    } else if (months > 1 && months < 5) {
      return '$months měsíce';
    }
    return '$months měsíců';
  }

  @override
  String years(int years) {
    if (years == 1) {
      return '1 rok';
    } else if (years > 1 && years < 5) {
      return '$years roky';
    }
    return '$years let';
  }

  @override
  String get wordSeparator => ' ';
}
