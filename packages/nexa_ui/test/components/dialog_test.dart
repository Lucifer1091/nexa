import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

Future<Future<T?>> _open<T>(
  WidgetTester tester,
  BuildContext context,
  WidgetBuilder builder, {
  MyDialogAnimation animation = MyDialogAnimation.scale,
  bool draggable = false,
  bool barrierDismissible = true,
  bool fullscreen = false,
}) async {
  final result = MyDialog.show<T>(
    context: context,
    builder: builder,
    dialogAnimation: animation,
    draggable: draggable,
    barrierDismissible: barrierDismissible,
    fullscreen: fullscreen,
  );
  await tester.pumpAndSettle();
  return result;
}

void main() {
  testWidgets('MyInfoDialog shows content and OK closes it', (tester) async {
    final context = await pumpNavContext(tester);
    final result = await _open<void>(
      tester,
      context,
      (_) => const MyInfoDialog(title: 'Title', content: 'Body text'),
    );
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Body text'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
    await result;
  });

  testWidgets('MyInfoDialog custom action runs instead of closing', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    var taps = 0;
    await _open<void>(
      tester,
      context,
      (_) => MyInfoDialog(
        title: 'T',
        content: 'C',
        buttonText: 'Go',
        contentMaxHeight: 100,
        showCloseButton: true,
        action: () => taps++,
      ),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(find.text('T'), findsOneWidget);

    // The close button in the corner pops the dialog.
    await tester.tap(
      find.descendant(
        of: find.byType(MyDialogScaffold),
        matching: find.byType(Icon),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('T'), findsNothing);
  });

  testWidgets('MyAlertDialog cancel and confirm callbacks fire', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    var cancelled = 0;
    var confirmed = 0;
    await _open<void>(
      tester,
      context,
      (_) => MyAlertDialog(
        title: 'Sure?',
        content: 'Really',
        leftBtnAction: () => cancelled++,
        rightBtnAction: () => confirmed++,
      ),
    );
    await tester.tap(find.text('Cancel'));
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    expect(cancelled, 1);
    expect(confirmed, 1);
  });

  testWidgets('MyAlertDialog default buttons pop the dialog', (tester) async {
    final context = await pumpNavContext(tester);
    await _open<void>(
      tester,
      context,
      (_) => const MyAlertDialog(title: 'Sure?', content: 'Really'),
    );
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Sure?'), findsNothing);

    await _open<void>(
      tester,
      context,
      (_) => const MyAlertDialog(title: 'Again', content: 'Really'),
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Again'), findsNothing);
  });

  testWidgets('MyAlertDialog.vertical shows every button', (tester) async {
    final context = await pumpNavContext(tester);
    final tapped = <String>[];
    await _open<void>(
      tester,
      context,
      (_) => MyAlertDialog.vertical(
        title: 'Vertical',
        content: 'Pick one',
        buttons: [
          MyDialogButtonOptions(
            title: 'Primary',
            action: () => tapped.add('p'),
          ),
          MyDialogButtonOptions(
            title: 'Secondary',
            type: MyButtonType.outline,
            action: () => tapped.add('s'),
          ),
          MyDialogButtonOptions(title: 'Close'),
        ],
      ),
    );
    await tester.tap(find.text('Primary'));
    await tester.tap(find.text('Secondary'));
    expect(tapped, ['p', 's']);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Vertical'), findsNothing);
  });

  testWidgets('MyAlertDialog with shrink buttons', (tester) async {
    final context = await pumpNavContext(tester, size: const Size(1200, 900));
    var ok = 0;
    await _open<void>(
      tester,
      context,
      (_) => MyAlertDialog(
        width: 500,
        title: 'Web',
        content: 'Content',
        titleAlignment: Alignment.centerLeft,
        contentAlignment: Alignment.centerLeft,
        buttonWidget: MyDialogShrinkButtons(
          leftBtn: MyDialogButtonOptions(title: 'No'),
          rightBtn: MyDialogButtonOptions(title: 'Yes', action: () => ok++),
        ),
      ),
    );
    await tester.tap(find.text('Yes'));
    expect(ok, 1);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(find.text('Web'), findsNothing);
  });

  testWidgets('MyInputDialog edits its controller', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final context = await pumpNavContext(tester);
    var confirmed = '';
    await _open<void>(
      tester,
      context,
      (_) => MyInputDialog(
        textEditingController: controller,
        title: 'Name',
        content: 'Enter a name',
        hintText: 'hint',
        rightBtnAction: () => confirmed = controller.text,
      ),
    );
    await tester.enterText(find.byType(TextField), 'nexa');
    await tester.tap(find.text('Confirm'));
    expect(confirmed, 'nexa');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Name'), findsNothing);
  });

  testWidgets('MyInputDialog custom input widget', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final context = await pumpNavContext(tester);
    await _open<void>(
      tester,
      context,
      (_) => MyInputDialog(
        textEditingController: controller,
        title: 'Custom',
        customInputWidget: const Text('custom input'),
        leftBtn: MyDialogButtonOptions(title: 'L'),
        rightBtn: MyDialogButtonOptions(title: 'R'),
      ),
    );
    expect(find.text('custom input'), findsOneWidget);
    await tester.tap(find.text('R'));
    await tester.pumpAndSettle();
    expect(find.text('Custom'), findsNothing);
  });

  for (final position in MyDialogImagePosition.values) {
    testWidgets('MyImageDialog image at ${position.name}', (tester) async {
      final context = await pumpNavContext(tester);
      var confirmed = 0;
      await _open<void>(
        tester,
        context,
        (_) => MyImageDialog(
          image: Image.memory(_png, height: 80),
          imagePosition: position,
          title: 'Image',
          content: 'With picture',
          rightBtnAction: () => confirmed++,
        ),
      );
      expect(find.byType(Image), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      expect(confirmed, 1);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Image'), findsNothing);
    });
  }

  for (final animation in MyDialogAnimation.values) {
    testWidgets('MyDialog opens and closes with ${animation.name}', (
      tester,
    ) async {
      final context = await pumpNavContext(tester);
      final result = MyDialog.show<int>(
        context: context,
        dialogAnimation: animation,
        builder: (dialogContext) => MyInfoDialog(
          title: 'Animated',
          content: 'x',
          action: () => Navigator.pop(dialogContext, 7),
        ),
      );
      // Mid-animation frame exercises the transition builders.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(await result, 7);
    });
  }

  testWidgets('tapping the barrier dismisses only when allowed', (
    tester,
  ) async {
    final context = await pumpNavContext(tester);
    await _open<void>(
      tester,
      context,
      (_) => const MyInfoDialog(title: 'Locked', content: 'x'),
      barrierDismissible: false,
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Locked'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await _open<void>(
      tester,
      context,
      (_) => const MyInfoDialog(title: 'Open', content: 'x'),
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsNothing);
  });

  testWidgets('draggable dialog moves with a drag and stays in bounds', (
    tester,
  ) async {
    final context = await pumpNavContext(tester, size: const Size(800, 600));
    await _open<void>(
      tester,
      context,
      (_) => const MyInfoDialog(title: 'Drag me', content: 'x'),
      draggable: true,
    );
    final before = tester.getTopLeft(find.text('Drag me'));
    await tester.drag(find.text('Drag me'), const Offset(-40, 30));
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(find.text('Drag me'));
    expect(after.dx, closeTo(before.dx - 40, 1));
    expect(after.dy, closeTo(before.dy + 30, 1));

    await tester.drag(find.text('Drag me'), const Offset(-2000, -2000));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(MyInfoDialog)).dx, 0);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  });

  testWidgets('MyDraggableDialog reports drags and honours initial offset', (
    tester,
  ) async {
    final moves = <Offset>[];
    final context = await pumpNavContext(tester);
    await _open<void>(
      tester,
      context,
      (_) => MyDraggableDialog(
        autoCenter: false,
        dialogLeft: 10,
        dialogTop: 20,
        keepInBounds: false,
        onDrag: (x, y) => moves.add(Offset(x, y)),
        child: const ColoredBox(
          key: Key('drag'),
          color: Colors.red,
          child: SizedBox(width: 100, height: 100),
        ),
      ),
    );
    final box = find.byKey(const Key('drag'));
    expect(tester.getTopLeft(box), const Offset(10, 20));
    final gesture = await tester.startGesture(tester.getCenter(box));
    for (var i = 0; i < 5; i++) {
      await gesture.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(moves, isNotEmpty);
    expect(moves.last.dx, closeTo(60, 1));
  });

  testWidgets('fullscreen dialog shows the builder content', (tester) async {
    final context = await pumpNavContext(tester);
    final result = MyDialog.show<void>(
      context: context,
      fullscreen: true,
      builder: (_) => const MyDialogScaffold(
        body: MyDialogInfoWidget(
          title: 'Full',
          content: 'screen',
          fullscreen: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Full'), findsOneWidget);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await result;
    expect(MyDialog.radians(180), closeTo(3.14159, 0.001));
  });

  testWidgets('MyDialogTitle and MyDialogContent render standalone', (
    tester,
  ) async {
    await pumpNavApp(
      tester,
      (_) => const Column(
        children: [
          MyDialogTitle(title: 'Standalone', titleColor: Colors.red),
          MyDialogContent(content: 'Content', contentColor: Colors.blue),
        ],
      ),
    );
    expect(find.text('Standalone'), findsOneWidget);
    expect(find.text('Content'), findsOneWidget);
  });
}
