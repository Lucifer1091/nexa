import 'messages/ar_messages.dart';
import 'messages/az_messages.dart';
import 'messages/ca_messages.dart';
import 'messages/cs_messages.dart';
import 'messages/da_messages.dart';
import 'messages/de_messages.dart';
import 'messages/dv_messages.dart';
import 'messages/en_messages.dart';
import 'messages/es_messages.dart';
import 'messages/fa_messages.dart';
import 'messages/fr_messages.dart';
import 'messages/gr_messages.dart';
import 'messages/he_messages.dart';
import 'messages/hi_messages.dart';
import 'messages/hu_messages.dart';
import 'messages/id_messages.dart';
import 'messages/it_messages.dart';
import 'messages/ja_messages.dart';
import 'messages/km_messages.dart';
import 'messages/ko_messages.dart';
import 'messages/ku_messages.dart';
import 'messages/lookupmessages.dart';
import 'messages/nl_messages.dart';
import 'messages/pl_messages.dart';
import 'messages/ro_messages.dart';
import 'messages/ru_messages.dart';
import 'messages/sv_messages.dart';
import 'messages/ta_messages.dart';
import 'messages/th_messages.dart';
import 'messages/tr_messages.dart';
import 'messages/vi_messages.dart';
import 'messages/zh_messages.dart';

String _default = 'en';

final Map<String, LookupMessages> _lookupMessagesMap = {
  'en': EnMessages(),
  'en_short': EnShortMessages(),
  'es': EsMessages(),
  'es_short': EsShortMessages(),
  'ar': ArMessages(),
  'ar_short': ArShortMessages(),
  'az': AzMessages(),
  'az_short': AzShortMessages(),
  'ca': CaMessages(),
  'ca_short': CaShortMessages(),
  'cs': CsMessages(),
  'cs_short': CsShortMessages(),
  'da': DaMessages(),
  'da_short': DaShortMessages(),
  'de': DeMessages(),
  'de_short': DeShortMessages(),
  'dv': DvMessages(),
  'dv_short': DvShortMessages(),
  'fa': FaMessages(),
  'fa_short': FaShortMessages(),
  'fr': FrMessages(),
  'fr_short': FrShortMessages(),
  'el': GrMessages(),
  'el_short': GrShortMessages(),
  'gr': GrMessages(),
  'gr_short': GrShortMessages(),
  'he': HeMessages(),
  'he_short': HeShortMessages(),
  'hi': HiMessages(),
  'hi_short': HiShortMessages(),
  'id': IdMessages(),
  'id_short': IdShortMessages(),
  'it': ItMessages(),
  'it_short': ItShortMessages(),
  'ja': JaMessages(),
  'ja_short': JaShortMessages(),
  'km': KmMessages(),
  'km_short': KmShortMessages(),
  'ko': KoMessages(),
  'ko_short': KoShortMessages(),
  'ku': KuMessages(),
  'ku_short': KuShortMessages(),
  'pl': PlMessages(),
  'pl_short': PlShortMessages(),
  'nl': NlMessages(),
  'nl_short': NlShortMessages(),
  'ro': RoMessages(),
  'ro_short': RoShortMessages(),
  'ru': RuMessages(),
  'ru_short': RuShortMessages(),
  'sv': SvMessages(),
  'sv_short': SvShortMessages(),
  'ta': TaMessages(),
  'ta_short': TaShortMessages(),
  'th': ThMessages(),
  'th_short': ThShortMessages(),
  'tr': TrMessages(),
  'tr_short': TrShortMessages(),
  'vi': ViMessages(),
  'vi_short': ViShortMessages(),
  'zh': ZhMessages(),
  'zh_short': ZhShortMessages(),
  'hu': HuMessages(),
  'hu_short': HuShortMessages(),
};

/// Normalises a locale code to a lookup key: lower case, `_` separators.
String _normalize(String locale) => locale.replaceAll('-', '_').toLowerCase();

/// Returns the messages for [locale].
///
/// Tries the full code (`pt_br`), then its language (`pt`), then the default
/// locale, then English. A `_short` suffix is kept at every step, so
/// `de_DE_short` finds `de_short`.
LookupMessages _messagesFor(String? locale) {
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
      EnMessages();
}

/// Formats dates as relative text such as "5 minutes ago" or
/// "5 minutes from now".
///
/// 31 languages are built in, each also as a `_short` variant (`en_short`).
/// Locale codes are matched loosely: `de`, `de_DE`, `de-DE` and `DE` all use
/// German. Unknown codes fall back to the default locale (see
/// [setDefaultLocale]), then English. Add or replace a language with
/// [setLocaleMessages].
class MyTimeAgo {
  const MyTimeAgo._();

  /// Registers [messages] for [locale], replacing any built-in language with
  /// the same code.
  ///
  /// ```dart
  /// MyTimeAgo.setLocaleMessages('pt_BR', MyPortugueseMessages());
  /// MyTimeAgo.format(posted, locale: 'pt-BR');
  /// ```
  static void setLocaleMessages(String locale, LookupMessages messages) {
    _lookupMessagesMap[_normalize(locale)] = messages;
  }

  /// Sets the locale used when no `locale` is passed, or when the one passed
  /// isn't registered. Defaults to `en`.
  static void setDefaultLocale(String locale) {
    _default = _normalize(locale);
  }

  /// Returns [value] formatted as a duration in [unit] in the given [langCode].
  ///
  /// [unit] is one of `year`, `month`, `day`, `hour` or `minute`, anything else
  /// is treated as `minute`. [langCode] defaults to the default locale.
  static String toUnitString(int value, {String? unit, String? langCode}) {
    final messages = _messagesFor(langCode);

    switch (unit) {
      case 'year':
        return messages.years(value);
      case 'month':
        return messages.months(value);
      case 'day':
        return messages.days(value);
      case 'hour':
        return messages.hours(value);
      case 'minute':
      default:
        return messages.minutes(value);
    }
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
      prefix = messages.prefixFromNow();
      suffix = messages.suffixFromNow();
    } else {
      prefix = messages.prefixAgo();
      suffix = messages.suffixAgo();
    }

    final seconds = elapsed / 1000;
    final minutes = (seconds / 60).round();
    final hours = (seconds / 3600).round();
    final days = (seconds / 86400).round();
    final months = (days / 30).round();

    final future = isFuture && messages is FutureLookupMessages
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
    } else if (days < 30) {
      result = future?.daysFromNow(days) ?? messages.days(days);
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
    ].where((str) => str.isNotEmpty).join(messages.wordSeparator());
  }
}
