import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  group('MyDismissKeyboard', () {
    testWidgets('tapping outside unfocuses the text field', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      // Inside a Navigator: text fields need an Overlay for selection.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MyDismissKeyboard(
              child: Column(
                children: [
                  TextField(focusNode: focusNode),
                  const SizedBox(height: 300, width: 300),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      await tester.tapAt(const Offset(150, 400));
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);

      focusNode.requestFocus();
      await tester.pump();
      MyDismissKeyboard.hideKeyboard(tester.element(find.byType(TextField)));
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
      await disposeApp(tester);
    });

    testWidgets('navigator observer unfocuses on push and pop', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          navigatorObservers: [MyKeyboardDismissalNavigatorObserver()],
          home: Scaffold(body: TextField(focusNode: focusNode)),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      final pushed = navKey.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Text('page')),
      );
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isFalse);
      navKey.currentState!.pop();
      await tester.pumpAndSettle();
      await pushed;
    });
  });

  testWidgets('MyDoublePressBackWidget needs two back presses', (tester) async {
    final navKey = GlobalKey<NavigatorState>();
    var popped = 0;
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navKey, home: const Text('home')),
    );
    final route = navKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: MyDoublePressBackWidget(
            message: 'again',
            onWillPop: () => popped++,
            child: const Text('guarded'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('guarded'), findsOneWidget);
    expect(find.text('again'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('guarded'), findsNothing);
    expect(popped, 1);
    await route;
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('MyDoublePressBackWidget resets after the timeout', (
    tester,
  ) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navKey, home: const Text('home')),
    );
    unawaited(
      navKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) =>
              const Scaffold(body: MyDoublePressBackWidget(child: Text('g'))),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('g'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('MyLimitTextScaleWidget caps the text scale', (tester) async {
    late double scale;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: MyLimitTextScaleWidget(
          maxTextScaleFactor: 1.3,
          child: Builder(
            builder: (context) {
              scale = MediaQuery.textScalerOf(context).scale(1);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(scale, 1.3);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: MyLimitTextScaleWidget(
          child: Builder(
            builder: (context) {
              scale = MediaQuery.textScalerOf(context).scale(1);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(scale, 2);
  });

  group('hero page widget', () {
    testWidgets('MyHeroDialogRoute shows a dismissible overlay', (
      tester,
    ) async {
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(navigatorKey: navKey, home: const Text('home')),
      );
      final result = navKey.currentState!.push(
        MyHeroDialogRoute<String>(
          builder: (context) => const Center(child: Text('dialog')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('dialog'), findsOneWidget);
      // Not opaque: the page below stays visible.
      expect(find.text('home'), findsOneWidget);
      navKey.currentState!.pop('done');
      await tester.pumpAndSettle();
      expect(await result, 'done');
    });

    test('MyCustomRectTween interpolates between rects', () {
      final tween = MyCustomRectTween(
        begin: const Rect.fromLTWH(0, 0, 10, 10),
        end: const Rect.fromLTWH(100, 100, 50, 50),
      );
      expect(tween.lerp(0), const Rect.fromLTWH(0, 0, 10, 10));
      expect(tween.lerp(1), const Rect.fromLTWH(100, 100, 50, 50));
      final mid = tween.lerp(0.5);
      expect(mid.left, inExclusiveRange(0, 100));
    });
  });
}
