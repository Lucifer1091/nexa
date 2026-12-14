import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _size = Size(900, 1400);

const _initial = MyThemePickerValue(
  mode: ThemeMode.light,
  baseColor: MyBaseColor.neutral,
);

void main() {
  test('MyThemePickerValue copy, equality and colour scheme', () {
    expect(_initial.effectiveAccentColor, MyAccentColor.neutral);
    final red = _initial.copyWith(accentColor: MyAccentColor.red);
    expect(red.effectiveAccentColor, MyAccentColor.red);
    expect(red.copyWith(clearAccentColor: true), _initial);
    expect(red, isNot(_initial));
    expect(red.hashCode, red.copyWith().hashCode);
    expect(red.toString(), contains('MyAccentColor.red'));
    expect(
      red.colorScheme(brightness: Brightness.dark).brightness,
      Brightness.dark,
    );
    expect(MyThemePicker.explicitAccentColors, contains(MyAccentColor.red));
    expect(
      MyThemePicker.explicitAccentColors,
      isNot(contains(MyAccentColor.neutral)),
    );
  });

  testWidgets('MyThemePicker reports mode, base and accent choices', (
    tester,
  ) async {
    final events = <Object?>[];
    await pumpNavApp(
      tester,
      (_) => SingleChildScrollView(
        child: MyThemePicker(
          selectedMode: ThemeMode.system,
          selectedBaseColor: MyBaseColor.neutral,
          selectedAccentColor: MyAccentColor.red,
          onModeChanged: events.add,
          onBaseColorChanged: events.add,
          onAccentColorChanged: events.add,
          onClose: () => events.add('close'),
        ),
      ),
      size: _size,
    );
    expect(find.text('Following your device appearance.'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('my_theme_picker.base.stone')));
    await tester.pumpAndSettle();
    // Tapping the selected base does not report a change.
    await tester.tap(
      find.byKey(const ValueKey('my_theme_picker.base.neutral')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('my_theme_picker.accent.same_as_base')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('my_theme_picker.accent.blue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('my_theme_picker.accent.red')));
    await tester.pumpAndSettle();
    expect(events, [
      ThemeMode.dark,
      MyBaseColor.stone,
      null,
      MyAccentColor.blue,
    ]);
  });

  testWidgets('theme picker dialog applies the edited value', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    final result = MyThemePicker.showDialog(context: context, value: _initial);
    await tester.pumpAndSettle();
    expect(find.text('Theme'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(find.text('Using the dark theme preview.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('my_theme_picker.base.zinc')));
    await tester.tap(
      find.byKey(const ValueKey('my_theme_picker.accent.green')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('my_theme_picker.accent.same_as_base')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Apply'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(
      await result,
      const MyThemePickerValue(
        mode: ThemeMode.system,
        baseColor: MyBaseColor.zinc,
      ),
    );
  });

  testWidgets('theme picker dialog cancel returns null', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    final result = MyThemePicker.showDialog(context: context, value: _initial);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.ensureVisible(find.text('Cancel'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });

  testWidgets('MyUILayer picks the dark theme and custom builder', (
    tester,
  ) async {
    late MyColorScheme scheme;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MyUILayer(
          theme: MyColorScheme.fromName('blue'),
          darkTheme: MyColorScheme.fromName(
            'blue',
            brightness: Brightness.dark,
          ),
          themeMode: ThemeMode.dark,
          enableThemeAnimation: false,
          builder: (context, child) => Builder(
            builder: (context) {
              scheme = context.colorScheme;
              return child!;
            },
          ),
          child: child,
        ),
        home: const SizedBox(),
      ),
    );
    await tester.pump();
    expect(scheme.brightness, Brightness.dark);
  });

  testWidgets('toggling theme animation keeps the app subtree mounted', (
    tester,
  ) async {
    // The probe sits directly below MyUILayer (no GlobalKey on the way, unlike
    // MaterialApp's Navigator), as when MyUILayer wraps the whole app.
    Widget build({required bool animate, bool reduceMotion = false}) =>
        MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: reduceMotion),
              child: MyUILayer(
                theme: MyColorScheme.fromName('blue'),
                enableThemeAnimation: animate,
                child: const _StateProbe(),
              ),
            ),
          ),
        );

    await tester.pumpWidget(build(animate: true));
    await tester.pump();
    final state = tester.state(find.byType(_StateProbe));

    await tester.pumpWidget(build(animate: false));
    await tester.pump();
    expect(tester.state(find.byType(_StateProbe)), same(state));

    await tester.pumpWidget(build(animate: true, reduceMotion: true));
    await tester.pump();
    expect(tester.state(find.byType(_StateProbe)), same(state));

    await tester.pumpWidget(build(animate: true));
    await tester.pump();
    expect(tester.state(find.byType(_StateProbe)), same(state));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('MyOverlayScope.of explains a missing MyUILayer', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(MyOverlayScope.maybeOf(context), isNull);
    expect(() => MyOverlayScope.of(context), throwsFlutterError);
  });
}

class _StateProbe extends StatefulWidget {
  const _StateProbe();

  @override
  State<_StateProbe> createState() => _StateProbeState();
}

class _StateProbeState extends State<_StateProbe> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}
