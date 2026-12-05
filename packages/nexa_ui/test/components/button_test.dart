import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  group('MyButton', () {
    testWidgets('tap calls onTap, long press calls onLongPress', (
      tester,
    ) async {
      var taps = 0;
      var longPresses = 0;
      await pumpApp(
        tester,
        Center(
          child: MyButton(
            text: 'Go',
            onTap: () => taps++,
            onLongPress: () => longPresses++,
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await tester.pump();
      expect(taps, 1);
      await tester.longPress(find.text('Go'));
      await tester.pump();
      expect(longPresses, 1);
      await disposeApp(tester);
    });

    testWidgets('disabled button ignores taps', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: MyButton(text: 'Off', enabled: false, onTap: () => taps++),
        ),
      );
      await tester.tap(find.text('Off'), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      await disposeApp(tester);
    });

    testWidgets('toggling enabled switches between states', (tester) async {
      var taps = 0;
      Widget build(bool enabled) => Center(
        child: MyButton(text: 'B', enabled: enabled, onTap: () => taps++),
      );
      await pumpApp(tester, build(false));
      await tester.pumpWidget(buildTestApp(build(true)));
      await tester.pump();
      await tester.tap(find.text('B'));
      expect(taps, 1);
      await disposeApp(tester);
    });

    testWidgets('enter key activates the focused button', (tester) async {
      var taps = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpApp(
        tester,
        Center(
          child: MyButton(
            text: 'Key',
            focus: MyFocusableParams(focusNode: node),
            onTap: () => taps++,
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, 1);
      await disposeApp(tester);
    });

    testWidgets('renders every type, size, shape and icon position', (
      tester,
    ) async {
      final buttons = <Widget>[];
      for (final type in MyButtonType.values) {
        for (final size in MyButtonSize.values) {
          buttons.add(
            MyButton(text: '$type $size', type: type, size: size, onTap: () {}),
          );
        }
      }
      for (final shape in MyButtonShape.values) {
        buttons.add(
          MyButton(icon: Icons.add, shape: shape, type: MyButtonType.outline),
        );
      }
      buttons.addAll([
        MyButton(
          text: 'right',
          icon: Icons.add,
          iconPosition: MyButtonIconPosition.right,
          isFloating: true,
          onTap: () {},
        ),
        MyButton(
          text: 'expanded',
          isExpanded: true,
          gradient: const LinearGradient(colors: [Colors.red, Colors.blue]),
          onTap: () {},
        ),
        MyButton(
          text: 'styled',
          style: (states) => MyButtonStyle(
            backgroundColor: Colors.green,
            borderColor: Colors.black,
            borderWidth: 2,
            radius: BorderRadius.circular(4),
            textColor: Colors.white,
          ),
          onTap: () {},
        ),
        const MyButton(iconWidget: Icon(Icons.star), text: 'custom icon'),
        const MyButton(child: Text('child')),
        const MyButton(),
      ]);
      await pumpApp(
        tester,
        Wrap(children: buttons),
        size: const Size(1600, 3000),
        scrollable: true,
      );
      expect(find.text('child'), findsOneWidget);
      expect(find.text('custom icon'), findsOneWidget);

      // Hover a button so the hovered style is resolved.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.text('styled')));
      await tester.pump();
      await gesture.moveTo(Offset.zero);
      await tester.pump();
      await disposeApp(tester);
    });

    testWidgets('replacing an external focus node keeps working', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpApp(
        tester,
        Center(
          child: MyButton(
            text: 'F',
            focus: MyFocusableParams(focusNode: node),
          ),
        ),
      );
      await tester.pumpWidget(
        buildTestApp(const Center(child: MyButton(text: 'F'))),
      );
      await tester.pump();
      expect(find.text('F'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyFavoriteButton', () {
    testWidgets('tap toggles and reports the new value', (tester) async {
      final values = <bool>[];
      await pumpApp(
        tester,
        Center(child: MyFavoriteButton(onChanged: values.add)),
      );
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      await tester.tap(find.byType(MyFavoriteButton));
      await tester.pumpAndSettle();
      expect(values, [true]);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      await tester.tap(find.byType(MyFavoriteButton));
      await tester.pumpAndSettle();
      expect(values, [true, false]);
      await disposeApp(tester);
    });

    testWidgets('selected and disabled', (tester) async {
      final values = <bool>[];
      await pumpApp(
        tester,
        Center(
          child: Column(
            children: [
              for (final size in MyButtonSize.values)
                MyFavoriteButton(selected: true, size: size),
              MyFavoriteButton(enabled: false, onChanged: values.add),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(5));
      await tester.tap(find.byType(MyFavoriteButton).last, warnIfMissed: false);
      await tester.pump();
      expect(values, isEmpty);
      await disposeApp(tester);
    });
  });

  group('MyMultiTapDetector', () {
    testWidgets('fires after the configured number of taps', (tester) async {
      var fired = 0;
      final progress = <int>[];
      await pumpApp(
        tester,
        Center(
          child: MyMultiTapDetector(
            tapCount: 3,
            onTap: () => fired++,
            onTapProgress: progress.add,
            child: const ColoredBox(
              color: Colors.red,
              child: SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      );
      final target = find.byType(MyMultiTapDetector);
      for (var i = 0; i < 3; i++) {
        await tester.tap(target);
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(fired, 1);
      expect(progress, containsAllInOrder([1, 2, 3, 0]));

      // A single tap followed by the timeout resets progress.
      progress.clear();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(target);
      await tester.pump(const Duration(seconds: 1));
      expect(fired, 1);
      expect(progress.last, 0);
      await disposeApp(tester);
    });
  });

  group('MyNumberTicker', () {
    testWidgets('animates to the target number', (tester) async {
      await pumpApp(
        tester,
        Column(
          children: [
            MyNumberTicker(
              initialNumber: 0,
              number: 100,
              formatter: (n) => n.toInt().toString(),
            ),
            MyNumberTicker.builder(
              number: 5,
              builder: (context, n, child) => Text('b${n.toInt()}'),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('100'), findsOneWidget);
      expect(find.text('b5'), findsOneWidget);
      await disposeApp(tester);
    });
  });
}
