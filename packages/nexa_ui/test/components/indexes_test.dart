import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _groups = ['A', 'B', 'C', 'D', 'E'];

Widget _content(BuildContext context, String index) => Column(
  children: [
    for (var i = 0; i < 6; i++)
      SizedBox(height: 50, child: Text('$index item $i')),
  ],
);

Finder _indexBarEntry(String letter) => find.descendant(
  of: find.byType(MyIndexesList),
  matching: find.text(letter),
);

void main() {
  testWidgets('tapping an index jumps to its group and reports it', (
    tester,
  ) async {
    final selected = <String>[];
    final changed = <String>[];
    await pumpApp(
      tester,
      MyIndexes(
        indexList: _groups,
        onSelect: selected.add,
        onChange: changed.add,
        builder: _content,
      ),
      size: const Size(600, 800),
    );
    expect(find.text('A item 0'), findsOneWidget);

    await tester.tap(_indexBarEntry('D'));
    await tester.pumpAndSettle();
    expect(selected, ['D']);
    expect(changed, contains('D'));
    expect(find.text('D item 0'), findsOneWidget);
    expect(find.text('A item 0'), findsNothing);

    // Going back up animates to the anchor.
    await tester.tap(_indexBarEntry('B'));
    await tester.pumpAndSettle();
    expect(selected, ['D', 'B']);
    expect(find.text('B item 0'), findsOneWidget);

    // The tip bubble hides after a second.
    await tester.pump(const Duration(seconds: 1));
    await disposeApp(tester);
  });

  testWidgets('dragging along the index bar selects letters', (tester) async {
    final selected = <String>[];
    await pumpApp(
      tester,
      MyIndexes(indexList: _groups, onSelect: selected.add, builder: _content),
      size: const Size(600, 800),
    );
    final start = tester.getCenter(_indexBarEntry('A'));
    final end = tester.getCenter(_indexBarEntry('C'));
    final gesture = await tester.startGesture(start);
    for (var dy = 5.0; dy <= end.dy - start.dy; dy += 5) {
      await gesture.moveTo(start + Offset(0, dy));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selected.last, 'C');
    await tester.pump(const Duration(seconds: 1));
    await disposeApp(tester);
  });

  testWidgets('scrolling the content updates the active index', (tester) async {
    final changed = <String>[];
    await pumpApp(
      tester,
      MyIndexes(
        indexList: _groups,
        capsuleTheme: true,
        onChange: changed.add,
        builder: _content,
      ),
      size: const Size(600, 800),
    );
    await tester.drag(find.text('A item 2'), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(changed, isNotEmpty);
    expect(changed.last, isNot('A'));
    await disposeApp(tester);
  });

  testWidgets('custom builders and the default A-Z list', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      MyIndexes(
        scrollController: controller,
        sticky: false,
        anchorBuilder: (context, index, pinned) =>
            Text('anchor $index${pinned ? ' pinned' : ''}'),
        indexBuilder: (context, index, active) =>
            Text(active ? '[$index]' : index),
        builder: (context, index) => SizedBox(height: 40, child: Text(index)),
      ),
      size: const Size(600, 1200),
    );
    expect(find.text('[A]'), findsOneWidget);
    expect(find.text('Z'), findsOneWidget);
    expect(find.textContaining('anchor A'), findsOneWidget);
    await tester.tap(_indexBarEntry('M'));
    await tester.pumpAndSettle();
    expect(find.text('[M]'), findsOneWidget);
    expect(controller.offset, greaterThan(0));
    // The jump to M finishes: M's content is on screen.
    expect(find.textContaining('anchor M'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await disposeApp(tester);
    // The caller's controller is not disposed by the widget.
    expect(() => controller.addListener(() {}), returnsNormally);
  });

  testWidgets('swapping index list and controller keeps working', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget build(List<String> list, ScrollController? c) => MyIndexes(
      indexList: list,
      scrollController: c,
      reverse: false,
      builder: _content,
    );
    await pumpApp(tester, build(_groups, null), size: const Size(600, 800));
    await tester.pumpWidget(buildTestApp(build(const ['X', 'Y'], controller)));
    await tester.pump();
    expect(find.text('X item 0'), findsOneWidget);
    await tester.pumpWidget(buildTestApp(build(_groups, null)));
    await tester.pump();
    expect(find.text('A item 0'), findsOneWidget);
    await disposeApp(tester);
  });
}
