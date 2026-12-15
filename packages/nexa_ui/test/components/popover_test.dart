import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:nexa_ui/src/widgets/components/popover/modal_drawer_handle.dart';

import '../support/pump.dart';

const _size = Size(800, 800);

Widget _centered(Widget child) => Center(child: child);

void main() {
  testWidgets('controller opens, toggles and hides the popover', (
    tester,
  ) async {
    final controller = MyPopoverController();
    addTearDown(controller.dispose);
    await pumpNavApp(
      tester,
      (_) => _centered(
        MyPopover(
          controller: controller,
          shadows: const [],
          padding: const EdgeInsets.all(4),
          filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          popover: (_) => const Text('popover body'),
          child: const Text('anchor'),
        ),
      ),
      size: _size,
    );
    expect(find.text('popover body'), findsNothing);

    controller.show();
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);
    expect(find.text('popover body'), findsOneWidget);
    // The popover is placed below the anchor by default.
    expect(
      tester.getTopLeft(find.text('popover body')).dy,
      greaterThan(tester.getBottomLeft(find.text('anchor')).dy),
    );

    controller.toggle();
    await tester.pumpAndSettle();
    expect(find.text('popover body'), findsNothing);

    controller.setOpen(true);
    await tester.pumpAndSettle();
    expect(find.text('popover body'), findsOneWidget);
    controller.hide();
    await tester.pumpAndSettle();
    expect(find.text('popover body'), findsNothing);
  });

  testWidgets('tapping outside or pressing escape closes the popover', (
    tester,
  ) async {
    final controller = MyPopoverController(isOpen: true);
    addTearDown(controller.dispose);
    await pumpNavApp(
      tester,
      (_) => _centered(
        MyPopover(
          controller: controller,
          popover: (_) => const Text('content'),
          child: const Text('anchor'),
        ),
      ),
      size: _size,
    );
    await tester.pumpAndSettle();
    expect(find.text('content'), findsOneWidget);

    // A tap inside keeps it open.
    await tester.tap(find.text('content'));
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(controller.isOpen, isFalse);

    controller.show();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(controller.isOpen, isFalse);
  });

  testWidgets('visible drives an internal controller', (tester) async {
    Widget build(bool visible) => _centered(
      MyPopover(
        visible: visible,
        closeOnTapOutside: false,
        anchor: const MyAnchor(
          childAlignment: Alignment.topCenter,
          overlayAlignment: Alignment.bottomCenter,
          offset: Offset(0, 4),
        ),
        reverseDuration: const Duration(milliseconds: 50),
        popover: (_) => const Text('shown'),
        child: const Text('anchor'),
      ),
    );
    var visible = false;
    late StateSetter setState;
    await pumpNavApp(
      tester,
      (_) => StatefulBuilder(
        builder: (context, set) {
          setState = set;
          return build(visible);
        },
      ),
      size: _size,
    );
    expect(find.text('shown'), findsNothing);
    setState(() => visible = true);
    await tester.pumpAndSettle();
    expect(find.text('shown'), findsOneWidget);
    setState(() => visible = false);
    await tester.pumpAndSettle();
    expect(find.text('shown'), findsNothing);
  });

  testWidgets('switching between controller and visible', (tester) async {
    final controller = MyPopoverController();
    addTearDown(controller.dispose);
    MyPopoverController? current = controller;
    bool? visible;
    late StateSetter setState;
    await pumpNavApp(
      tester,
      (_) => StatefulBuilder(
        builder: (context, set) {
          setState = set;
          return _centered(
            MyPopover(
              controller: current,
              visible: visible,
              closeOnTapOutside: false,
              popover: (_) => const Text('shown'),
              child: const Text('anchor'),
            ),
          );
        },
      ),
      size: _size,
    );
    // controller -> visible: an internal controller is created.
    setState(() {
      current = null;
      visible = true;
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('shown'), findsOneWidget);

    // visible -> controller: the internal controller no longer drives it.
    setState(() {
      current = controller;
      visible = null;
    });
    await tester.pumpAndSettle();
    expect(find.text('shown'), findsNothing);
    controller.show();
    await tester.pumpAndSettle();
    expect(find.text('shown'), findsOneWidget);
    controller.hide();
    await tester.pumpAndSettle();
    expect(find.text('shown'), findsNothing);
  });

  testWidgets('focusing the child opens the popover', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    final controller = MyPopoverController();
    addTearDown(controller.dispose);
    await pumpNavApp(
      tester,
      (_) => _centered(
        MyPopover(
          controller: controller,
          focusNode: focusNode,
          requestFocusOnOpen: false,
          anchor: const MyGlobalAnchor(Offset(10, 10)),
          popover: (_) => const Text('focused'),
          child: Focus(focusNode: focusNode, child: const Text('anchor')),
        ),
      ),
      size: _size,
    );
    focusNode.requestFocus();
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);
    expect(find.text('focused'), findsOneWidget);
    expect(tester.getTopLeft(find.text('focused')).dy, greaterThan(9));
  });

  testWidgets('anchors flip to stay in the viewport', (tester) async {
    final controller = MyPopoverController(isOpen: true);
    addTearDown(controller.dispose);
    await pumpNavApp(
      tester,
      (_) => Align(
        alignment: Alignment.bottomRight,
        child: MyPopover(
          controller: controller,
          anchor: const MyAnchorAuto(
            offset: Offset(0, 4),
            followerAnchor: Alignment.topLeft,
            targetAnchor: Alignment.bottomLeft,
          ),
          popover: (_) => const SizedBox(width: 200, height: 100),
          child: const Text('corner'),
        ),
      ),
      size: _size,
    );
    await tester.pumpAndSettle();
    final popover = find.byType(SizedBox).last;
    final rect = tester.getRect(popover);
    expect(rect.bottom, lessThanOrEqualTo(_size.height));
    expect(rect.right, lessThanOrEqualTo(_size.width));

    // Resize the viewport while open.
    tester.view.physicalSize = const Size(600, 600);
    await tester.pumpAndSettle();
    expect(tester.getRect(popover).bottom, lessThanOrEqualTo(600));
  });

  testWidgets('an auto-anchored popover follows its target when scrolled', (
    tester,
  ) async {
    final controller = MyPopoverController(isOpen: true);
    addTearDown(controller.dispose);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await pumpNavApp(
      tester,
      (_) => ListView(
        controller: scroll,
        children: [
          const SizedBox(height: 200),
          Align(
            alignment: Alignment.topLeft,
            child: MyPopover(
              controller: controller,
              popover: (_) => const SizedBox(width: 120, height: 40),
              child: const Text('scrolled anchor'),
            ),
          ),
          const SizedBox(height: 2000),
        ],
      ),
      size: _size,
    );
    await tester.pumpAndSettle();
    final popover = find.byWidgetPredicate(
      (w) => w is SizedBox && w.width == 120 && w.height == 40,
    );
    final anchorBefore = tester.getRect(find.text('scrolled anchor'));
    final before = tester.getRect(popover);
    expect(before.top, greaterThan(anchorBefore.bottom));

    // Mouse wheel / trackpad scrolling keeps the popover open.
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: tester.getCenter(find.text('scrolled anchor')),
        scrollDelta: const Offset(0, 100),
      ),
    );
    await tester.pump();
    final anchorAfter = tester.getRect(find.text('scrolled anchor'));
    expect(anchorAfter.top, moreOrLessEquals(anchorBefore.top - 100));
    final after = tester.getRect(popover);
    expect(after.top - anchorAfter.bottom, before.top - anchorBefore.bottom);
    expect(after.left, before.left);
  });

  testWidgets('a popover is kept above the on-screen keyboard', (tester) async {
    final controller = MyPopoverController(isOpen: true);
    addTearDown(controller.dispose);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await pumpNavApp(
      tester,
      (_) => Align(
        alignment: Alignment.bottomCenter,
        child: MyPopover(
          controller: controller,
          popover: (_) => const SizedBox(width: 200, height: 100),
          child: const Text('above keyboard'),
        ),
      ),
      size: _size,
    );
    await tester.pumpAndSettle();
    final rect = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is SizedBox && w.width == 200 && w.height == 100,
      ),
    );
    // The keyboard covers the bottom 300 logical pixels of the 800 high view.
    expect(rect.bottom, lessThanOrEqualTo(_size.height - 300));
    expect(
      rect.bottom,
      lessThanOrEqualTo(tester.getRect(find.text('above keyboard')).top),
    );
  });

  testWidgets('closing a popover returns focus to the trigger', (tester) async {
    final controller = MyPopoverController();
    addTearDown(controller.dispose);
    final trigger = FocusNode(debugLabel: 'trigger');
    addTearDown(trigger.dispose);
    await pumpNavApp(
      tester,
      (_) => _centered(
        MyPopover(
          controller: controller,
          popover: (_) => const Text('focus body'),
          child: Focus(focusNode: trigger, child: const Text('anchor')),
        ),
      ),
      size: _size,
    );
    trigger.requestFocus();
    await tester.pump();
    expect(trigger.hasFocus, isTrue);

    controller.show();
    await tester.pumpAndSettle();
    expect(trigger.hasFocus, isFalse, reason: 'the popover takes focus');

    // Focus returns as soon as the popover closes, not only once its exit
    // animation has finished and the overlay was removed.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(controller.isOpen, isFalse);
    expect(find.text('focus body'), findsOneWidget, reason: 'still fading');
    expect(trigger.hasFocus, isTrue);
    await tester.pumpAndSettle();
    expect(trigger.hasFocus, isTrue);

    // Programmatic close restores it as well.
    controller.show();
    await tester.pumpAndSettle();
    expect(trigger.hasFocus, isFalse);
    controller.hide();
    await tester.pump();
    expect(trigger.hasFocus, isTrue);
    await tester.pumpAndSettle();
    expect(trigger.hasFocus, isTrue);
  });

  testWidgets('MyHoverCard opens on keyboard focus and closes on blur', (
    tester,
  ) async {
    final trigger = FocusNode(debugLabel: 'hover trigger');
    addTearDown(trigger.dispose);
    final other = FocusNode(debugLabel: 'other');
    addTearDown(other.dispose);
    await pumpNavApp(
      tester,
      (_) => _centered(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MyHoverCard(
              hoverBuilder: (_) => const Text('focus card'),
              child: Focus(focusNode: trigger, child: const Text('trigger')),
            ),
            Focus(focusNode: other, child: const Text('other')),
          ],
        ),
      ),
      size: _size,
    );
    expect(find.text('focus card'), findsNothing);

    // A pointer-driven focus (no focus highlight) does not open the card.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    trigger.requestFocus();
    await tester.pumpAndSettle();
    expect(find.text('focus card'), findsNothing);
    trigger.unfocus();
    await tester.pumpAndSettle();

    // Keyboard focus (focus highlight visible) on the trigger opens the card.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    trigger.requestFocus();
    await tester.pumpAndSettle();
    expect(trigger.hasFocus, isTrue);
    expect(find.text('focus card'), findsOneWidget);

    // Moving focus away closes it.
    other.requestFocus();
    await tester.pumpAndSettle();
    expect(other.hasFocus, isTrue);
    expect(find.text('focus card'), findsNothing);
  });

  test('anchor equality', () {
    expect(const MyAnchorAuto(), const MyAnchorAuto());
    expect(const MyAnchorAuto().hashCode, const MyAnchorAuto().hashCode);
    expect(const MyAnchor(), const MyAnchor());
    expect(const MyAnchor().hashCode, const MyAnchor().hashCode);
    expect(
      MyAnchor.center.copyWith(offset: const Offset(1, 1)).offset,
      const Offset(1, 1),
    );
    expect(
      const MyGlobalAnchor(Offset.zero),
      const MyGlobalAnchor(Offset.zero),
    );
    expect(
      const MyGlobalAnchor(Offset.zero).hashCode,
      const MyGlobalAnchor(Offset.zero).hashCode,
    );
  });

  testWidgets('MyHoverCard opens on hover and closes after leaving', (
    tester,
  ) async {
    await pumpNavApp(
      tester,
      (_) => _centered(
        MyHoverCard(
          wait: const Duration(milliseconds: 100),
          debounce: const Duration(milliseconds: 100),
          hoverBuilder: (_) => const Text('card'),
          child: const Text('trigger'),
        ),
      ),
      size: _size,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(find.text('trigger')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('card'), findsNothing, reason: 'waits before showing');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('card'), findsOneWidget);

    // Moving onto the card keeps it open.
    await mouse.moveTo(tester.getCenter(find.text('card')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('card'), findsOneWidget);

    await mouse.moveTo(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(find.text('card'), findsNothing);
  });

  testWidgets('MyHoverCard opens on long press and swaps controllers', (
    tester,
  ) async {
    final external = MyPopoverController();
    addTearDown(external.dispose);
    MyPopoverController? controller;
    late StateSetter setState;
    await pumpNavApp(
      tester,
      (_) => StatefulBuilder(
        builder: (context, set) {
          setState = set;
          return _centered(
            MyHoverCard(
              controller: controller,
              hoverBuilder: (_) => const Text('card'),
              child: const Text('trigger'),
            ),
          );
        },
      ),
      size: _size,
    );
    await tester.longPress(find.text('trigger'));
    await tester.pumpAndSettle();
    expect(find.text('card'), findsOneWidget);

    setState(() => controller = external);
    await tester.pumpAndSettle();
    external.show();
    await tester.pumpAndSettle();
    expect(find.text('card'), findsOneWidget);
    setState(() => controller = null);
    await tester.pumpAndSettle();
    await disposeNav(tester);
  });

  testWidgets('MyTooltip shows its message on long press', (tester) async {
    await pumpNavApp(tester, (_) => const _TooltipHost(), size: _size);
    await tester.longPress(find.text('tip anchor'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('tooltip text'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('ModalDrawerHandle renders', (tester) async {
    await pumpNavApp(
      tester,
      (_) => const ModalDrawerHandle(color: Colors.grey),
    );
    expect(find.byType(ModalDrawerHandle), findsOneWidget);
  });
}

class _TooltipHost extends StatelessWidget {
  const _TooltipHost();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: MyTooltip(
        message: 'tooltip text',
        waitDuration: Duration.zero,
        showDuration: Duration(seconds: 1),
        child: Text('tip anchor'),
      ),
    );
  }
}

Future<void> disposeNav(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}
