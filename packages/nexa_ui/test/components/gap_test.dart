import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyGap takes its extent along the flex axis', (tester) async {
    await pumpApp(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MyGap(20, key: Key('v'), color: Color(0xFFFF0000)),
          const MyGap.expand(10, key: Key('expand')),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              MyGap(30, key: Key('h'), crossAxisExtent: 5),
              MyGap.horizontal(12, key: Key('hz')),
            ],
          ),
          const MyGap.vertical(14, key: Key('vt')),
          const SizedBox(
            height: 100,
            child: Row(
              children: [
                MyMaxGap(40, key: Key('max')),
                MyMinGap(15, key: Key('min')),
                MyMaxGap.expand(10),
                MyMinGap.expand(10),
              ],
            ),
          ),
        ],
      ),
      size: const Size(400, 600),
    );
    expect(tester.getSize(find.byKey(const Key('v'))).height, 20);
    expect(tester.getSize(find.byKey(const Key('expand'))).width, 400);
    expect(tester.getSize(find.byKey(const Key('h'))), const Size(30, 5));
    expect(tester.getSize(find.byKey(const Key('hz'))).width, 12);
    expect(tester.getSize(find.byKey(const Key('vt'))).height, 14);
    expect(tester.getSize(find.byKey(const Key('max'))).width, 40);
    expect(
      tester.getSize(find.byKey(const Key('min'))).width,
      greaterThanOrEqualTo(15),
    );
    await disposeApp(tester);
  });

  testWidgets('MyGap inside a scroll view uses the scroll axis', (
    tester,
  ) async {
    await pumpApp(
      tester,
      ListView(
        scrollDirection: Axis.horizontal,
        children: const [MyGap(25, key: Key('g'))],
      ),
    );
    expect(tester.getSize(find.byKey(const Key('g'))).width, 25);
    await disposeApp(tester);
  });

  testWidgets('MyAnimatedGap animates its extent', (tester) async {
    Widget build(double e) => Column(
      children: [
        MyAnimatedGap(
          e,
          key: const Key('a'),
          crossAxisExtent: 10,
          color: const Color(0xFF00FF00),
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
    await pumpApp(tester, build(10));
    await tester.pumpWidget(buildTestApp(build(50)));
    await tester.pump(const Duration(milliseconds: 100));
    final mid = tester.getSize(find.byKey(const Key('a'))).height;
    expect(mid, inExclusiveRange(10, 50));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('a'))).height, 50);
    await disposeApp(tester);
  });

  testWidgets('MySliverGap and MySliverAnimatedGap add scroll extent', (
    tester,
  ) async {
    Widget build(double e) => CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: Text('top')),
        MySliverGap(e, color: const Color(0xFF0000FF)),
        MySliverAnimatedGap(e, duration: const Duration(milliseconds: 100)),
        const SliverToBoxAdapter(child: Text('bottom')),
      ],
    );
    await pumpApp(tester, build(40));
    final top = tester.getBottomLeft(find.text('top')).dy;
    expect(tester.getTopLeft(find.text('bottom')).dy, top + 80);
    await tester.pumpWidget(buildTestApp(build(60)));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('bottom')).dy, top + 120);
    await disposeApp(tester);
  });

  test('list extensions insert gaps between items', () {
    final withGaps = [const Text('a'), const Text('b'), const Text('c')].gap(8);
    expect(withGaps.length, 5);
    expect(withGaps[1], isA<MyGap>());
    final slivers = [
      const SliverToBoxAdapter(),
      const SliverToBoxAdapter(),
    ].sliverGap(4);
    expect(slivers.length, 3);
    expect(slivers[1], isA<MySliverGap>());
  });
}
