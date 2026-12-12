import 'messages/time_ago_messages.dart';

part 'messages/ar_messages.dart';
part 'messages/az_messages.dart';
part 'messages/ca_messages.dart';
part 'messages/cs_messages.dart';
part 'messages/da_messages.dart';
part 'messages/de_messages.dart';
part 'messages/dv_messages.dart';
part 'messages/el_messages.dart';
part 'messages/en_messages.dart';
part 'messages/es_messages.dart';
part 'messages/fa_messages.dart';
part 'messages/fr_messages.dart';
part 'messages/he_messages.dart';
part 'messages/hi_messages.dart';
part 'messages/hu_messages.dart';
part 'messages/id_messages.dart';
part 'messages/it_messages.dart';
part 'messages/ja_messages.dart';
part 'messages/km_messages.dart';
part 'messages/ko_messages.dart';
part 'messages/ku_messages.dart';
part 'messages/nl_messages.dart';
part 'messages/pl_messages.dart';
part 'messages/pt_messages.dart';
part 'messages/ro_messages.dart';
part 'messages/ru_messages.dart';
part 'messages/sv_messages.dart';
part 'messages/ta_messages.dart';
part 'messages/th_messages.dart';
part 'messages/tr_messages.dart';
part 'messages/vi_messages.dart';
part 'messages/zh_messages.dart';

String _default = 'en';

final Map<String, MyTimeAgoMessages> _lookupMessagesMap = {
  'ar': _ArMessages(),
  'ar_short': _ArShortMessages(),
  'az': _AzMessages(),
  'az_short': _AzShortMessages(),
  'ca': _CaMessages(),
  'ca_short': _CaShortMessages(),
  'cs': _CsMessages(),
  'cs_short': _CsShortMessages(),
  'da': _DaMessages(),
  'da_short': _DaShortMessages(),
  'de': _DeMessages(),
  'de_short': _DeShortMessages(),
  'dv': _DvMessages(),
  'dv_short': _DvShortMessages(),
  'el': _ElMessages(),
  'el_short': _ElShortMessages(),
  'en': _EnMessages(),
  'en_short': _EnShortMessages(),
  'es': _EsMessages(),
  'es_short': _EsShortMessages(),
  'fa': _FaMessages(),
  'fa_short': _FaShortMessages(),
  'fr': _FrMessages(),
  'fr_short': _FrShortMessages(),
  'he': _HeMessages(),
  'he_short': _HeShortMessages(),
  'hi': _HiMessages(),
  'hi_short': _HiShortMessages(),
  'hu': _HuMessages(),
  'hu_short': _HuShortMessages(),
  'id': _IdMessages(),
  'id_short': _IdShortMessages(),
  'it': _ItMessages(),
  'it_short': _ItShortMessages(),
  'ja': _JaMessages(),
  'ja_short': _JaShortMessages(),
  'km': _KmMessages(),
  'km_short': _KmShortMessages(),
  'ko': _KoMessages(),
  'ko_short': _KoShortMessages(),
  'ku': _KuMessages(),
  'ku_short': _KuShortMessages(),
  'nl': _NlMessages(),
  'nl_short': _NlShortMessages(),
  'pl': _PlMessages(),
  'pl_short': _PlShortMessages(),
  'pt': _PtMessages(),
  'pt_short': _PtShortMessages(),
  'ro': _RoMessages(),
  'ro_short': _RoShortMessages(),
  'ru': _RuMessages(),
  'ru_short': _RuShortMessages(),
  'sv': _SvMessages(),
  'sv_short': _SvShortMessages(),
  'ta': _TaMessages(),
  'ta_short': _TaShortMessages(),
  'th': _ThMessages(),
  'th_short': _ThShortMessages(),
  'tr': _TrMessages(),
  'tr_short': _TrShortMessages(),
  'vi': _ViMessages(),
  'vi_short': _ViShortMessages(),
  'zh': _ZhMessages(),
  'zh_short': _ZhShortMessages(),
};

/// Normalises a locale code to a lookup key: lower case, `_` separators.
String _normalize(String locale) => locale.replaceAll('-', '_').toLowerCase();

/// Returns the messages for [locale].
///
/// Tries the full code (`pt_br`), then its language (`pt`), then the default
/// locale, then English. A `_short` suffix is kept at every step, so
/// `de_DE_short` finds `de_short`.
MyTimeAgoMessages _messagesFor(String? locale) {
  var code = _normalize(locale ?? _default);
  const shortSuffix = '_short';
  final isShort = code.endsWith(shortSuffix);
  if (isShort) code = code.substring(0, code.length - shortSuffix.length);
  final suffix = isShort ? shortSuffix : '';
  final language = code.split('_').first;

  return _lookupMessagesMap['$code$suffix'] ??
      _lookupMessagesMap['$language$suffix'] ??
      _lookupMessagesMap['$_default$suffix'] ??
      _lookupMessagesMap[_default] ??
      _EnMessages();
}

/// A unit for [MyTimeAgo.toUnitString].
enum MyTimeUnit {
  /// Minutes.
  minute,

  /// Hours.
  hour,

  /// Days.
  day,

  /// Weeks. Languages without week texts show the same span in days.
  week,

  /// Months.
  month,

  /// Years.
  year,
}

/// Formats dates as relative text such as "5 minutes ago" or
/// "5 minutes from now".
///
/// 32 languages are built in, each also as a `_short` variant (`en_short`).
/// Locale codes are matched loosely: `de`, `de_DE`, `de-DE` and `DE` all use
/// German. Unknown codes fall back to the default locale (see
/// [setDefaultLocale]), then English. Add or replace a language with
/// [setLocaleMessages].
abstract final class MyTimeAgo {
  /// Registers [messages] for [locale], replacing any built-in language with
  /// the same code.
  ///
  /// ```dart
  /// MyTimeAgo.setLocaleMessages('uk', MyUkrainianMessages());
  /// MyTimeAgo.format(posted, locale: 'uk-UA');
  /// ```
  static void setLocaleMessages(String locale, MyTimeAgoMessages messages) {
    _lookupMessagesMap[_normalize(locale)] = messages;
  }

  /// Sets the locale used when no `locale` is passed, or when the one passed
  /// isn't registered. Defaults to `en`.
  static void setDefaultLocale(String locale) {
    _default = _normalize(locale);
  }

  /// Returns [value] as a duration in [unit], in [locale] or the default
  /// locale.
  ///
  /// ```dart
  /// MyTimeAgo.toUnitString(3, unit: MyTimeUnit.day); // 3 days
  /// MyTimeAgo.toUnitString(1, unit: MyTimeUnit.day, locale: 'es'); // un día
  /// ```
  static String toUnitString(
    int value, {
    MyTimeUnit unit = MyTimeUnit.minute,
    String? locale,
  }) {
    final messages = _messagesFor(locale);
    return switch (unit) {
      MyTimeUnit.year => messages.years(value),
      MyTimeUnit.month => messages.months(value),
      MyTimeUnit.week => messages.weeks(value) ?? messages.days(value * 7),
      MyTimeUnit.day => messages.days(value),
      MyTimeUnit.hour => messages.hours(value),
      MyTimeUnit.minute => messages.minutes(value),
    };
  }

  /// Returns how far [date] is from [clock], in the language of [locale].
  ///
  /// Past dates read "3 hours ago" and future dates "3 hours from now".
  /// [clock] defaults to [DateTime.now] and [locale] to the default locale.
  ///
  /// Each amount is rounded, and an amount that rounds up to a whole larger
  /// unit is shown in that unit: 23 h 40 min is "a day", 364 days "a year".
  static String format(DateTime date, {String? locale, DateTime? clock}) {
    final messages = _messagesFor(locale);
    final clockTime = clock ?? DateTime.now();
    var elapsed =
        clockTime.millisecondsSinceEpoch - date.millisecondsSinceEpoch;

    final isFuture = elapsed < 0;
    final String prefix, suffix;
    if (isFuture) {
      elapsed = -elapsed;
      prefix = messages.prefixFromNow;
      suffix = messages.suffixFromNow;
    } else {
      prefix = messages.prefixAgo;
      suffix = messages.suffixAgo;
    }

    final seconds = elapsed / 1000;
    final minutes = (seconds / 60).round();
    final hours = (seconds / 3600).round();
    final days = (seconds / 86400).round();
    final months = (days / 30).round();

    final weeks = (days / 7).round();
    final future = isFuture && messages is MyTimeAgoFutureMessages
        ? messages
        : null;

    final String result;
    if (seconds.round() < 45) {
      result =
          future?.lessThanOneMinuteFromNow(seconds.round()) ??
          messages.lessThanOneMinute(seconds.round());
    } else if (minutes < 45) {
      result = future?.minutesFromNow(minutes) ?? messages.minutes(minutes);
    } else if (hours < 24) {
      result = future?.hoursFromNow(hours) ?? messages.hours(hours);
    } else if (days < 7) {
      result = future?.daysFromNow(days) ?? messages.days(days);
    } else if (days < 30) {
      // Weeks when the language has them, otherwise days.
      result =
          future?.weeksFromNow(weeks) ??
          messages.weeks(weeks) ??
          future?.daysFromNow(days) ??
          messages.days(days);
    } else if (months < 12) {
      result = future?.monthsFromNow(months) ?? messages.months(months);
    } else {
      var years = (days / 365).round();
      if (years < 1) years = 1;
      result = future?.yearsFromNow(years) ?? messages.years(years);
    }

    return [
      prefix,
      result,
      suffix,
    ].where((str) => str.isNotEmpty).join(messages.wordSeparator);
  }
}
