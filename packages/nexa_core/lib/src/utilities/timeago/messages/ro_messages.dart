part of '../timeago.dart';

/// Romanian messages
class _RoMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'acum';
  @override
  String get prefixFromNow => 'peste';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'o clipită';

  @override
  String minutes(int minutes) => _count(minutes, 'un minut', 'minute');

  @override
  String hours(int hours) => _count(hours, 'o oră', 'ore');

  @override
  String days(int days) => _count(days, 'o zi', 'zile');

  @override
  String months(int months) => _count(months, 'o lună', 'luni');

  @override
  String years(int years) => _count(years, 'un an', 'ani');

  @override
  String get wordSeparator => ' ';

  /// Romanian puts "de" between the number and the noun from 20 up
  /// ("20 de minute"), except when the last two digits are 1 to 19.
  String _count(int n, String one, String plural) {
    if (n == 1) return one;
    final rest = n % 100;
    return rest == 0 || rest >= 20 ? '$n de $plural' : '$n $plural';
  }
}

/// Romanian short messages
class _RoShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'acum';

  @override
  String minutes(int minutes) => '$minutes min';

  @override
  String hours(int hours) => '$hours ore';

  @override
  String days(int days) => '$days zile';

  @override
  String months(int months) => '$months luni';

  @override
  String years(int years) => '$years ani';

  @override
  String get wordSeparator => ' ';
}
