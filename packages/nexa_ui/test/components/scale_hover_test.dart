import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyHoverBuilder rebuilds only when hover state changes', (
    tester,
  ) async {
    final states = <bool>[];
    await pumpApp(
      tester,
      Center(
        child: MyHoverBuilder(
          builder: (context, hovering) {
            states.add(hovering);
            return const SizedBox(width: 200, height: 200);
          },
        ),
      ),
      size: const Size(800, 600),
    );
    expect(states, [false]);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    final center = tester.getCenter(find.byType(SizedBox).last);
    await mouse.moveTo(center);
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await mouse.moveTo(center + Offset(i.toDouble(), 1));
      await tester.pump();
    }
    expect(states, [false, true]);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(states, [false, true, false]);
    await disposeApp(tester);
  });

  group('MyMouseArea', () {
    const regions = 100;

    testWidgets('fires enter/exit only on transitions, also off-surface', (
      tester,
    ) async {
      final enters = <int>[];
      final exits = <int>[];
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: regions * 5.0,
            child: MyMouseAreaSurface(
              child: Column(
                children: [
                  for (var i = 0; i < regions; i++)
                    MyMouseArea(
                      behavior: HitTestBehavior.opaque,
                      onEnter: (_) => enters.add(i),
                      onExit: (_) => exits.add(i),
                      child: const SizedBox(width: 300, height: 5),
                    ),
                ],
              ),
            ),
          ),
        ),
        size: const Size(800, 800),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(700, 700));
      await mouse.moveTo(const Offset(10, 2));
      await tester.pump();
      expect(enters, [0]);
      expect(exits, isEmpty);

      // Many moves inside the same region: no further callbacks.
      for (var x = 11.0; x < 60; x++) {
        await mouse.moveTo(Offset(x, 2));
      }
      await tester.pump();
      expect(enters, [0]);
      expect(exits, isEmpty);

      await mouse.moveTo(const Offset(10, 7));
      await tester.pump();
      expect(enters, [0, 1]);
      expect(exits, [0]);

      // Leaving the surface exits the region the pointer was in.
      await mouse.moveTo(const Offset(700, 700));
      await tester.pump();
      expect(exits, [0, 1]);
      expect(enters, [0, 1]);
      await disposeApp(tester);
    });

    testWidgets('cursor is applied while hovering', (tester) async {
      await pumpApp(
        tester,
        const Center(
          child: MyMouseArea(
            cursor: SystemMouseCursors.click,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(width: 100, height: 100),
          ),
        ),
        size: const Size(800, 600),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await tester.pump();
      await mouse.moveTo(const Offset(400, 300));
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        isNot(SystemMouseCursors.click),
      );
      await disposeApp(tester);
    });
  });
}
