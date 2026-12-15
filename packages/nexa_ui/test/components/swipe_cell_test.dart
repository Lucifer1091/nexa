import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

MySwipeCellPanel _panel(
  List<String> labels,
  List<String> pressed, {
  MySwipeMotion? motion,
  List<MySwipeCellAction>? confirms,
}) {
  return MySwipeCellPanel(
    extentRatio: 0.5,
    motionType: motion,
    confirms: confirms,
    children: [
      for (final label in labels)
        MySwipeCellAction(
          label: label,
          icon: Icons.edit,
          backgroundColor: Colors.blue,
          onPressed: (_) => pressed.add(label),
        ),
    ],
  );
}

void main() {
  testWidgets('dragging reveals actions, tapping one calls it and closes', (
    tester,
  ) async {
    final pressed = <String>[];
    final changes = <(MySwipeDirection, bool)>[];
    await pumpApp(
      tester,
      Column(
        children: [
          MySwipeCell(
            onChange: (direction, open) => changes.add((direction, open)),
            right: _panel(['Delete'], pressed),
            left: _panel(['Select'], pressed, motion: MySwipeMotion.behind),
            cell: const MyCell(title: 'Row'),
          ),
        ],
      ),
    );
    expect(find.text('Delete'), findsNothing);

    await tester.drag(find.text('Row'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    expect(changes.last, (MySwipeDirection.right, true));

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(pressed, ['Delete']);
    expect(find.text('Delete'), findsNothing);
    expect(changes.last, (MySwipeDirection.right, false));

    await tester.drag(find.text('Row'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Select'), findsOneWidget);
    expect(changes.last, (MySwipeDirection.left, true));
    await disposeApp(tester);
  });

  testWidgets('disabled cell cannot be swiped', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          MySwipeCell(
            disabled: true,
            right: _panel(['Delete'], []),
            cell: const MyCell(title: 'Row'),
          ),
        ],
      ),
    );
    await tester.drag(find.text('Row'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('controller and opened open and close the panes', (tester) async {
    final controller = MySwipeCellController();
    expect(controller.isAttached, isFalse);
    await pumpApp(
      tester,
      Column(
        children: [
          MySwipeCell(
            controller: controller,
            opened: const [false, true],
            right: _panel(['End'], [], motion: MySwipeMotion.drawer),
            left: _panel(['Start'], [], motion: MySwipeMotion.stretch),
            cell: const MyCell(title: 'Row'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.isAttached, isTrue);
    expect(find.text('End'), findsOneWidget);

    unawaited(controller.close());
    await tester.pumpAndSettle();
    expect(find.text('End'), findsNothing);

    unawaited(controller.openStart());
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);

    unawaited(controller.openEnd());
    await tester.pumpAndSettle();
    expect(find.text('End'), findsOneWidget);
    await disposeApp(tester);
    expect(controller.isAttached, isFalse);
  });

  testWidgets('cells in a group close each other', (tester) async {
    final first = MySwipeCellController();
    final second = MySwipeCellController();
    var cellTaps = 0;
    await pumpApp(
      tester,
      Column(
        children: [
          MySwipeCell(
            groupTag: 'group',
            controller: first,
            right: _panel(['A'], []),
            cell: MyCell(title: 'First', onTap: (_) => cellTaps++),
          ),
          MySwipeCell(
            groupTag: 'group',
            controller: second,
            right: _panel(['B'], []),
            cell: const MyCell(title: 'Second'),
          ),
        ],
      ),
    );
    unawaited(first.openEnd());
    await tester.pumpAndSettle();
    expect(find.text('A'), findsOneWidget);

    unawaited(second.openEnd());
    await tester.pumpAndSettle();
    expect(find.text('B'), findsOneWidget);
    expect(find.text('A'), findsNothing, reason: 'closeWhenOpened');

    // Tapping a cell closes every cell of the group.
    await tester.tap(find.text('First'));
    await tester.pumpAndSettle();
    expect(cellTaps, 1);
    expect(find.text('B'), findsNothing);

    unawaited(second.openEnd());
    await tester.pumpAndSettle();
    MySwipeCell.close('group');
    await tester.pumpAndSettle();
    expect(find.text('B'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('confirm actions show before the action runs', (tester) async {
    final pressed = <String>[];
    await pumpApp(
      tester,
      Column(
        children: [
          MySwipeCell(
            right: _panel(
              ['Delete'],
              pressed,
              confirms: [
                MySwipeCellAction(
                  label: 'Confirm delete',
                  confirmIndex: const [0],
                  backgroundColor: Colors.red,
                  onPressed: (_) => pressed.add('confirmed'),
                ),
              ],
            ),
            cell: const MyCell(title: 'Row'),
          ),
        ],
      ),
    );
    await tester.drag(find.text('Row'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(pressed, isEmpty);
    expect(find.text('Confirm delete'), findsOneWidget);
    await tester.tap(find.text('Confirm delete'));
    await tester.pumpAndSettle();
    expect(pressed, ['confirmed']);
    await disposeApp(tester);
  });

  testWidgets('rebuilding the parent keeps an open cell open', (tester) async {
    Widget build(String title) => Column(
      children: [
        MySwipeCell(
          right: _panel(['Delete'], []),
          cell: MyCell(title: title),
        ),
      ],
    );
    await pumpApp(tester, build('Row'));
    await tester.drag(find.text('Row'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    await tester.pumpWidget(buildTestApp(build('Row 2')));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('a replaced controller drives the same cell', (tester) async {
    final first = MySwipeCellController();
    final second = MySwipeCellController();
    Widget build(MySwipeCellController c, String tag) => Column(
      children: [
        MySwipeCell(
          controller: c,
          groupTag: tag,
          right: _panel(['End'], []),
          cell: const MyCell(title: 'Row'),
        ),
      ],
    );
    await pumpApp(tester, build(first, 'a'));
    await tester.pumpWidget(buildTestApp(build(second, 'b')));
    await tester.pump();
    expect(first.isAttached, isFalse);
    expect(second.isAttached, isTrue);
    unawaited(second.openEnd());
    await tester.pumpAndSettle();
    expect(find.text('End'), findsOneWidget);
    MySwipeCell.close('b');
    await tester.pumpAndSettle();
    expect(find.text('End'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('a parent rebuild keeps the cell mounted and the pane open', (
    tester,
  ) async {
    late StateSetter rebuild;
    var count = 0;
    var inits = 0;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          rebuild = setState;
          return Column(
            children: [
              Text('build $count'),
              MySwipeCell(
                right: _panel(['Delete'], []),
                cell: _MountCounter(onInit: () => inits++),
              ),
            ],
          );
        },
      ),
    );
    expect(inits, 1);
    await tester.drag(find.text('Row'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    rebuild(() => count++);
    await tester.pumpAndSettle();
    expect(find.text('build 1'), findsOneWidget);
    expect(inits, 1);
    expect(find.text('Delete'), findsOneWidget);
    await disposeApp(tester);
  });
}

class _MountCounter extends StatefulWidget {
  const _MountCounter({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_MountCounter> createState() => _MountCounterState();
}

class _MountCounterState extends State<_MountCounter> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => const MyCell(title: 'Row');
}
