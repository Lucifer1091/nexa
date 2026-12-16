import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:nexa_ui/src/widgets/components/toast/views/toast_slider.dart';
import 'package:nexa_ui/src/widgets/components/toast/widgets/toast_container_widget.dart';

import '../support/pump.dart';

/// Default toasts slide in for 500ms and stay for 3s.
const _lifetime = Duration(seconds: 5);

Future<void> _runOut(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

void main() {
  group('toast stack performance', _toastPerformanceTests);

  testWidgets('MyToast.simple shows and auto-dismisses', (tester) async {
    final context = await pumpNavContext(tester);
    MyToast.simple(context: context, title: 'Saved', subtitle: 'All good');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('All good'), findsOneWidget);

    await _runOut(tester);
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('typed toasts show their icon and disappear', (tester) async {
    final context = await pumpNavContext(tester, size: const Size(800, 1200));
    MyToast.success(context: context, title: 'success');
    MyToast.info(
      context: context,
      title: 'info',
      toastAlignment: Alignment.bottomCenter,
    );
    MyToast.warning(
      context: context,
      title: 'warning',
      toastAlignment: Alignment.centerLeft,
    );
    MyToast.error(
      context: context,
      title: 'error',
      toastAlignment: Alignment.centerRight,
      action: const Text('undo'),
      duration: const Duration(seconds: 1),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    for (final text in ['success', 'info', 'warning', 'error', 'undo']) {
      expect(find.text(text), findsOneWidget);
    }
    await _runOut(tester);
    expect(find.text('success'), findsNothing);
  });

  testWidgets('stacked toasts in one corner all show', (tester) async {
    final context = await pumpNavContext(tester);
    for (var i = 0; i < 4; i++) {
      MyToast.simple(
        context: context,
        title: 'toast $i',
        toastAlignment: Alignment.topRight,
      );
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('toast '), findsNWidgets(4));
    await _runOut(tester);
    expect(find.textContaining('toast '), findsNothing);
  });

  testWidgets('MyToast.show taps, closes and reports disposal', (tester) async {
    final context = await pumpNavContext(tester);
    var taps = 0;
    var disposed = 0;
    final controller = MyToast.show(
      context: context,
      title: const Text('tap me'),
      leading: const Icon(Icons.star),
      trailing: const Text('trail'),
      toastSetting: const MySlidingToastSetting(disableMultiTapping: true),
      toastStyle: const MyToastStyle(
        backgroundColor: Colors.white,
        glassBlur: 4,
        backgroundColorOpacity: .5,
        border: Border.fromBorderSide(BorderSide()),
        expandedTitle: false,
      ),
      onTapped: () => taps++,
      onDisposed: () => disposed++,
    );
    expect(controller.id, isNotEmpty);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('tap me'));
    await tester.tap(find.text('tap me'));
    expect(taps, 1, reason: 'disableMultiTapping ignores the second tap');

    controller.close();
    await tester.pump();
    expect(find.text('tap me'), findsNothing);
    expect(disposed, 1);
  });

  testWidgets('a long press pauses the countdown', (tester) async {
    final context = await pumpNavContext(tester);
    MyToast.show(
      context: context,
      title: const Text('hold'),
      toastSetting: const MySlidingToastSetting(
        displayDuration: Duration(seconds: 1),
        animationDuration: Duration(milliseconds: 100),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('hold')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('hold'), findsOneWidget, reason: 'paused while held');
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('hold'), findsNothing);
  });

  testWidgets('swiping a dismissible toast closes it', (tester) async {
    final context = await pumpNavContext(tester);
    var disposed = 0;
    MyToast.show(
      context: context,
      title: const Text('swipe'),
      toastSetting: const MySlidingToastSetting(
        toastAlignment: Alignment.bottomCenter,
        toastStartPosition: MyToastPosition.bottom,
      ),
      onDisposed: () => disposed++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.fling(find.text('swipe'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text('swipe'), findsNothing);
    expect(disposed, 1);
  });

  testWidgets('hover expands the stack and pauses the timer', (tester) async {
    final context = await pumpNavContext(tester);
    MyToast.init(
      context: context,
      setting: const MySlidingToastSetting(
        expandOnHover: true,
        pauseOnHover: true,
        dismissible: false,
        showReverseAnimation: false,
        toastAlignment: Alignment.topCenter,
        toastStartPosition: MyToastPosition.top,
      ),
      style: const MyToastStyle(progressBarColor: Colors.red),
    );
    MyToast.simple(context: context, title: 'first');
    MyToast.simple(context: context, title: 'second');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('second')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('second'), findsOneWidget, reason: 'paused on hover');

    await mouse.moveTo(const Offset(1, 599));
    await tester.pump();
    await _runOut(tester);
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsNothing);
  });

  testWidgets('closeAll removes every toast of the app', (tester) async {
    final context = await pumpNavContext(tester);
    MyToast.simple(context: context, title: 'one');
    MyToast.simple(context: context, title: 'two');
    await tester.pump();
    MyToast.closeAll(context);
    await tester.pump();
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsNothing);
  });

  testWidgets('toasts still open when the app unmounts are cleaned up', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    MyToast.simple(context: context, title: 'left open');
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(_lifetime);
  });

  testWidgets('without a context or overlay no toast is shown', (tester) async {
    final controller = MyToast.show(title: const Text('nowhere'));
    expect(controller.id, isEmpty);
    controller.close();
    expect(controller.toString(), contains('MyToastHandle'));
  });

  testWidgets('a toast shown on an explicit overlay state', (tester) async {
    final context = await pumpNavContext(tester);
    final overlay = Overlay.of(context);
    final controller = MyToast.show(
      overlayState: overlay,
      title: const Text('explicit'),
    );
    await tester.pump();
    expect(find.text('explicit'), findsOneWidget);
    controller.close();
    await tester.pump();
  });

  testWidgets('toasts of a torn-down overlay release their entries', (
    tester,
  ) async {
    var context = await pumpNavContext(tester);
    final oldOverlay = Overlay.of(context, rootOverlay: true);
    var disposed = 0;
    // An explicit overlayState bypasses MyOverlayScope, so no
    // MyToastController owns these toasts.
    for (final alignment in [Alignment.topCenter, Alignment.topCenter]) {
      MyToast.show(
        overlayState: oldOverlay,
        title: const Text('orphan'),
        toastSetting: MySlidingToastSetting(toastAlignment: alignment),
        onDisposed: () => disposed++,
      );
    }
    await tester.pump();
    expect(MyToast.debugActiveToastCount(oldOverlay), 2);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(MyToast.debugActiveToastCount(oldOverlay), 0);
    expect(disposed, 2);

    context = await pumpNavContext(tester);
    final newOverlay = Overlay.of(context, rootOverlay: true);
    MyToast.show(overlayState: newOverlay, title: const Text('fresh'));
    await tester.pump();
    expect(MyToast.debugActiveToastCount(newOverlay), 1);
    final slider = tester.widget<ToastSlider>(find.byType(ToastSlider));
    expect(slider.stackOffsetY, 0, reason: 'no stale toast stacks under it');
    expect(slider.stackScale, 1);

    await _runOut(tester);
    expect(MyToast.debugActiveToastCount(newOverlay), 0);
  });

  testWidgets('bottom toasts sit above the keyboard', (tester) async {
    Future<double> toastBottom({required double keyboard}) async {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.resetViewInsets);
      final context = await pumpNavContext(tester, size: const Size(800, 600));
      final controller = MyToast.show(
        context: context,
        title: const Text('above keys'),
        toastSetting: const MySlidingToastSetting(
          toastAlignment: Alignment.bottomCenter,
          toastStartPosition: MyToastPosition.bottom,
          padding: EdgeInsets.zero,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final double bottom = tester
          .getBottomLeft(find.byType(ToastContainerWidget))
          .dy;
      controller.close();
      await disposeApp(tester);
      return bottom;
    }

    final double withoutKeyboard = await toastBottom(keyboard: 0);
    final double withKeyboard = await toastBottom(keyboard: 250);
    expect(withoutKeyboard, closeTo(600, 1));
    expect(withKeyboard, closeTo(350, 1));

    // Top toasts ignore the keyboard.
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    final context = await pumpNavContext(tester, size: const Size(800, 600));
    MyToast.show(
      context: context,
      title: const Text('top'),
      toastSetting: const MySlidingToastSetting(
        toastAlignment: Alignment.topCenter,
        toastStartPosition: MyToastPosition.top,
        padding: EdgeInsets.zero,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.getTopLeft(find.byType(ToastContainerWidget)).dy, 0);
    await _runOut(tester);
  });

  test('settings and styles copy', () {
    const setting = MySlidingToastSetting();
    final copy = setting.copyWith(
      maxWidth: 300,
      maxHeight: 100,
      curve: Curves.linear,
      animationDuration: const Duration(milliseconds: 100),
      displayDuration: const Duration(seconds: 1),
      showReverseAnimation: false,
      showProgressBar: false,
      progressBarHeight: 1,
      disableMultiTapping: true,
      pauseOnHover: true,
      dismissible: false,
      expandOnHover: true,
      toastStartPosition: MyToastPosition.start,
      toastAlignment: Alignment.centerLeft,
      padding: EdgeInsets.zero,
    );
    expect(copy.maxWidth, 300);
    expect(copy.toastStartPosition, MyToastPosition.start);
    const style = MyToastStyle();
    final styled = style.copyWith(
      padding: EdgeInsets.zero,
      titleLeadingGap: 1,
      titleTrailingGap: 1,
      backgroundColor: Colors.red,
      gradient: const LinearGradient(colors: [Colors.red, Colors.blue]),
      glassBlur: 2,
      backgroundColorOpacity: .4,
      boxShadow: const [],
      borderRadius: BorderRadius.zero,
      border: const Border(),
      progressBarColor: Colors.green,
      expandedTitle: false,
      widgetCrossAxisAlignment: CrossAxisAlignment.start,
    );
    expect(styled.backgroundColor, Colors.red);
    for (final p in MyToastPosition.values) {
      expect(p.tween().end, Offset.zero);
      expect(p.dismissDirection(), isNotNull);
    }
  });
}

void _toastPerformanceTests() {
  Map<String, ToastSlider> sliders(WidgetTester tester) => {
    for (final slider in tester.widgetList<ToastSlider>(
      find.byType(ToastSlider),
    ))
      slider.toastController.id: slider,
  };

  testWidgets('a burst of toasts keeps at most maxVisible per stack', (
    tester,
  ) async {
    final context = await pumpNavContext(tester, size: const Size(800, 1200));
    final overlay = Overlay.of(context, rootOverlay: true);
    var disposed = 0;
    final handles = [
      for (var i = 0; i < 30; i++)
        MyToast.show(
          context: context,
          title: Text('burst $i'),
          onDisposed: () => disposed++,
        ),
    ];
    // A different alignment is a separate stack with its own limit.
    MyToast.show(
      context: context,
      title: const Text('bottom'),
      toastSetting: const MySlidingToastSetting(maxVisible: 1),
    );
    await tester.pump();

    expect(
      MySlidingToastSetting.defaultMaxVisible,
      5,
      reason: 'the documented default',
    );
    expect(find.byType(ToastSlider), findsNWidgets(6));
    expect(MyToast.debugActiveToastCount(overlay), 6);
    expect(disposed, 25, reason: 'the 25 oldest were closed');
    for (var i = 25; i < 30; i++) {
      expect(find.text('burst $i'), findsOneWidget);
    }
    expect(find.text('burst 24'), findsNothing);
    expect(find.text('bottom'), findsOneWidget);
    // Closing a trimmed toast again is harmless.
    handles.first.close();
    expect(disposed, 25);

    await _runOut(tester);
    expect(MyToast.debugActiveToastCount(overlay), 0);
  });

  testWidgets('maxVisible null keeps every toast', (tester) async {
    final context = await pumpNavContext(tester);
    for (var i = 0; i < 8; i++) {
      MyToast.show(
        context: context,
        title: Text('unlimited $i'),
        toastSetting: const MySlidingToastSetting(maxVisible: null),
      );
    }
    await tester.pump();
    expect(find.byType(ToastSlider), findsNWidgets(8));
    await _runOut(tester);
  });

  testWidgets('MyToast.init sets the limit for the app', (tester) async {
    final context = await pumpNavContext(tester);
    MyToast.init(
      context: context,
      setting: MyToast.defaultSetting.copyWith(maxVisible: 2),
    );
    for (var i = 0; i < 4; i++) {
      MyToast.error(context: context, title: 'error $i');
    }
    await tester.pump();
    expect(find.byType(ToastSlider), findsNWidgets(2));
    expect(find.text('error 3'), findsOneWidget);
    expect(find.text('error 1'), findsNothing);
    await _runOut(tester);
  });

  testWidgets('restacking rebuilds only toasts whose place changed', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    final handles = [
      for (var i = 0; i < 4; i++)
        MyToast.show(context: context, title: Text('stack $i')),
    ];
    await tester.pump();
    final before = sliders(tester);
    expect(before, hasLength(4));

    // The oldest toast sits at the back of a collapsed stack: the toasts in
    // front of it keep their offset and scale, so none of them is rebuilt.
    handles.first.close();
    await tester.pump();
    final afterOldest = sliders(tester);
    expect(afterOldest, hasLength(3));
    for (final handle in handles.skip(1)) {
      expect(
        identical(afterOldest[handle.id], before[handle.id]),
        isTrue,
        reason: '${handle.id} kept its place and was not rebuilt',
      );
    }

    // Closing the newest moves every other toast forward: all are rebuilt
    // with their new place.
    handles.last.close();
    await tester.pump();
    final afterNewest = sliders(tester);
    expect(afterNewest, hasLength(2));
    for (final handle in handles.sublist(1, 3)) {
      expect(
        identical(afterNewest[handle.id], afterOldest[handle.id]),
        isFalse,
      );
    }
    expect(afterNewest[handles[2].id]!.stackOffsetY, 0);
    expect(afterNewest[handles[2].id]!.stackScale, 1);

    await _runOut(tester);
  });
}
