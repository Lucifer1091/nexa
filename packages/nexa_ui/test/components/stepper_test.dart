import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Finder get _add => find.byIcon(Icons.add);
Finder get _remove => find.byIcon(Icons.remove);

Future<void> _pump(WidgetTester tester, Widget child, {Size? size}) =>
    pumpApp(tester, child, size: size);

String _text(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets('plus and minus change the value within the bounds', (
    tester,
  ) async {
    final changes = <int>[];
    final overs = <MyStepperOverlimitType>[];
    await _pump(
      tester,
      MyStepper(
        value: 1,
        max: 4,
        step: 2,
        onChange: changes.add,
        onOverlimit: overs.add,
      ),
    );
    await tester.tap(_add);
    await tester.pump();
    expect(changes, [3]);
    expect(_text(tester), '3');

    await tester.tap(_add);
    await tester.pump();
    expect(changes, [3, 4]);
    expect(overs, [MyStepperOverlimitType.plus]);

    // At the maximum the add button is disabled.
    await tester.tap(_add);
    await tester.pump();
    expect(changes, [3, 4]);

    await tester.tap(_remove);
    await tester.pump();
    await tester.tap(_remove);
    await tester.pump();
    expect(changes, [3, 4, 2, 0]);
    await tester.tap(_remove);
    await tester.pump();
    expect(changes, [3, 4, 2, 0]);
    await disposeApp(tester);
  });

  testWidgets('going below min clamps and reports the overlimit', (
    tester,
  ) async {
    final overs = <MyStepperOverlimitType>[];
    await _pump(
      tester,
      MyStepper(value: 3, min: 2, step: 5, onOverlimit: overs.add),
    );
    await tester.tap(_remove);
    await tester.pump();
    expect(_text(tester), '2');
    expect(overs, [MyStepperOverlimitType.minus]);
    await disposeApp(tester);
  });

  testWidgets('typing clamps to the bounds when submitted', (tester) async {
    final changes = <int>[];
    final overs = <MyStepperOverlimitType>[];
    var blurred = 0;
    await _pump(
      tester,
      MyStepper(
        min: 1,
        max: 50,
        value: 5,
        onChange: changes.add,
        onOverlimit: overs.add,
        onBlur: () => blurred++,
      ),
    );
    await tester.enterText(find.byType(TextField), '12');
    await tester.pump();
    expect(changes, isEmpty);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(changes.last, 12);
    expect(_text(tester), '12');

    await tester.enterText(find.byType(TextField), '99');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(_text(tester), '50');
    expect(overs.last, MyStepperOverlimitType.plus);

    await tester.enterText(find.byType(TextField), '0');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(_text(tester), '1');
    expect(overs.last, MyStepperOverlimitType.minus);

    // Letters are rejected while typing.
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(_text(tester), '1');

    // Tapping + unfocuses the field.
    await tester.tap(_add);
    await tester.pump();
    expect(blurred, greaterThan(0));
    await disposeApp(tester);
  });

  testWidgets('typing does not clamp intermediate keystrokes', (tester) async {
    final changes = <int>[];
    final overs = <MyStepperOverlimitType>[];
    await _pump(
      tester,
      MyStepper(
        min: 10,
        value: 10,
        onChange: changes.add,
        onOverlimit: overs.add,
      ),
    );
    // Typing "5" on the way to "50" is not forced up to the minimum.
    await tester.enterText(find.byType(TextField), '5');
    await tester.pump();
    expect(_text(tester), '5');
    await tester.enterText(find.byType(TextField), '50');
    await tester.pump();
    expect(changes, isEmpty);
    expect(overs, isEmpty);

    // Losing focus applies the typed number.
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(changes, [50]);
    expect(_text(tester), '50');

    // Clearing the field restores the value without an overlimit.
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(_text(tester), '');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(_text(tester), '50');
    expect(changes, [50]);
    expect(overs, isEmpty);
    await disposeApp(tester);
  });

  testWidgets('a typed value is applied before a button step', (tester) async {
    final changes = <int>[];
    await _pump(tester, MyStepper(value: 1, onChange: changes.add));
    await tester.enterText(find.byType(TextField), '40');
    await tester.pump();
    await tester.tap(_add);
    await tester.pump();
    expect(changes, [40, 41]);
    expect(_text(tester), '41');
    await disposeApp(tester);
  });

  testWidgets('a negative minimum allows typing a minus sign', (tester) async {
    final changes = <int>[];
    final overs = <MyStepperOverlimitType>[];
    await _pump(
      tester,
      MyStepper(
        min: -10,
        max: 10,
        onChange: changes.add,
        onOverlimit: overs.add,
      ),
    );
    await tester.enterText(find.byType(TextField), '-');
    await tester.pump();
    expect(_text(tester), '-');
    await tester.enterText(find.byType(TextField), '-7');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(changes, [-7]);
    await tester.enterText(find.byType(TextField), '-70');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(_text(tester), '-10');
    expect(overs, [MyStepperOverlimitType.minus]);
    await disposeApp(tester);
  });

  testWidgets('clean event respects min and calls onChange', (tester) async {
    final changes = <int>[];
    final events = StreamController<MyStepperEventType>();
    addTearDown(events.close);
    await _pump(
      tester,
      MyStepper(
        min: 3,
        value: 8,
        eventController: events,
        onChange: changes.add,
      ),
    );
    events.add(MyStepperEventType.cleanValue);
    await tester.pump();
    expect(_text(tester), '3');
    expect(changes, [3]);
    await disposeApp(tester);
  });

  testWidgets('disabled stepper ignores taps', (tester) async {
    final changes = <int>[];
    await _pump(
      tester,
      MyStepper(value: 3, disabled: true, onChange: changes.add),
    );
    await tester.tap(_add);
    await tester.tap(_remove);
    await tester.pump();
    expect(changes, isEmpty);
    expect(_text(tester), '3');
    await disposeApp(tester);
  });

  testWidgets('controller sets the value and the clean event resets it', (
    tester,
  ) async {
    final controller = MyStepperController()..value = 1;
    final events = StreamController<MyStepperEventType>();
    addTearDown(events.close);
    await _pump(
      tester,
      MyStepper(
        controller: controller,
        eventController: events,
        theme: MyStepperTheme.filled,
      ),
    );
    expect(_text(tester), '1');
    controller.value = 20;
    await tester.pump();
    expect(_text(tester), '20');
    expect(controller.value, 20);

    events.add(MyStepperEventType.cleanValue);
    await tester.pump();
    expect(_text(tester), '0');
    expect(controller.value, 0);
    await disposeApp(tester);
    // After dispose, the controller no longer touches the old state.
    controller.value = 5;
  });

  testWidgets('themes and sizes render, long values widen the input', (
    tester,
  ) async {
    await _pump(
      tester,
      Column(
        children: [
          for (final theme in MyStepperTheme.values)
            for (final size in MyStepperSize.values)
              MyStepper(theme: theme, size: size, value: 3),
          const MyStepper(value: 123456, max: 999999, inputWidth: 60),
          const MyStepper(
            value: 5,
            disabled: true,
            theme: MyStepperTheme.filled,
          ),
          const MyStepper(
            value: 5,
            disabled: true,
            theme: MyStepperTheme.outline,
          ),
          const MyStepper(value: 5, disableInput: true),
        ],
      ),
      size: const Size(600, 1000),
    );
    expect(find.byType(MyStepper), findsNWidgets(13));
    await disposeApp(tester);
  });

  group('prop updates', () {
    testWidgets('a swapped controller is bound and the old one released', (
      tester,
    ) async {
      final first = MyStepperController()..value = 3;
      final second = MyStepperController()..value = 7;
      await _pump(tester, MyStepper(controller: first));
      expect(_text(tester), '3');

      await tester.pumpWidget(buildTestApp(MyStepper(controller: second)));
      await tester.pump();
      expect(_text(tester), '7');

      first.value = 1;
      await tester.pump();
      expect(_text(tester), '7');
      second.value = 5;
      await tester.pump();
      expect(_text(tester), '5');

      // Dropping the controller keeps the current value.
      await tester.pumpWidget(buildTestApp(const MyStepper()));
      await tester.pump();
      expect(_text(tester), '5');
      second.value = 9;
      await tester.pump();
      expect(_text(tester), '5');
      await disposeApp(tester);
    });

    testWidgets('a swapped eventController is listened to', (tester) async {
      final first = StreamController<MyStepperEventType>();
      final second = StreamController<MyStepperEventType>();
      addTearDown(second.close);
      await _pump(tester, MyStepper(value: 4, eventController: first));
      await tester.pumpWidget(
        buildTestApp(MyStepper(value: 4, eventController: second)),
      );
      await tester.pump();

      // The old stream is no longer listened to.
      expect(first.hasListener, isFalse);
      second.add(MyStepperEventType.cleanValue);
      await tester.pump();
      expect(_text(tester), '0');
      await disposeApp(tester);
    });

    testWidgets('changing min and max re-clamps the value', (tester) async {
      await _pump(tester, const MyStepper(value: 50));
      expect(_text(tester), '50');

      await tester.pumpWidget(
        buildTestApp(const MyStepper(value: 50, max: 10)),
      );
      await tester.pump();
      expect(_text(tester), '10');

      await tester.pumpWidget(
        buildTestApp(const MyStepper(value: 50, min: 20, max: 30)),
      );
      await tester.pump();
      expect(_text(tester), '20');
      await disposeApp(tester);
    });
  });
}
