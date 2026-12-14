import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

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
