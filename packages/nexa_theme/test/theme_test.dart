import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

const _schemeNames = [
  'amber',
  'blue',
  'brown',
  'cyan',
  'emerald',
  'fuchsia',
  'gold',
  'green',
  'indigo',
  'lime',
  'mauve',
  'mist',
  'neutral',
  'olive',
  'orange',
  'pink',
  'purple',
  'red',
  'rose',
  'sky',
  'stone',
  'taupe',
  'teal',
  'violet',
  'yellow',
  'zinc',
];

void main() {
  group('MyTypography', () {
    test('Geist is served from the nexa_theme package', () {
      expect(MyTypography.fontPackage, 'nexa_theme');
      expect(MyTypography.kDefaultFontFamily, 'packages/nexa_theme/Geist');
      expect(
        MyTypography.kDefaultFontFamilyMono,
        'packages/nexa_theme/GeistMono',
      );
      expect(
        const MyTypography.geist().bodyMedium.fontFamily,
        'packages/nexa_theme/Geist',
      );
    });
  });

  group('MyColorScheme', () {
    for (final name in _schemeNames) {
      test('$name builds light and dark variants', () {
        final light = MyColorScheme.fromName(name);
        final dark = MyColorScheme.fromName(name, brightness: Brightness.dark);
        expect(light.brightness, Brightness.light);
        expect(dark.brightness, Brightness.dark);
        expect(light.background, isNot(dark.background));
      });
    }

    test('fromName is case-insensitive and rejects unknown names', () {
      expect(MyColorScheme.fromName('BLUE').brightness, Brightness.light);
      expect(() => MyColorScheme.fromName('plaid'), throwsException);
    });

    test('copyWith replaces only the given tokens', () {
      final base = MyColorScheme.fromName('blue');
      final changed = base.copyWith(primary: const Color(0xFF123456));
      expect(changed.primary, const Color(0xFF123456));
      expect(changed.background, base.background);
      expect(changed.brightness, base.brightness);
    });
  });

  group('MyThemeData', () {
    test('lerp returns the end points at t = 0 and t = 1', () {
      final a = MyThemeData(colorScheme: MyColorScheme.fromName('blue'));
      final b = MyThemeData(colorScheme: MyColorScheme.fromName('rose'));
      expect(
        MyThemeData.lerp(a, b, 0).colorScheme.primary,
        a.colorScheme.primary,
      );
      expect(
        MyThemeData.lerp(a, b, 1).colorScheme.primary,
        b.colorScheme.primary,
      );
    });

    test('toMaterialTheme keeps brightness and the Geist font', () {
      final dark = MyColorScheme.fromName('zinc', brightness: Brightness.dark);
      final material = dark.toMaterialTheme();
      expect(material.brightness, Brightness.dark);
      expect(
        material.textTheme.bodyMedium?.fontFamily,
        'packages/nexa_theme/Geist',
      );
    });
  });

  testWidgets('context.theme reads the nearest MyTheme', (tester) async {
    final data = MyThemeData(
      colorScheme: MyColorScheme.fromName('teal', brightness: Brightness.dark),
    );
    late MyThemeData seen;
    late MyTranslations strings;

    await tester.pumpWidget(
      MyTheme(
        data: data,
        child: Builder(
          builder: (context) {
            seen = context.theme;
            strings = MyTranslations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(seen, data);
    expect(seen.brightness, Brightness.dark);
    expect(strings.retry, 'Retry');
  });
}
