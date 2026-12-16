import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _long =
    'A long informational message that is much wider than the notice bar so '
    'the marquee has to scroll it from right to left again and again';

void main() {
  testWidgets('static notice bar shows content and themes', (tester) async {
    await pumpApp(
      tester,
      Column(
        children: [
          for (final theme in MyNoticeBarTheme.values)
            MyNoticeBar(
              content: 'theme ${theme.name}',
              theme: theme,
              prefixIcon: Icons.info,
              maxLines: 2,
            ),
        ],
      ),
    );
    for (final theme in MyNoticeBarTheme.values) {
      expect(find.text('theme ${theme.name}'), findsOneWidget);
    }
    await disposeApp(tester);
  });

  testWidgets('prefix, content and suffix taps call their callbacks', (
    tester,
  ) async {
    final taps = <String>[];
    await pumpApp(
      tester,
      MyNoticeBar(
        content: 'tap me',
        prefixIcon: Icons.info,
        suffixIcon: Icons.close,
        onTap: () => taps.add('content'),
        onPrefixTap: () => taps.add('prefix'),
        onSuffixTap: () => taps.add('suffix'),
      ),
    );
    await tester.tap(find.text('tap me'));
    await tester.tap(find.byIcon(Icons.info));
    await tester.tap(find.byIcon(Icons.close));
    expect(taps, ['content', 'prefix', 'suffix']);
    await disposeApp(tester);
  });

  testWidgets('icons fall back to onTap; custom left and right widgets', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      Column(
        children: [
          MyNoticeBar(
            content: 'fallback',
            prefixIcon: Icons.info,
            suffixIcon: Icons.close,
            onTap: () => taps++,
          ),
          const MyNoticeBar(
            content: 'custom',
            leading: Text('L'),
            trailing: Text('R'),
          ),
        ],
      ),
    );
    await tester.tap(find.byIcon(Icons.close));
    await tester.tap(find.byIcon(Icons.info));
    expect(taps, 2);
    expect(find.text('L'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('custom style is applied', (tester) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => MyNoticeBar(
          content: 'styled',
          style: MyNoticeBarStyle(
            context: context,
            backgroundColor: Colors.purple,
            textStyle: const TextStyle(fontSize: 20),
            leadingIconColor: Colors.red,
            trailingIconColor: Colors.green,
            padding: EdgeInsets.zero,
          ),
          prefixIcon: Icons.info,
          suffixIcon: Icons.close,
        ),
      ),
    );
    final decorated = tester.widget<Container>(
      find
          .ancestor(of: find.text('styled'), matching: find.byType(Container))
          .last,
    );
    expect((decorated.decoration! as BoxDecoration).color, Colors.purple);
    expect(tester.widget<Icon>(find.byIcon(Icons.info)).color, Colors.red);
    await disposeApp(tester);
  });

  testWidgets('horizontal marquee scrolls the text', (tester) async {
    await pumpApp(
      tester,
      const MyNoticeBar(content: _long, marquee: true, speed: 200),
    );
    await tester.pump();
    final scrollable = find.byType(Scrollable);
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.pixels, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(position.pixels, greaterThan(0));
    await tester.pump(const Duration(seconds: 30));
    await disposeApp(tester);
  });

  testWidgets('vertical marquee steps through the messages', (tester) async {
    await pumpApp(
      tester,
      const MyNoticeBar(
        content: ['first', 'second', 'third'],
        marquee: true,
        direction: Axis.vertical,
        interval: 500,
        speed: 100,
      ),
    );
    await tester.pump();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, 0);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(position.pixels, greaterThan(0));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    await disposeApp(tester);
  });

  testWidgets('changing the configuration restarts the marquee', (
    tester,
  ) async {
    var marquee = true;
    late StateSetter setState;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, set) {
          setState = set;
          return MyNoticeBar(content: _long, marquee: marquee, speed: 300);
        },
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    setState(() => marquee = false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Scrollable), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('rebuilding with equal props does not restart the marquee', (
    tester,
  ) async {
    late StateSetter setState;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, set) {
          setState = set;
          // Fresh, equal instances every build.
          return MyNoticeBar(
            content: [_long, 'second'],
            marquee: true,
            speed: 200,
            style: MyNoticeBarStyle(
              context: context,
              padding: const EdgeInsets.all(8),
            ),
            leading: Icon(Icons.info, color: Colors.red),
            trailing: Text('x'),
          );
        },
      ),
    );
    await tester.pump();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    for (var i = 0; i < 10; i++) {
      setState(() {});
      await tester.pump(const Duration(milliseconds: 100));
    }
    // About a second of scrolling at 200 px/s, not just the last 100 ms.
    expect(position.pixels, greaterThan(100));
    await tester.pump(const Duration(seconds: 30));
    await disposeApp(tester);
  });

  testWidgets('empty content renders nothing', (tester) async {
    await pumpApp(tester, const MyNoticeBar(prefixIcon: Icons.info));
    expect(find.byType(MyText), findsNothing);
    await disposeApp(tester);
  });
}
