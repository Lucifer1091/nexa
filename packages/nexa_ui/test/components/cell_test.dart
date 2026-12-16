import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyCell tap and long press pass the cell', (tester) async {
    final tapped = <MyCell>[];
    final longPressed = <MyCell>[];
    await pumpApp(
      tester,
      MyCell(
        title: 'Title',
        description: 'Desc',
        note: 'Note',
        arrow: true,
        required: true,
        leadingIcon: Icons.home,
        trailingIcon: Icons.info,
        showBottomBorder: true,
        onTap: tapped.add,
        onLongPress: longPressed.add,
      ),
    );
    expect(find.text('Desc'), findsOneWidget);
    expect(find.text('Note'), findsOneWidget);
    expect(find.text(' *'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.tap(find.text('Title'));
    await tester.pump();
    expect(tapped.single.title, 'Title');
    await tester.longPress(find.text('Title'));
    await tester.pump();
    expect(longPressed, hasLength(1));

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('Title')));
    await tester.pump();
    await disposeApp(tester);
  });

  testWidgets('disabled MyCell does not call onTap', (tester) async {
    var taps = 0;
    Widget build(bool enabled) =>
        MyCell(title: 'Off', enabled: enabled, onTap: (_) => taps++);
    await pumpApp(tester, build(false));
    await tester.tap(find.text('Off'));
    await tester.pump();
    expect(taps, 0);
    await tester.pumpWidget(buildTestApp(build(true)));
    await tester.tap(find.text('Off'));
    expect(taps, 1);
    await disposeApp(tester);
  });

  testWidgets('MyCell renders custom widgets and alignments', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          for (final align in MyCellAlignment.values)
            MyCell(
              align: align,
              titleWidget: Text('tw $align'),
              descriptionWidget: const Text('dw'),
              noteWidget: const Text('nw'),
              leadingIconWidget: const Icon(Icons.abc),
              trailingIconWidget: const Icon(Icons.access_alarm),
              imageWidget: const SizedBox(width: 10, height: 10),
            ),
          MyCell(
            title: 'image',
            image: MemoryImage(_kTransparentPng),
            imageSize: 20,
            height: 60,
          ),
        ],
      ),
    );
    expect(find.text('dw'), findsNWidgets(3));
    expect(find.text('image'), findsOneWidget);
    // Let the image decode, then drop it from the cache so no decoded image
    // outlives the test.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await disposeApp(tester);
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  testWidgets('MyCellGroup renders title and cells in both themes', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      Column(
        children: [
          MyCellGroup(
            title: 'Group',
            bordered: true,
            cells: [
              MyCell(title: 'A', onTap: (_) => taps++),
              const MyCell(title: 'B'),
            ],
          ),
          MyCellGroup(
            theme: MyCellGroupTheme.card,
            titleWidget: const Text('Card group'),
            showLastBorder: true,
            cells: const [
              MyCell(title: 'C'),
              MyCell(title: 'D'),
            ],
            builder: (context, cell, index) => Text('built ${cell.title}'),
          ),
          SizedBox(
            height: 100,
            child: MyCellGroup(
              scrollable: true,
              cells: const [MyCell(title: 'E')],
            ),
          ),
        ],
      ),
      scrollable: true,
    );
    expect(find.text('Group'), findsOneWidget);
    expect(find.text('Card group'), findsOneWidget);
    expect(find.text('built C'), findsOneWidget);
    await tester.tap(find.text('A'));
    expect(taps, 1);
    await disposeApp(tester);
  });
}

/// A 1x1 transparent PNG.
final _kTransparentPng = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);
