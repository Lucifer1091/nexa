import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _icons = <String, MyLoaderIcon>{
  'circle': MyLoaderIcon.circle,
  'dots': MyLoaderIcon.dots,
  'spin': MyLoaderIcon.spin,
  'triangle': MyLoaderIcon.triangle,
  'square': MyLoaderIcon.square,
  'line': MyLoaderIcon.line,
  'cardio': MyLoaderIcon.cardio,
  'clock': MyLoaderIcon.clock,
  'activity': MyLoaderIcon.activity,
  'wobble': MyLoaderIcon.wobble,
  'text': MyLoaderIcon.text,
  'trefoil': MyLoaderIcon.trefoil,
};

void main() {
  for (final entry in _icons.entries) {
    testWidgets('MyLoader ${entry.key} animates and disposes', (tester) async {
      await pumpApp(
        tester,
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final size in MyLoaderSize.values)
                MyLoader(icon: entry.value, size: size),
            ],
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      expect(find.byType(MyLoader), findsNWidgets(MyLoaderSize.values.length));
      await disposeApp(tester);
    });
  }

  testWidgets('MyLoader with text, axis, refresh widget and options', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final size in MyLoaderSize.values)
              MyLoader(text: 'Loading $size', size: size),
            const MyLoader(
              text: 'Row',
              axis: Axis.horizontal,
              gap: 4,
              textColor: Colors.red,
              refreshWidget: Text('retry'),
            ),
            const MyLoader(
              icon: MyCircleLoader(size: 20),
              options: MyLoaderOptions(color: Colors.blue, strokeWidth: 3),
            ),
            const MyLoader(
              icon: MyLineLoader(height: 4, borderRadius: BorderRadius.zero),
              options: MyLoaderOptions(
                color: Colors.green,
                backgroundColor: Colors.grey,
                duration: Duration(milliseconds: 500),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Row'), findsOneWidget);
    expect(find.text('retry'), findsOneWidget);
    await disposeApp(tester);
  });

  test('MyLoaderOptions copyWith and merge', () {
    const base = MyLoaderOptions(color: Colors.red, strokeWidth: 2);
    final copy = base.copyWith(size: MyLoaderSize.large);
    expect(copy.color, Colors.red);
    expect(copy.size, MyLoaderSize.large);
    final merged = base.merge(
      const MyLoaderOptions(color: Colors.blue, strokeCap: StrokeCap.round),
    );
    expect(merged.color, Colors.blue);
    expect(merged.strokeWidth, 2);
    expect(merged.strokeCap, StrokeCap.round);
    expect(base.merge(null).color, Colors.red);
    expect(MyLoaderSize.large.value, 48);
  });

  testWidgets('MyLoadingOverlay show and dismiss', (tester) async {
    final context = await pumpNavContext(tester);
    final controller = MyOverlayScope.of(context).loading;
    MyLoadingOverlay.show(context, text: 'Please wait');
    await tester.pump();
    expect(controller.isShowing, isTrue);
    expect(find.text('Please wait'), findsOneWidget);

    // A second show while visible is ignored.
    MyLoadingOverlay.show(context, text: 'Again');
    await tester.pump();
    expect(find.text('Again'), findsNothing);

    MyLoadingOverlay.dismiss(context);
    await tester.pump();
    expect(controller.isShowing, isFalse);
    expect(find.text('Please wait'), findsNothing);
  });

  testWidgets('MyLoadingOverlay default text and custom child', (tester) async {
    final context = await pumpNavContext(tester);
    MyLoadingOverlay.show(
      context,
      icon: MyLoaderIcon.text,
      blurBackground: false,
      axis: Axis.horizontal,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(MyLoader), findsOneWidget);
    MyLoadingOverlay.dismiss(context);
    await tester.pump();

    MyLoadingOverlay.show(context, child: const Text('custom'));
    await tester.pump();
    expect(find.text('custom'), findsOneWidget);
    MyLoadingOverlay.dismiss(context);
    await tester.pump();
  });

  testWidgets('MyLoadingOverlay.async shows while the future runs', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    final completer = Completer<int>();
    final result = MyLoadingOverlay.async<int>(
      context,
      text: 'Working',
      future: () => completer.future,
    );
    await tester.pump();
    expect(find.text('Working'), findsOneWidget);
    completer.complete(42);
    expect(await result, 42);
    await tester.pump();
    expect(find.text('Working'), findsNothing);

    // enabled: false never shows the overlay.
    final quiet = MyLoadingOverlay.async<int>(
      context,
      enabled: false,
      text: 'Hidden',
      future: () async => 1,
    );
    await tester.pump();
    expect(find.text('Hidden'), findsNothing);
    expect(await quiet, 1);
  });

  testWidgets('overlapping MyLoadingOverlay.async calls share the overlay', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    final controller = MyOverlayScope.of(context).loading;
    final first = Completer<int>();
    final second = Completer<int>();
    final a = MyLoadingOverlay.async<int>(
      context,
      text: 'Busy',
      future: () => first.future,
    );
    final b = MyLoadingOverlay.async<int>(
      context,
      text: 'Busy',
      future: () => second.future,
    );
    await tester.pump();
    first.complete(1);
    expect(await a, 1);
    await tester.pump();
    // The second call is still running, so the overlay stays.
    expect(controller.isShowing, isTrue);
    expect(find.text('Busy'), findsOneWidget);
    second.complete(2);
    expect(await b, 2);
    await tester.pump();
    expect(controller.isShowing, isFalse);
  });

  testWidgets('dismiss() forces the overlay away during async calls', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    final controller = MyOverlayScope.of(context).loading;
    final first = Completer<int>();
    final a = MyLoadingOverlay.async<int>(
      context,
      text: 'Busy',
      future: () => first.future,
    );
    await tester.pump();
    MyLoadingOverlay.dismiss(context);
    await tester.pump();
    expect(controller.isShowing, isFalse);

    // A call started after the forced dismiss keeps its overlay when the
    // earlier call finishes.
    final second = Completer<int>();
    final b = MyLoadingOverlay.async<int>(
      context,
      text: 'Again',
      future: () => second.future,
    );
    await tester.pump();
    first.complete(1);
    await a;
    await tester.pump();
    expect(find.text('Again'), findsOneWidget);
    second.complete(2);
    await b;
    await tester.pump();
    expect(controller.isShowing, isFalse);
  });

  testWidgets('a shown overlay outlives async calls until dismissed', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    final controller = MyOverlayScope.of(context).loading;
    MyLoadingOverlay.show(context, text: 'Manual');
    await MyLoadingOverlay.async<int>(context, future: () async => 1);
    await tester.pump();
    expect(controller.isShowing, isTrue);
    MyLoadingOverlay.dismiss(context);
    await tester.pump();
    expect(controller.isShowing, isFalse);
  });

  testWidgets('MyLoadingOverlay.async dismisses when the future fails', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    final completer = Completer<int>();
    final result = MyLoadingOverlay.async<int>(
      context,
      text: 'Failing',
      future: () => completer.future,
    );
    await tester.pump();
    completer.completeError(StateError('boom'));
    await expectLater(result, throwsStateError);
    await tester.pump();
    expect(find.text('Failing'), findsNothing);
  });

  testWidgets('an overlay still showing is removed when the app unmounts', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    MyLoadingOverlay.show(context, text: 'Left open');
    await tester.pump();
    await disposeApp(tester);
  });

  testWidgets('a disposed controller ignores show', (tester) async {
    final context = await pumpNavContext(tester);
    final controller = MyLoadingController()..dispose();
    controller.show(context, text: 'never');
    await tester.pump();
    expect(find.text('never'), findsNothing);
    controller.dispose();
  });
}
