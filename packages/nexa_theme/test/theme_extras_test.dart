import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

void main() {
  group('MyColorScheme', () {
    test('fromParts without an accent is the base scheme', () {
      expect(
        MyColorScheme.fromParts(base: MyBaseColor.stone),
        MyColorScheme.fromName('stone'),
      );
    });

    test('fromParts takes brand tokens from the accent only', () {
      final base = MyColorScheme.fromName('mauve');
      final accent = MyColorScheme.fromName('blue');
      final mixed = MyColorScheme.fromParts(
        base: MyBaseColor.mauve,
        accent: MyAccentColor.blue,
      );

      expect(mixed.primary, accent.primary);
      expect(mixed.primaryForeground, accent.primaryForeground);
      expect(mixed.chart1, accent.chart1);
      expect(mixed.background, base.background);
      expect(mixed.border, base.border);
    });

    test('fromParts follows the requested brightness', () {
      final dark = MyColorScheme.fromParts(
        base: MyBaseColor.zinc,
        accent: MyAccentColor.rose,
        brightness: Brightness.dark,
      );
      expect(dark.brightness, Brightness.dark);
      expect(
        dark.primary,
        MyColorScheme.fromName('rose', brightness: Brightness.dark).primary,
      );
    });

    test('every base and accent color has a scheme', () {
      for (final base in MyColorScheme.baseColors) {
        for (final accent in [null, ...MyColorScheme.accentColors]) {
          expect(
            () => MyColorScheme.fromParts(base: base, accent: accent),
            returnsNormally,
            reason: '${base.name} + ${accent?.name}',
          );
        }
      }
    });

    test('toColorMap round-trips through fromJson with hex strings', () {
      final scheme = MyColorScheme.fromName(
        'teal',
        brightness: Brightness.dark,
      );
      final json = <String, dynamic>{
        for (final MapEntry(:key, :value) in scheme.toColorMap().entries)
          key: value.toHex(),
        'brightness': 'dark',
      };

      final restored = MyColorScheme.fromJson(json);

      expect(restored.toColorMap(), scheme.toColorMap());
    });

    test('toJson keeps alpha, including fully transparent colors', () {
      final scheme = MyColorScheme.fromName('blue').copyWith(
        background: const Color(0x00FFFFFF),
        border: const Color(0x0A000000),
      );
      final json = scheme.toJson();
      expect(json['background'], '#00FFFFFF');
      expect(json['border'], '#0A000000');
      expect(MyColorScheme.fromJson(json), scheme);
    });

    test('fromJson names a missing or invalid color', () {
      final json = MyColorScheme.fromName('blue').toJson();
      Matcher namesToken(String token) => throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(token),
        ),
      );
      expect(
        () => MyColorScheme.fromJson({...json}..remove('ring')),
        namesToken('ring'),
      );
      expect(
        () => MyColorScheme.fromJson({...json, 'card': 'nope'}),
        namesToken('card'),
      );
    });

    test('equality and hashCode follow the tokens', () {
      final a = MyColorScheme.fromName('blue');
      final b = MyColorScheme.fromName('blue');
      final c = a.copyWith(primary: const Color(0xFF000000));

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a.toString(), startsWith('MyColorScheme(brightness: light'));
      // A copy with the same tokens equals the built-in subclass.
      expect(a.copyWith(), a);
      expect(MyColorScheme.fromJson(a.toJson()), a);
    });

    test('lerp is the start and end colors at 0 and 1', () {
      final a = MyColorScheme.fromName('red');
      final b = MyColorScheme.fromName('green');

      expect(MyColorScheme.lerp(a, b, 0).primary, a.primary);
      expect(MyColorScheme.lerp(a, b, 1).primary, b.primary);
      expect(
        MyColorScheme.lerp(a, b, .5).primary,
        Color.lerp(a.primary, b.primary, .5),
      );
    });
  });

  group('MyTypography', () {
    test('custom applies the family to every style', () {
      final typography = MyTypography.custom('Inter', package: 'my_fonts');
      for (final style in [
        typography.displayLarge,
        typography.titleMedium,
        typography.bodySmall,
        typography.labelLarge,
      ]) {
        expect(style.fontFamily, 'packages/my_fonts/Inter');
      }
    });

    test('custom without a package uses the app font', () {
      expect(MyTypography.custom('Inter').bodyMedium.fontFamily, 'Inter');
    });

    test('scale multiplies every font size', () {
      const base = MyTypography.geist();
      final scaled = base.scale(2);
      expect(scaled.bodyMedium.fontSize, base.bodyMedium.fontSize! * 2);
      expect(scaled.displayLarge.fontSize, base.displayLarge.fontSize! * 2);
    });

    test('typographies with the same styles are equal', () {
      expect(MyTypography.custom('Inter'), MyTypography.custom('Inter'));
      expect(
        MyTypography.custom('Inter').hashCode,
        MyTypography.custom('Inter').hashCode,
      );
      expect(MyTypography.custom('Inter'), isNot(MyTypography.custom('Lato')));
      // ignore: prefer_const_constructors
      expect(MyThemeData.defaults(), MyThemeData.defaults());
    });

    test('copyWith and lerp', () {
      const base = MyTypography.geist();
      final bigger = base.copyWith(
        bodyMedium: base.bodyMedium.copyWith(fontSize: 40),
      );
      expect(bigger.bodyMedium.fontSize, 40);
      expect(bigger.titleLarge, base.titleLarge);

      expect(
        MyTypography.lerp(base, bigger, 0).bodyMedium.fontSize,
        base.bodyMedium.fontSize,
      );
      expect(MyTypography.lerp(base, bigger, 1).bodyMedium.fontSize, 40);
    });
  });

  group('color extensions', () {
    test('fromHex accepts RRGGBB and AARRGGBB, with or without #', () {
      expect('#1565C0'.fromHex(), const Color(0xFF1565C0));
      expect('801565C0'.fromHex(), const Color(0x801565C0));
      expect(() => '12345'.fromHex(), throwsFormatException);
    });

    test('fromHex accepts shorthand and spaces, and rejects a stray #', () {
      expect('#fa0'.fromHex(), const Color(0xFFFFAA00));
      expect('8fa0'.fromHex(), const Color(0x88FFAA00));
      expect('  #1565C0 '.fromHex(), const Color(0xFF1565C0));
      expect(() => '15#65C0'.fromHex(), throwsFormatException);
      expect(() => '#12345g'.fromHex(), throwsFormatException);
    });

    test('toHex is the inverse of fromHex', () {
      const color = Color(0x801565C0);
      expect(color.toHex(), '#801565C0');
      expect(color.toHex(leadingHashSign: false), '801565C0');
      expect(const Color(0x00000000).toHex(), '#00000000');
      expect(color.toHex().fromHex(), color);
    });

    test('lighten and darken move HSL lightness', () {
      const color = Color(0xFF808080);
      final lightness = HSLColor.fromColor(color).lightness;
      expect(
        HSLColor.fromColor(color.lighten(.2)).lightness,
        closeTo(lightness + .2, .01),
      );
      expect(
        HSLColor.fromColor(color.darken(.2)).lightness,
        closeTo(lightness - .2, .01),
      );
      expect(HSLColor.fromColor(color.lighten(1)).lightness, 1);
    });

    test('scaleAlpha, mix and brightness helpers', () {
      expect(const Color(0xFF000000).scaleAlpha(.5).a, closeTo(.5, .01));
      expect(const Color(0x80000000).scaleAlpha(4).a, 1);
      expect(
        const Color(0xFF000000).mix(const Color(0xFFFFFFFF), .5),
        Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), .5),
      );
      expect(const Color(0xFF000000).isDark, isTrue);
      expect(const Color(0xFFFFFFFF).isLight, isTrue);
      expect(const Color(0xFFFFFFFF).perceivedBrightness, 255);
      expect(const Color(0xFF000000).perceivedBrightness, 0);
    });
  });

  group('widgets', () {
    Widget themed(Widget child, {MyThemeData? data}) => MaterialApp(
      home: MyTheme(
        data: data ?? MyThemeData(colorScheme: MyColorScheme.fromName('blue')),
        child: child,
      ),
    );

    testWidgets('context typography getters read MyTheme', (tester) async {
      const typography = MyTypography.geist();
      late BuildContext context;
      await tester.pumpWidget(
        themed(
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
          data: MyThemeData(
            colorScheme: MyColorScheme.fromName('blue'),
            typography: typography,
          ),
        ),
      );

      expect(context.textTheme, typography);
      expect(context.textTheme.displayLarge, typography.displayLarge);
      expect(context.textTheme.titleMedium, typography.titleMedium);
      expect(context.textTheme.bodySmall, typography.bodySmall);
      expect(context.textTheme.labelLarge, typography.labelLarge);
    });

    testWidgets('MyThemeAnimation animates between color schemes', (
      tester,
    ) async {
      final red = MyThemeData(colorScheme: MyColorScheme.fromName('red'));
      final green = MyThemeData(colorScheme: MyColorScheme.fromName('green'));
      late BuildContext context;
      Widget app(MyThemeData data) => MaterialApp(
        home: MyThemeAnimation(
          data: data,
          duration: const Duration(milliseconds: 200),
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pumpWidget(app(red));
      expect(MyTheme.of(context).colorScheme.primary, red.colorScheme.primary);

      await tester.pumpWidget(app(green));
      await tester.pump(const Duration(milliseconds: 100));
      final halfway = MyTheme.of(context).colorScheme.primary;
      expect(halfway, isNot(red.colorScheme.primary));
      expect(halfway, isNot(green.colorScheme.primary));

      await tester.pumpAndSettle();
      expect(
        MyTheme.of(context).colorScheme.primary,
        green.colorScheme.primary,
      );
    });

    testWidgets('MyScrollBehavior adds MyScrollbar on desktop only', (
      tester,
    ) async {
      Future<void> pumpList() => tester.pumpWidget(
        themed(
          ScrollConfiguration(
            behavior: const MyScrollBehavior(),
            child: ListView(
              children: [for (var i = 0; i < 50; i++) Text('Row $i')],
            ),
          ),
        ),
      );

      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await pumpList();
      expect(find.byType(MyScrollbar), findsOneWidget);

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await pumpList();
      expect(find.byType(MyScrollbar), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });
  });
}
