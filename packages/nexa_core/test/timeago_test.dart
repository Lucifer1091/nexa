import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

/// Every locale key registered in MyTimeAgo.
const _locales = [
  'en', 'es', 'ar', 'az', 'ca', 'cs', 'da', 'de', 'dv', 'fa', 'fr', 'gr', //
  'he', 'hi', 'id', 'it', 'ja', 'km', 'ko', 'ku', 'pl', 'nl', 'ro', 'ru',
  'sv', 'ta', 'th', 'tr', 'vi', 'zh', 'hu',
];

void main() {
  final clock = DateTime(2024, 3, 15, 12);
  DateTime ago(Duration d) => clock.subtract(d);

  group('MyTimeAgo.format in English', () {
    final cases = <Duration, String>{
      Duration.zero: 'a moment ago',
      const Duration(seconds: 30): 'a moment ago',
      const Duration(seconds: 60): 'a minute ago',
      const Duration(minutes: 5): 'about 5 minutes ago',
      const Duration(minutes: 30): '30 minutes ago',
      const Duration(hours: 1): 'an hour ago',
      const Duration(hours: 3): 'about 3 hours ago',
      const Duration(hours: 23): '23 hours ago',
      const Duration(hours: 30): 'a day ago',
      const Duration(days: 5): 'about 5 days ago',
      const Duration(days: 20): '20 days ago',
      const Duration(days: 40): 'a month ago',
      const Duration(days: 200): 'about 7 months ago',
      const Duration(days: 400): 'a year ago',
      const Duration(days: 800): 'about 2 years ago',
      const Duration(days: 365 * 30): '30 years ago',
    };
    cases.forEach((elapsed, expected) {
      test('$elapsed -> $expected', () {
        expect(MyTimeAgo.format(ago(elapsed), clock: clock), expected);
      });
    });

    test('future dates with allowFromNow', () {
      expect(
        MyTimeAgo.format(
          clock.add(const Duration(minutes: 5)),
          clock: clock,
          allowFromNow: true,
        ),
        'about 5 minutes from now',
      );
      expect(
        MyTimeAgo.format(
          clock.add(const Duration(days: 2)),
          clock: clock,
          allowFromNow: true,
        ),
        'about 2 days from now',
      );
    });

    test('defaults to now when no clock is given', () {
      expect(
        MyTimeAgo.format(DateTime.now().subtract(const Duration(hours: 3))),
        'about 3 hours ago',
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
        'about 5 minutes ago',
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
        allowFromNow: true,
      ),
      'dentro de un minuto',
    );
  });

  test('MyTimeAgo.toUnitString', () {
    expect(MyTimeAgo.toUnitString(3, unit: 'year'), 'about 3 years');
    expect(MyTimeAgo.toUnitString(1, unit: 'month'), 'a month');
    expect(MyTimeAgo.toUnitString(12, unit: 'day'), '12 days');
    expect(MyTimeAgo.toUnitString(1, unit: 'hour'), 'an hour');
    expect(MyTimeAgo.toUnitString(2, unit: 'minute'), 'about 2 minutes');
    expect(MyTimeAgo.toUnitString(2), 'about 2 minutes');
    expect(MyTimeAgo.toUnitString(1, unit: 'day', langCode: 'es'), 'un día');
    expect(MyTimeAgo.toUnitString(1, unit: 'day', langCode: 'xx'), 'a day');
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
    const units = ['year', 'month', 'day', 'hour', 'minute'];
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
              allowFromNow: true,
            );
            expect(past.trim(), isNotEmpty, reason: '$locale $d');
            expect(future.trim(), isNotEmpty, reason: '$locale $d');
            expect(past, isNot(contains('  ')), reason: '$locale "$past"');
          }
          for (final unit in units) {
            for (final v in values) {
              expect(
                MyTimeAgo.toUnitString(v, unit: unit, langCode: locale),
                isNotEmpty,
                reason: '$locale $unit $v',
              );
            }
          }
        });
      }
    }
  });

  test('message classes can be used directly', () {
    final LookupMessages de = DeMessages();
    expect(de.prefixAgo(), 'vor');
    expect(de.wordSeparator(), ' ');
    final LookupMessages fr = FrMessages();
    expect(fr.minutes(1), isNotEmpty);
  });
}
