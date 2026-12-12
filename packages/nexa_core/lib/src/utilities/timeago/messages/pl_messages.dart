part of '../timeago.dart';

/// Polish messgages
class _PlMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => 'za';
  @override
  String get suffixAgo => 'temu';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'chwilę';

  @override
  String minutes(int minutes) =>
      minutes == 1 ? 'minutę' : _pluralize(minutes, 'minuty', 'minut');

  @override
  String hours(int hours) =>
      hours == 1 ? 'godzinę' : _pluralize(hours, 'godziny', 'godzin');

  @override
  String days(int days) => days == 1 ? 'dzień' : '$days dni';

  @override
  String months(int months) =>
      months == 1 ? 'miesiąc' : _pluralize(months, 'miesiące', 'miesięcy');

  @override
  String years(int years) =>
      years == 1 ? 'rok' : _pluralize(years, 'lata', 'lat');
  @override
  String get wordSeparator => ' ';

  String _pluralize(int n, String form1, String form2) {
    // Rules as per https://www.gnu.org/software/gettext/manual/html_node/Plural-forms.html
    if (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 10 || n % 100 >= 20)) {
      return '$n $form1';
    }

    return '$n $form2';
  }
}

/// Polish short Messages
class _PlShortMessages extends MyTimeAgoMessages {
  @override
  String get prefixAgo => '';
  @override
  String get prefixFromNow => '';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'przed chwilą';
  @override
  String minutes(int minutes) => '$minutes min';

  @override
  String hours(int hours) => '$hours godz.';

  @override
  String days(int days) => '$days dn.';

  @override
  String months(int months) => '$months mies.';

  @override
  String years(int years) => '$years r.';

  @override
  String get wordSeparator => ' ';
}
