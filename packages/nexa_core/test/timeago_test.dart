import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Every locale key registered in MyTimeAgo.
const _locales = [
  'en', 'es', 'ar', 'az', 'ca', 'cs', 'da', 'de', 'dv', 'fa', 'fr', //
  'he', 'hi', 'id', 'it', 'ja', 'km', 'ko', 'ku', 'pl', 'nl', 'ro', 'ru',
  'sv', 'ta', 'th', 'tr', 'vi', 'zh', 'hu', 'el', 'pt',
];

void main() {
  final clock = DateTime(2024, 3, 15, 12);
  DateTime ago(Duration d) => clock.subtract(d);

  group('MyTimeAgo.format in English', () {
    final cases = <Duration, String>{
      Duration.zero: 'a moment ago',
      const Duration(seconds: 30): 'a moment ago',
      const Duration(seconds: 60): 'a minute ago',
      const Duration(minutes: 5): '5 minutes ago',
      const Duration(minutes: 30): '30 minutes ago',
      const Duration(hours: 1): 'an hour ago',
      const Duration(hours: 3): '3 hours ago',
      const Duration(hours: 23): '23 hours ago',
      const Duration(hours: 30): 'a day ago',
      const Duration(days: 5): '5 days ago',
      const Duration(days: 20): '3 weeks ago',
      const Duration(days: 40): 'a month ago',
      const Duration(days: 200): '7 months ago',
      const Duration(days: 400): 'a year ago',
      const Duration(days: 800): '2 years ago',
      const Duration(days: 365 * 30): '30 years ago',
    };
    cases.forEach((elapsed, expected) {
      test('$elapsed -> $expected', () {
        expect(MyTimeAgo.format(ago(elapsed), clock: clock), expected);
      });
    });

    test('future dates read "from now"', () {
      expect(
        MyTimeAgo.format(clock.add(const Duration(minutes: 5)), clock: clock),
        '5 minutes from now',
      );
      expect(
        MyTimeAgo.format(clock.add(const Duration(days: 2)), clock: clock),
        '2 days from now',
      );
      // Regression: future dates used to read "a moment ago".
      expect(
        MyTimeAgo.format(clock.add(const Duration(seconds: 10)), clock: clock),
        'a moment from now',
      );
      expect(
        MyTimeAgo.format(
          clock.add(const Duration(days: 365 * 3)),
          clock: clock,
        ),
        '3 years from now',
      );
    });

    test('defaults to now when no clock is given', () {
      expect(
        MyTimeAgo.format(DateTime.now().subtract(const Duration(hours: 3))),
        '3 hours ago',
      );
    });

    test('short messages and unknown locales', () {
      expect(
        MyTimeAgo.format(
          ago(const Duration(minutes: 5)),
          clock: clock,
          locale: 'en_short',
        ),
        isNot(contains('about')),
      );
      expect(
        MyTimeAgo.format(
          ago(const Duration(minutes: 5)),
          clock: clock,
          locale: 'xx',
        ),
        '5 minutes ago',
      );
    });
  });

  test('MyTimeAgo.format in Spanish uses a prefix', () {
    expect(
      MyTimeAgo.format(
        ago(const Duration(hours: 1)),
        clock: clock,
        locale: 'es',
      ),
      'hace una hora',
    );
    expect(
      MyTimeAgo.format(
        clock.add(const Duration(minutes: 1)),
        clock: clock,
        locale: 'es',
      ),
      'dentro de un minuto',
    );
  });

  test('MyTimeAgo.toUnitString', () {
    expect(MyTimeAgo.toUnitString(3, unit: MyTimeUnit.year), '3 years');
    expect(MyTimeAgo.toUnitString(1, unit: MyTimeUnit.month), 'a month');
    expect(MyTimeAgo.toUnitString(12, unit: MyTimeUnit.day), '12 days');
    expect(MyTimeAgo.toUnitString(1, unit: MyTimeUnit.hour), 'an hour');
    expect(MyTimeAgo.toUnitString(2, unit: MyTimeUnit.minute), '2 minutes');
    expect(MyTimeAgo.toUnitString(2), '2 minutes');
    expect(
      MyTimeAgo.toUnitString(1, unit: MyTimeUnit.day, locale: 'es'),
      'un día',
    );
    expect(
      MyTimeAgo.toUnitString(1, unit: MyTimeUnit.day, locale: 'xx'),
      'a day',
    );
  });

  test("'gr' is not a locale; Greek is 'el'", () {
    expect(
      MyTimeAgo.toUnitString(1, unit: MyTimeUnit.day, locale: 'gr'),
      'a day',
    );
    expect(
      MyTimeAgo.toUnitString(1, unit: MyTimeUnit.day, locale: 'el'),
      isNot('a day'),
    );
  });

  group('every locale', () {
    const elapsed = [
      Duration(seconds: 10),
      Duration(minutes: 1),
      Duration(minutes: 5),
      Duration(hours: 1),
      Duration(hours: 5),
      Duration(days: 1),
      Duration(days: 5),
      Duration(days: 40),
      Duration(days: 200),
      Duration(days: 400),
      Duration(days: 3000),
    ];
    const units = MyTimeUnit.values;
    final values = [
      for (var i = 0; i <= 30; i++) i,
      for (var i = 100; i <= 125; i++) i,
      1000,
      1001,
      1002,
      1005,
      1011,
      1021,
    ];

    for (final base in _locales) {
      for (final locale in [base, '${base}_short']) {
        test(locale, () {
          for (final d in elapsed) {
            final past = MyTimeAgo.format(ago(d), clock: clock, locale: locale);
            final future = MyTimeAgo.format(
              clock.add(d),
              clock: clock,
              locale: locale,
            );
            expect(past.trim(), isNotEmpty, reason: '$locale $d');
            expect(future.trim(), isNotEmpty, reason: '$locale $d');
            expect(past, isNot(contains('  ')), reason: '$locale "$past"');
          }
          for (final unit in units) {
            for (final v in values) {
              expect(
                MyTimeAgo.toUnitString(v, unit: unit, locale: locale),
                isNotEmpty,
                reason: '$locale $unit $v',
              );
            }
          }
        });
      }
    }
  });

  group('custom messages', () {
    test('a MyTimeAgoMessages subclass can add or replace a language', () {
      MyTimeAgo.setLocaleMessages('xx', _Plain());
      final d = ago(const Duration(hours: 3));
      expect(
        MyTimeAgo.format(d, clock: clock, locale: 'xx'),
        'in the past: 3h',
      );
      expect(
        MyTimeAgo.format(
          ago(const Duration(days: 14)),
          clock: clock,
          locale: 'xx',
        ),
        'in the past: 14d',
        reason: 'no weeks texts, so days are shown',
      );
    });
  });

  group('weeks', () {
    test('English shows weeks from 7 to 29 days', () {
      String past(int days) =>
          MyTimeAgo.format(ago(Duration(days: days)), clock: clock);
      expect(past(6), '6 days ago');
      expect(past(7), 'a week ago');
      expect(past(10), 'a week ago');
      expect(past(11), '2 weeks ago');
      expect(past(29), '4 weeks ago');
      expect(past(30), 'a month ago');
      expect(
        MyTimeAgo.format(clock.add(const Duration(days: 14)), clock: clock),
        '2 weeks from now',
      );
      expect(
        MyTimeAgo.format(
          ago(const Duration(days: 14)),
          clock: clock,
          locale: 'en_short',
        ),
        '2 wks',
      );
    });

    test('languages without weeks keep showing days', () {
      expect(
        MyTimeAgo.format(
          ago(const Duration(days: 14)),
          clock: clock,
          locale: 'de',
        ),
        contains('14'),
      );
    });

    test('toUnitString with weeks', () {
      expect(MyTimeAgo.toUnitString(2, unit: MyTimeUnit.week), '2 weeks');
      expect(
        MyTimeAgo.toUnitString(2, unit: MyTimeUnit.week, locale: 'de'),
        MyTimeAgo.toUnitString(14, unit: MyTimeUnit.day, locale: 'de'),
      );
    });
  });

  test('Portuguese', () {
    String fmt(Duration d, {bool future = false, String locale = 'pt'}) =>
        MyTimeAgo.format(
          future ? clock.add(d) : ago(d),
          clock: clock,
          locale: locale,
        );
    expect(fmt(const Duration(seconds: 5)), 'há alguns segundos');
    expect(fmt(const Duration(minutes: 1)), 'há um minuto');
    expect(fmt(const Duration(hours: 3)), 'há 3 horas');
    expect(fmt(const Duration(days: 14)), 'há 2 semanas');
    expect(fmt(const Duration(days: 60)), 'há 2 meses');
    expect(fmt(const Duration(days: 400)), 'há um ano');
    expect(fmt(const Duration(days: 2), future: true), 'em 2 dias');
    expect(fmt(const Duration(hours: 3), locale: 'pt-BR'), 'há 3 horas');
    expect(fmt(const Duration(minutes: 5), locale: 'pt_short'), '5 min');
  });
  group('rounding', () {
    // Regression: amounts used to round up past the unit ("24 hours ago").
    final cases = <Duration, String>{
      const Duration(seconds: 44, milliseconds: 600): 'a minute ago',
      const Duration(minutes: 44, seconds: 40): 'an hour ago',
      const Duration(hours: 23, minutes: 40): 'a day ago',
      const Duration(days: 29, hours: 13): 'a month ago',
      const Duration(days: 364): 'a year ago',
    };
    cases.forEach((elapsed, expected) {
      test('$elapsed -> $expected', () {
        expect(MyTimeAgo.format(ago(elapsed), clock: clock), expected);
      });
    });
  });

  group('locale codes', () {
    String threeHours(String locale) => MyTimeAgo.format(
      ago(const Duration(hours: 3)),
      clock: clock,
      locale: locale,
    );

    test('region, separator and case are ignored', () {
      for (final code in ['de_DE', 'de-DE', 'DE', 'de_at']) {
        expect(threeHours(code), 'vor etwa 3 Stunden', reason: code);
      }
      expect(threeHours('de_DE_short'), threeHours('de_short'));
      expect(threeHours('zh_Hant'), threeHours('zh'));
    });

    test('Greek is el; gr falls back to the default', () {
      expect(threeHours('el'), '3 ώρες πριν');
      expect(threeHours('gr'), '3 hours ago');
    });
  });

  group('setLocaleMessages and setDefaultLocale', () {
    tearDown(() => MyTimeAgo.setDefaultLocale('en'));

    test('registers a language under a loosely matched code', () {
      MyTimeAgo.setLocaleMessages('xx_TEST', _Plain());
      expect(
        MyTimeAgo.format(
          ago(const Duration(hours: 2)),
          clock: clock,
          locale: 'xx-test',
        ),
        'in the past: 2h',
      );
    });

    test('the default locale is used when none or an unknown one is given', () {
      MyTimeAgo.setDefaultLocale('de');
      final date = ago(const Duration(hours: 2));
      expect(MyTimeAgo.format(date, clock: clock), 'vor etwa 2 Stunden');
      expect(
        MyTimeAgo.format(date, clock: clock, locale: 'unknown'),
        'vor etwa 2 Stunden',
      );
      expect(
        MyTimeAgo.toUnitString(2, unit: MyTimeUnit.hour),
        'etwa 2 Stunden',
      );
    });
  });

  group('translations', () {
    String past(Duration d, String locale) =>
        MyTimeAgo.format(ago(d), clock: clock, locale: locale);
    String future(Duration d, String locale) =>
        MyTimeAgo.format(clock.add(d), clock: clock, locale: locale);
    const seconds = Duration(seconds: 5);
    const oneHour = Duration(hours: 1);
    const twoHours = Duration(hours: 2);

    test('one of a unit is singular', () {
      final cases = {
        'fr': 'il y a une heure',
        'it': "un'ora fa",
        'nl': '1 uur geleden',
        'sv': 'för 1 timme sedan',
        'ro': 'acum o oră',
        'pl': 'godzinę temu',
        'el': 'μία ώρα πριν',
        'he': 'לפני שעה',
        'ta': '1 மணி நேரம் முன்னர்',
        'hi': '1 घंटा पूर्व',
      };
      cases.forEach((locale, expected) {
        expect(past(oneHour, locale), expected, reason: locale);
      });
    });

    test('plural and dual forms', () {
      expect(past(twoHours, 'he'), 'לפני שעתיים');
      expect(past(const Duration(days: 365 * 21), 'ro'), 'acum 21 de ani');
      expect(past(const Duration(days: 365 * 19), 'ro'), 'acum 19 ani');
      expect(past(const Duration(days: 31), 'zh'), '約1個月前');
    });

    test('"ago" appears once', () {
      expect(past(seconds, 'hi'), 'एक क्षण पूर्व');
      expect(past(const Duration(days: 800), 'hi'), '2 वर्ष पूर्व');
      expect(past(seconds, 'pl'), 'chwilę temu');
      expect(past(seconds, 'th'), 'เมื่อ ไม่กี่วินาที ที่แล้ว');
      expect(past(twoHours, 'ku'), '2 کاژێر لەمەوپێش');
    });

    test('future dates use the future wording', () {
      expect(future(twoHours, 'pl'), 'za 2 godziny');
      expect(future(twoHours, 'ku'), '2 کاژێر لە ئێستاوە');
      expect(future(twoHours, 'zh'), '約2小時後');
    });

    test('Czech future dates use "za" and the accusative', () {
      // Regression: these read "2 hodinami od teď".
      final cases = <Duration, String>{
        seconds: 'za chvíli',
        const Duration(minutes: 1): 'za minutu',
        const Duration(minutes: 3): 'za 3 minuty',
        const Duration(minutes: 25): 'za 25 minut',
        oneHour: 'za hodinu',
        twoHours: 'za 2 hodiny',
        const Duration(hours: 5): 'za 5 hodin',
        const Duration(days: 3): 'za 3 dny',
        const Duration(days: 22): 'za 22 dní',
        const Duration(days: 31): 'za měsíc',
        const Duration(days: 95): 'za 3 měsíce',
        const Duration(days: 400): 'za rok',
        const Duration(days: 365 * 7): 'za 7 let',
      };
      cases.forEach((d, expected) {
        expect(future(d, 'cs'), expected, reason: '$d');
      });
      // Past dates are unchanged.
      expect(past(twoHours, 'cs'), 'před 2 hodinami');
    });

    test('Czech years from 5 use lety / let', () {
      const threeYears = Duration(days: 365 * 3);
      const sevenYears = Duration(days: 365 * 7);
      expect(past(threeYears, 'cs'), 'před 3 roky');
      expect(past(sevenYears, 'cs'), 'před 7 lety');
      expect(past(threeYears, 'cs_short'), '3 roky');
      expect(past(sevenYears, 'cs_short'), '7 let');
    });

    test('Arabic past dates say "ago" once', () {
      // Regression: past had no "ago"; future read "seconds ago from now".
      expect(past(seconds, 'ar'), 'منذ ثوانٍ');
      expect(past(oneHour, 'ar'), 'منذ ساعة واحدة');
      expect(future(seconds, 'ar'), 'ثوانٍ من الآن');
    });

    test('Hungarian future uses "múlva"', () {
      // Regression: these read "2 órával mostantól".
      expect(future(seconds, 'hu'), 'egy pillanat múlva');
      expect(future(twoHours, 'hu'), '2 óra múlva');
      expect(future(const Duration(days: 365 * 5), 'hu'), '5 év múlva');
      expect(past(twoHours, 'hu'), '2 órával ezelőtt');
    });

    test('Korean and Russian less than a minute', () {
      expect(future(seconds, 'ko'), '잠시 후');
      expect(past(seconds, 'ko'), '방금 전');
      expect(past(seconds, 'ru'), 'меньше минуты назад');
      expect(future(seconds, 'ru'), 'через мгновение');
      expect(future(twoHours, 'ru'), 'через 2 часа');
    });

    test('Turkish and Danish future wording', () {
      expect(future(twoHours, 'tr'), '2 saat sonra');
      expect(future(twoHours, 'da'), 'om 2 timer');
      expect(future(seconds, 'da'), 'om et øjeblik');
    });

    test('short units are distinct and in the right language', () {
      const oneMonth = Duration(days: 31);
      const fiveYears = Duration(days: 365 * 5);
      expect(past(oneMonth, 'en_short'), '1 mo');
      expect(past(const Duration(minutes: 1), 'en_short'), '1 m');
      expect(past(oneMonth, 'es_short'), '1 mes');
      expect(past(fiveYears, 'es_short'), '~5 a');
      expect(past(oneMonth, 'hu_short'), '1 hónapja');
      expect(past(fiveYears, 'hu_short'), '5 éve');
      expect(past(oneHour, 'zh_short'), '1小时');
      expect(past(oneHour, 'fr_short'), 'il y a 1 heure');
      expect(past(const Duration(days: 400), 'fr_short'), 'il y a 1 an');
    });

    test('less than a minute', () {
      expect(past(seconds, 'vi'), 'vài giây trước');
      expect(past(seconds, 'zh'), '少於一分鐘前');
    });

    test('short messages are not in English', () {
      expect(past(twoHours, 'pl_short'), '2 godz.');
      expect(past(twoHours, 'fa_short'), '2 ساعت');
      expect(past(twoHours, 'id_short'), '2 jam');
      expect(past(seconds, 'id_short'), 'baru saja');
    });
  });
}

/// A minimal custom language for the tests.
class _Plain extends MyTimeAgoMessages {
  @override
  String get prefixAgo => 'in the past:';
  @override
  String get prefixFromNow => 'in the future:';
  @override
  String get suffixAgo => '';
  @override
  String get suffixFromNow => '';
  @override
  String lessThanOneMinute(int seconds) => 'now';
  @override
  String minutes(int minutes) => '${minutes}m';
  @override
  String hours(int hours) => '${hours}h';
  @override
  String days(int days) => '${days}d';
  @override
  String months(int months) => '${months}mo';
  @override
  String years(int years) => '${years}y';
}
