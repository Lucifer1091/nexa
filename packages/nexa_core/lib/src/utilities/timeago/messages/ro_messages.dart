import 'lookupmessages.dart';

/// Romanian messages
class RoMessages implements LookupMessages {
  @override
  String prefixAgo() => 'acum';
  @override
  String prefixFromNow() => 'peste';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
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
  String wordSeparator() => ' ';

  /// Romanian puts "de" between the number and the noun from 20 up
  /// ("20 de minute"), except when the last two digits are 1 to 19.
  String _count(int n, String one, String plural) {
    if (n == 1) return one;
    final rest = n % 100;
    return rest == 0 || rest >= 20 ? '$n de $plural' : '$n $plural';
  }
}

/// Romanian short messages
class RoShortMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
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
  String wordSeparator() => ' ';
}
