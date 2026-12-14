import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _surface = Size(1000, 1400);
const _red = Color(0xFFFF0000);

/// Pumps [child] as the Navigator's home route, so dialogs, popovers and
/// select menus have an Overlay (pumpApp puts the child above the
/// Navigator).
Future<void> _pumpRouted(WidgetTester tester, Widget child) =>
    pumpApp(tester, child, size: _surface);

Finder _byTypeName(String name) =>
    find.byWidgetPredicate((widget) => widget.runtimeType.toString() == name);

Finder _field(String key) => find.descendant(
  of: find.byKey(Key(key)),
  matching: find.byType(EditableText),
);

int _channel(double value) => (value * 255).round();

void main() {
  group('inline MyColorPicker', () {
    testWidgets('dragging the plane reports changing then changed', (
      tester,
    ) async {
      final changing = <Color>[];
      final changed = <Color>[];
      await _pumpRouted(
        tester,
        Center(
          child: SizedBox(
            width: 360,
            child: MyColorPicker(
              value: _red,
              presentation: MyColorPickerPresentation.inline,
              onChanging: changing.add,
              onChanged: changed.add,
            ),
          ),
        ),
      );
      final plane = _byTypeName('_ColorPlane');
      final rect = tester.getRect(plane);
      await tester.dragFrom(
        rect.center,
        Offset(rect.width / 4, rect.height / 4),
      );
      await tester.pumpAndSettle();
      expect(changing, isNotEmpty);
      expect(changed, isNotEmpty);
      expect(changed.last, changing.last);

      // A tap commits directly.
      await tester.tapAt(rect.topLeft + const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(changed.last, isNot(changing.last));
      await disposeApp(tester);
    });

    testWidgets('hue and alpha sliders change the color', (tester) async {
      final changed = <Color>[];
      await _pumpRouted(
        tester,
        Center(
          child: SizedBox(
            width: 360,
            child: MyColorPicker(
              value: _red,
              presentation: MyColorPickerPresentation.inline,
              showAlpha: true,
              onChanged: changed.add,
            ),
          ),
        ),
      );
      final hue = tester.getRect(_byTypeName('_HueSlider'));
      await tester.dragFrom(
        hue.centerLeft + const Offset(4, 0),
        Offset(hue.width / 3, 0),
      );
      await tester.pumpAndSettle();
      expect(changed, isNotEmpty);
      expect(changed.last, isNot(_red));

      final alpha = tester.getRect(_byTypeName('_AlphaSlider'));
      await tester.tapAt(alpha.center);
      await tester.pumpAndSettle();
      expect(changed.last.a, closeTo(0.5, 0.05));
      await disposeApp(tester);
    });

    testWidgets('RGB inputs update a channel', (tester) async {
      final changed = <Color>[];
      await _pumpRouted(
        tester,
        Center(
          child: SizedBox(
            width: 360,
            child: MyColorPicker(
              value: _red,
              presentation: MyColorPickerPresentation.inline,
              showAlpha: true,
              onChanged: changed.add,
            ),
          ),
        ),
      );
      await tester.enterText(_field('my-color-picker-g-input'), '128');
      await tester.pump();
      expect(_channel(changed.last.g), 128);
      await tester.enterText(_field('my-color-picker-b-input'), '64');
      await tester.pump();
      expect(_channel(changed.last.b), 64);
      await tester.enterText(_field('my-color-picker-a-input'), '51');
      await tester.pump();
      expect(_channel(changed.last.a), 51);
      await tester.enterText(_field('my-color-picker-r-input'), '10');
      await tester.pump();
      expect(_channel(changed.last.r), 10);
      await disposeApp(tester);
    });

    testWidgets('mode select switches between HSL, HSV and HEX inputs', (
      tester,
    ) async {
      final changed = <Color>[];
      await _pumpRouted(
        tester,
        Center(
          child: SizedBox(
            width: 360,
            child: MyColorPicker(
              value: _red,
              presentation: MyColorPickerPresentation.inline,
              showAlpha: true,
              onChanged: changed.add,
            ),
          ),
        ),
      );
      Future<void> selectMode(String label) async {
        await tester.tap(find.byKey(const Key('my-color-picker-mode-select')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      await selectMode('HSL');
      expect(
        find.byKey(const Key('my-color-picker-hsl-h-input')),
        findsOneWidget,
      );
      await tester.enterText(_field('my-color-picker-hsl-h-input'), '120');
      await tester.pump();
      expect(HSLColor.fromColor(changed.last).hue, closeTo(120, 1));
      await tester.enterText(_field('my-color-picker-hsl-s-input'), '50');
      await tester.enterText(_field('my-color-picker-hsl-l-input'), '40');
      await tester.enterText(_field('my-color-picker-hsl-a-input'), '50');
      await tester.pump();
      expect(changed.last.a, closeTo(0.5, 0.01));

      await selectMode('HSV');
      await tester.enterText(_field('my-color-picker-hsv-h-input'), '240');
      await tester.pump();
      expect(HSVColor.fromColor(changed.last).hue, closeTo(240, 1));
      await tester.enterText(_field('my-color-picker-hsv-s-input'), '80');
      await tester.enterText(_field('my-color-picker-hsv-v-input'), '90');
      await tester.enterText(_field('my-color-picker-hsv-a-input'), '100');
      await tester.pump();
      expect(changed.last.a, 1);

      await selectMode('HEX');
      await tester.enterText(_field('my-color-picker-hex-input'), '#8000FF00');
      await tester.pump();
      expect(changed.last, const Color(0x8000FF00));
      // Incomplete hex values are ignored.
      final count = changed.length;
      await tester.enterText(_field('my-color-picker-hex-input'), '#12');
      await tester.pump();
      expect(changed, hasLength(count));
      await disposeApp(tester);
    });

    testWidgets('history toggle shows recent colors to pick from', (
      tester,
    ) async {
      final changed = <Color>[];
      await _pumpRouted(
        tester,
        MyRecentColorsScope(
          initialColors: const [Color(0xFF3B82F6), Color(0xFF22C55E)],
          child: Center(
            child: SizedBox(
              width: 360,
              child: MyColorPicker(
                value: _red,
                presentation: MyColorPickerPresentation.inline,
                onChanged: changed.add,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('my-color-picker-history-toggle')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('my-color-picker-history-grid')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('my-color-picker-history-color-1')),
      );
      await tester.pumpAndSettle();
      expect(changed.last, const Color(0xFF22C55E));
      // Picking from the history goes back to the editor.
      expect(
        find.byKey(const Key('my-color-picker-history-grid')),
        findsNothing,
      );
      await disposeApp(tester);
    });

    testWidgets('a wide inline panel uses the compact layout', (tester) async {
      final changed = <Color>[];
      final history = MyColorHistoryController(
        initialColors: const [Color(0xFF3B82F6)],
      );
      addTearDown(history.dispose);
      await _pumpRouted(
        tester,
        MyRecentColorsScope(
          controller: history,
          child: Center(
            child: SizedBox(
              width: 600,
              child: MyColorPicker(
                value: _red,
                presentation: MyColorPickerPresentation.popover,
                showAlpha: true,
                onChanged: changed.add,
              ),
            ),
          ),
        ),
      );
      // Popover: the trigger opens a compact panel.
      await tester.tap(find.byType(MyButton).first);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('my-color-picker-history-grid')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('my-color-picker-history-color-0')),
      );
      await tester.pumpAndSettle();
      expect(changed.last, const Color(0xFF3B82F6));
      final hue = tester.getRect(_byTypeName('_HueSlider'));
      await tester.tapAt(hue.center);
      await tester.pumpAndSettle();
      final alpha = tester.getRect(_byTypeName('_AlphaSlider'));
      await tester.dragFrom(
        alpha.topCenter + const Offset(0, 4),
        Offset(0, alpha.height / 2),
      );
      await tester.pumpAndSettle();
      expect(changed.last.a, lessThan(1));
      // Committed colors are recorded in the history.
      expect(history.recentColors.first, changed.last);
      await disposeApp(tester);
    });
  });

  group('dialog MyColorPicker', () {
    testWidgets('Save reports the edited color, Cancel does not', (
      tester,
    ) async {
      final changed = <Color>[];
      await _pumpRouted(
        tester,
        Center(
          child: MyColorPicker(
            value: _red,
            presentation: MyColorPickerPresentation.dialog,
            dialogTitle: const Text('Pick a color'),
            showLabel: true,
            onChanged: changed.add,
          ),
        ),
      );
      expect(find.text('#FF0000'), findsOneWidget);
      await tester.tap(find.text('#FF0000'));
      await tester.pumpAndSettle();
      expect(find.text('Pick a color'), findsOneWidget);
      await tester.enterText(_field('my-color-picker-g-input'), '255');
      await tester.pump();
      await tester.tap(find.byKey(const Key('my-color-picker-dialog-cancel')));
      await tester.pumpAndSettle();
      expect(changed, isEmpty);

      await tester.tap(find.text('#FF0000'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('my-color-picker-g-input'), '255');
      await tester.pump();
      await tester.tap(find.byKey(const Key('my-color-picker-dialog-save')));
      await tester.pumpAndSettle();
      expect(changed, [const Color(0xFFFFFF00)]);
      expect(find.text('#FFFF00'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('history view in the dialog', (tester) async {
      final changed = <Color>[];
      await _pumpRouted(
        tester,
        MyRecentColorsScope(
          initialColors: const [Color(0xFF3B82F6)],
          child: Center(
            child: MyColorPicker(
              value: _red,
              presentation: MyColorPickerPresentation.dialog,
              onChanged: changed.add,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(MyButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Select color'), findsOneWidget);
      await tester.tap(find.byKey(const Key('my-color-picker-dialog-history')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('my-color-picker-history-color-0')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('my-color-picker-dialog-save')));
      await tester.pumpAndSettle();
      expect(changed, [const Color(0xFF3B82F6)]);
      await disposeApp(tester);
    });

    testWidgets('eye dropper without a layer reopens the dialog', (
      tester,
    ) async {
      await _pumpRouted(
        tester,
        const Center(
          child: MyColorPicker(
            value: _red,
            presentation: MyColorPickerPresentation.dialog,
          ),
        ),
      );
      await tester.tap(find.byType(MyButton).first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('my-color-picker-dialog-eye-dropper')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Select color'), findsOneWidget);
      await tester.tap(find.byKey(const Key('my-color-picker-dialog-cancel')));
      await tester.pumpAndSettle();
      expect(find.text('Select color'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('disabled trigger does not open', (tester) async {
      await _pumpRouted(
        tester,
        const Center(
          child: MyColorPicker(
            value: _red,
            enabled: false,
            presentation: MyColorPickerPresentation.dialog,
          ),
        ),
      );
      await tester.tap(find.byType(MyButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Select color'), findsNothing);
      await disposeApp(tester);
    });
  });

  testWidgets('controller drives the trigger and receives changes', (
    tester,
  ) async {
    final controller = MyColorPickerController(_red);
    addTearDown(controller.dispose);
    await _pumpRouted(
      tester,
      Center(
        child: SizedBox(
          width: 360,
          child: MyColorPicker(
            value: _red,
            controller: controller,
            presentation: MyColorPickerPresentation.inline,
          ),
        ),
      ),
    );
    expect(controller.toHex().toUpperCase(), '#FFFF0000');
    expect(controller.toHex(showAlpha: false).toUpperCase(), '#FF0000');
    controller.value = const Color(0xFF00FF00);
    await tester.pump();
    await tester.enterText(_field('my-color-picker-b-input'), '255');
    await tester.pump();
    expect(controller.value, const Color(0xFF00FFFF));
    await disposeApp(tester);
  });

  testWidgets('MyColorPickerFormField reports to the form', (tester) async {
    final formKey = GlobalKey<MyFormState>();
    Color? changed;
    await _pumpRouted(
      tester,
      MyForm(
        key: formKey,
        child: MyColorPickerFormField(
          id: 'color',
          initialValue: _red,
          presentation: MyColorPickerPresentation.dialog,
          showLabel: true,
          label: const Text('Brand color'),
          onChanged: (value) => changed = value,
          validator: (value) => value == _red ? 'Pick another color' : null,
        ),
      ),
    );
    expect(find.text('Brand color'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Pick another color'), findsOneWidget);

    await tester.tap(find.text('#FF0000'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('my-color-picker-b-input'), '255');
    await tester.pump();
    await tester.tap(find.byKey(const Key('my-color-picker-dialog-save')));
    await tester.pumpAndSettle();
    expect(changed, const Color(0xFFFF00FF));
    expect(formKey.currentState!.validate(), isTrue);
    await disposeApp(tester);
  });

  group('MyEyeDropperLayer', () {
    testWidgets('picks the color under the pointer', (tester) async {
      final history = MyColorHistoryController();
      addTearDown(history.dispose);
      late BuildContext pickerContext;
      await _pumpRouted(
        tester,
        MyEyeDropperLayer(
          previewLabelBuilder: (context, color) => const Text('preview'),
          child: Column(
            children: [
              Container(
                width: 200,
                height: 200,
                color: const Color(0xFF00FF00),
              ),
              Builder(
                builder: (context) {
                  pickerContext = context;
                  return const SizedBox(height: 10);
                },
              ),
            ],
          ),
        ),
      );

      Color? picked;
      var done = false;
      await tester.runAsync(() async {
        final future = MyEyeDropperLayer.of(pickerContext).pickColor(history);
        // Let the screenshot finish.
        await Future<void>.delayed(const Duration(milliseconds: 50));
        future.then((value) {
          picked = value;
          done = true;
        }).ignore();
      });
      await tester.pump();
      expect(
        find.byKey(const Key('my-eye-dropper-active-layer')),
        findsOneWidget,
      );

      final topLeft = tester.getTopLeft(find.byType(MyEyeDropperLayer));
      final gesture = await tester.startGesture(topLeft + const Offset(50, 50));
      await tester.pump();
      expect(find.text('preview'), findsOneWidget);
      await gesture.moveTo(topLeft + const Offset(60, 60));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      expect(done, isTrue);
      expect(picked, const Color(0xFF00FF00));
      expect(history.recentColors, [const Color(0xFF00FF00)]);
      await disposeApp(tester);
    });

    testWidgets('of() throws without a layer', (tester) async {
      late BuildContext context;
      await _pumpRouted(
        tester,
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      );
      expect(() => MyEyeDropperLayer.of(context), throwsFlutterError);
      expect(() => MyRecentColorsScope.of(context), throwsFlutterError);
      await disposeApp(tester);
    });
  });

  group('MyColorHistoryController', () {
    test('keeps the newest colors first, unique and capped', () {
      final history = MyColorHistoryController(
        initialColors: const [Color(0xFF000001), Color(0xFF000002)],
        capacity: 3,
      );
      addTearDown(history.dispose);
      var notified = 0;
      history.addListener(() => notified++);

      history
        ..add(const Color(0xFF000003))
        ..add(const Color(0xFF000001))
        ..add(const Color(0xFF000004));
      expect(history.recentColors, const [
        Color(0xFF000004),
        Color(0xFF000001),
        Color(0xFF000003),
      ]);
      expect(
        () => history.recentColors.add(const Color(0xFF000000)),
        throwsUnsupportedError,
      );

      history.setColors(const [
        Color(0xFF00000A),
        Color(0xFF00000B),
        Color(0xFF00000C),
        Color(0xFF00000D),
      ]);
      expect(history.recentColors, hasLength(3));
      history.clear();
      expect(history.recentColors, isEmpty);
      expect(notified, 5);
    });
  });

  group('regressions', () {
    Widget inline({
      required Color value,
      required ValueChanged<Color> onChanged,
      ValueChanged<Color>? onChanging,
    }) => Center(
      child: SizedBox(
        width: 360,
        child: MyColorPicker(
          value: value,
          presentation: MyColorPickerPresentation.inline,
          onChanging: onChanging,
          onChanged: onChanged,
        ),
      ),
    );

    testWidgets('dragging through black keeps the hue', (tester) async {
      const blue = Color(0xFF0000FF);
      final changed = <Color>[];
      await _pumpRouted(tester, inline(value: blue, onChanged: changed.add));
      final rect = tester.getRect(_byTypeName('_ColorPlane'));
      final gesture = await tester.startGesture(rect.center);
      await tester.pump();
      // Past the left edge (black), then back into the plane.
      await gesture.moveTo(rect.centerLeft - const Offset(20, 0));
      await tester.pump();
      await gesture.moveTo(rect.centerLeft - const Offset(10, 0));
      await tester.pump();
      await gesture.moveTo(rect.bottomRight - const Offset(5, 5));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(HSVColor.fromColor(changed.last).hue, closeTo(240, 1));
      await disposeApp(tester);
    });

    testWidgets('the hue slider works on a grey', (tester) async {
      const grey = Color(0xFF808080);
      final changed = <Color>[];
      await _pumpRouted(tester, inline(value: grey, onChanged: changed.add));
      final hue = tester.getRect(_byTypeName('_HueSlider'));
      await tester.tapAt(hue.centerLeft + Offset(hue.width / 3, 0));
      await tester.pumpAndSettle();
      // Saturating the grey on the plane now gives the chosen (green) hue.
      final plane = tester.getRect(_byTypeName('_ColorPlane'));
      await tester.tapAt(plane.bottomRight - const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(HSVColor.fromColor(changed.last).hue, closeTo(120, 2));
      await disposeApp(tester);
    });

    testWidgets('typing in an input records one history entry on commit', (
      tester,
    ) async {
      final history = MyColorHistoryController();
      addTearDown(history.dispose);
      final changed = <Color>[];
      await _pumpRouted(
        tester,
        MyRecentColorsScope(
          controller: history,
          child: inline(value: _red, onChanged: changed.add),
        ),
      );
      final field = _field('my-color-picker-g-input');
      for (final text in ['2', '25', '255']) {
        await tester.enterText(field, text);
        await tester.pump();
      }
      expect(_channel(changed.last.g), 255);
      expect(history.recentColors, isEmpty);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(history.recentColors, [changed.last]);
      await disposeApp(tester);
    });
  });
}
