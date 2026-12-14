import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

List<MyStepItem> _items({bool icons = false}) => [
  for (var i = 1; i <= 4; i++)
    MyStepItem(
      title: 'Step $i',
      content: 'Content $i',
      time: '2024-0$i-01',
      successIcon: icons ? Icons.phone : null,
      errorIcon: icons ? Icons.close : null,
    ),
];

void main() {
  test('MyStepController moves, jumps and records states', () {
    final controller = MyStepController(total: 3);
    addTearDown(controller.dispose);
    final values = <MyStepValue>[];
    controller.addListener(() => values.add(controller.value));

    controller.previous();
    expect(values, isEmpty, reason: 'cannot go before the first step');
    controller.next();
    controller.next();
    controller.next();
    expect(controller.value.current, 3, reason: 'all steps completed');
    controller.next();
    expect(controller.value.current, 3);
    controller.previous();
    expect(controller.value.current, 2);
    controller.jumpTo(0);
    expect(controller.value.current, 0);
    controller.setState(1, MyStepState.error);
    expect(controller.value.states, {1: MyStepState.error});
    controller.setState(1, null);
    expect(controller.value.states, isEmpty);

    expect(
      MyStepValue(states: const {}, current: 1, total: 2),
      MyStepValue(states: const {}, current: 1, total: 2),
    );
    expect(
      MyStepValue(states: const {}, current: 1, total: 2).hashCode,
      isA<int>(),
    );
    expect(controller.value.toString(), contains('current: 0'));
  });

  testWidgets('clickable steps jump to the tapped step', (tester) async {
    final controller = MyStepController(total: 4);
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      MySteps(steps: _items(), controller: controller, clickable: true),
      size: const Size(800, 600),
    );
    await tester.tap(find.text('Step 3'));
    await tester.pump();
    expect(controller.value.current, 2);
    await disposeApp(tester);
  });

  testWidgets('steps ignore taps unless clickable, and when read-only', (
    tester,
  ) async {
    final controller = MyStepController(total: 4, current: 1);
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      MySteps(steps: _items(), controller: controller),
      size: const Size(800, 600),
    );
    await tester.tap(find.text('Step 3'));
    await tester.pump();
    expect(controller.value.current, 1);

    await tester.pumpWidget(
      buildTestApp(
        MySteps(
          steps: _items(),
          controller: controller,
          clickable: true,
          readOnly: true,
        ),
      ),
    );
    await tester.tap(find.text('Step 3'));
    await tester.pump();
    expect(controller.value.current, 1);
    await disposeApp(tester);
  });

  testWidgets('without a controller the steps own and dispose one', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MySteps(steps: _items(), clickable: true),
      size: const Size(800, 600),
    );
    await tester.tap(find.text('Step 2'));
    await tester.pump();
    await tester.pumpWidget(
      buildTestApp(MySteps(steps: _items().sublist(0, 2), clickable: true)),
    );
    await tester.pump();
    expect(find.text('Step 3'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets(
    'an owned controller keeps progress when the step count changes',
    (tester) async {
      Widget build(int count) => MySteps(
        steps: [..._items(), ..._items()].sublist(0, count),
        clickable: true,
      );
      await pumpApp(tester, build(4), size: const Size(800, 600));
      await tester.tap(find.text('Step 3'));
      await tester.pump();
      // Steps 1 and 2 are completed.
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));

      await tester.pumpWidget(buildTestApp(build(6)));
      await tester.pump();
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));

      // Shrinking clamps the current step: both remaining steps are completed.
      await tester.pumpWidget(buildTestApp(build(2)));
      await tester.pump();
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
      await disposeApp(tester);
    },
  );

  for (final type in MyStepType.values) {
    for (final direction in Axis.values) {
      testWidgets('${type.name} steps (${direction.name}) follow the '
          'controller', (tester) async {
        final controller = MyStepController(
          total: 4,
          states: {1: MyStepState.error},
        );
        addTearDown(controller.dispose);
        await pumpApp(
          tester,
          SingleChildScrollView(
            child: MySteps(
              steps: _items(icons: type == MyStepType.icon),
              controller: controller,
              type: type,
              direction: direction,
              clickable: true,
            ),
          ),
          size: const Size(1000, 1000),
        );
        expect(find.text('Step 1'), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          controller.next();
          await tester.pump();
        }
        controller.setState(3, MyStepState.success);
        await tester.pump();
        controller.previous();
        controller.setState(1, null);
        await tester.pump();
        expect(tester.takeException(), isNull);
        await disposeApp(tester);
      });
    }
  }

  for (final size in MyStepSize.values) {
    testWidgets('read-only ${size.name} steps render', (tester) async {
      await pumpApp(
        tester,
        Column(
          children: [
            MySteps(steps: _items(), size: size, readOnly: true),
            MySteps(
              steps: [
                MyStepItem(
                  customTitle: const Text('Custom title'),
                  customContent: const Text('Custom content'),
                  customTime: const Text('Custom time'),
                ),
                MyStepItem(content: 'Only content'),
              ],
              size: size,
              type: MyStepType.timeline,
            ),
          ],
        ),
        size: const Size(1000, 1000),
      );
      expect(find.text('Custom title'), findsOneWidget);
      expect(find.text('Only content'), findsOneWidget);
      await disposeApp(tester);
    });
  }

  testWidgets('each step shows its own state, current or not', (tester) async {
    final controller = MyStepController(
      total: 4,
      states: {0: MyStepState.error, 1: MyStepState.success},
      current: 3,
    );
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      MySteps(steps: _items(icons: true), controller: controller),
      size: const Size(800, 600),
    );
    // Step 1 failed, even though step 4 is the current one.
    expect(find.byIcon(Icons.close), findsOneWidget);
    controller.setState(2, MyStepState.error);
    await tester.pump();
    expect(find.byIcon(Icons.close), findsNWidgets(2));
    await disposeApp(tester);
  });

  test('MyStepValue hashes equal states equally', () {
    final a = MyStepValue(
      states: {1: MyStepState.error, 2: MyStepState.success},
      current: 1,
      total: 3,
    );
    final b = MyStepValue(
      states: {2: MyStepState.success, 1: MyStepState.error},
      current: 1,
      total: 3,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect({a, b}, hasLength(1));
  });

  test('MyStepController.jumpTo clamps the step', () {
    final controller = MyStepController(total: 3);
    addTearDown(controller.dispose);
    controller.jumpTo(10);
    expect(controller.value.current, 3);
    controller.jumpTo(-2);
    expect(controller.value.current, 0);
  });
}
