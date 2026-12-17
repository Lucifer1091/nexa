import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Widget _tabs({
  int length = 3,
  ValueChanged<int>? onTap,
  MyTabIndicator Function(BuildContext)? indicator,
  bool scrollable = false,
  List<MyTab>? tabs,
  bool swipe = false,
}) {
  final items =
      tabs ?? [for (var i = 0; i < length; i++) MyTab(text: 'Tab $i')];
  return DefaultTabController(
    length: items.length,
    child: Builder(
      builder: (context) => Column(
        children: [
          MyTabBar(
            tabs: items,
            onTap: onTap,
            isScrollable: scrollable,
            indicator: indicator?.call(context),
          ),
          Expanded(
            child: MyTabView(
              enableSwipe: swipe,
              children: [
                for (var i = 0; i < items.length; i++)
                  Center(child: Text('Page $i')),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('tapping a tab calls onTap and switches the view', (
    tester,
  ) async {
    final taps = <int>[];
    await pumpApp(tester, _tabs(onTap: taps.add));
    expect(find.text('Page 0'), findsOneWidget);

    await tester.tap(find.text('Tab 2'));
    await tester.pumpAndSettle();

    expect(taps, [2]);
    expect(find.text('Page 2'), findsOneWidget);
    expect(find.text('Page 0'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('a disabled tab ignores taps', (tester) async {
    final taps = <int>[];
    await pumpApp(
      tester,
      _tabs(
        onTap: taps.add,
        tabs: const [
          MyTab(text: 'On'),
          MyTab(text: 'Off', enabled: false),
        ],
      ),
    );
    await tester.tap(find.text('Off'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(taps, isEmpty);
    expect(find.text('Page 0'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('swipe is disabled by default and enabled on request', (
    tester,
  ) async {
    await pumpApp(tester, _tabs());
    await tester.fling(find.text('Page 0'), const Offset(-600, 0), 2000);
    await tester.pumpAndSettle();
    expect(find.text('Page 0'), findsOneWidget);
    await disposeApp(tester);

    await pumpApp(tester, _tabs(swipe: true));
    await tester.fling(find.text('Page 0'), const Offset(-600, 0), 2000);
    await tester.pumpAndSettle();
    expect(find.text('Page 1'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('scrollable tab bar scrolls to a far tab', (tester) async {
    final taps = <int>[];
    await pumpApp(tester, _tabs(length: 16, scrollable: true, onTap: taps.add));
    await tester.drag(find.text('Tab 3'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tab 9'));
    await tester.pumpAndSettle();
    expect(taps, [9]);
    expect(find.text('Page 9'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('icon, badge, child and size variants render', (tester) async {
    await pumpApp(
      tester,
      _tabs(
        tabs: const [
          MyTab(text: 'Icon', iconData: Icons.home, size: MyTabSize.large),
          MyTab(icon: Icon(Icons.star)),
          MyTab(
            text: 'Badge',
            textMargin: EdgeInsets.only(right: 10),
            badge: MyBadgeConfig(badge: MyBadge(MyBadgeType.message, count: 8)),
          ),
          MyTab(text: 'Dot', badge: MyBadgeConfig()),
          MyTab(child: Text('Child')),
        ],
      ),
    );
    expect(find.text('Icon'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Child'), findsOneWidget);
    await tester.tap(find.text('Child'));
    await tester.pumpAndSettle();
    expect(find.text('Page 4'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('labelStyle and unselectedLabelStyle reach the tab text', (
    tester,
  ) async {
    TextStyle style(String text) =>
        tester.renderObject<RenderParagraph>(find.text(text)).text.style!;
    await pumpApp(
      tester,
      DefaultTabController(
        length: 2,
        child: MyTabBar(
          labelStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w300,
          ),
          labelColor: Colors.red,
          tabs: const [
            MyTab(text: 'A'),
            MyTab(text: 'B'),
          ],
        ),
      ),
    );
    expect(style('A').fontSize, 20);
    expect(style('A').fontWeight, FontWeight.w700);
    expect(style('A').color, isSameColorAs(Colors.red));
    expect(style('B').fontSize, 12);
    expect(style('B').fontWeight, FontWeight.w300);
    await disposeApp(tester);
  });

  testWidgets('the default tab styles keep the size and set the weight', (
    tester,
  ) async {
    TextStyle style(String text) =>
        tester.renderObject<RenderParagraph>(find.text(text)).text.style!;
    await pumpApp(
      tester,
      _tabs(
        tabs: const [
          MyTab(text: 'Large', size: MyTabSize.large),
          MyTab(text: 'Small'),
        ],
      ),
    );
    expect(style('Large').fontSize, 16);
    expect(style('Large').fontWeight, FontWeight.w600);
    expect(style('Small').fontSize, 14);
    expect(style('Small').fontWeight, FontWeight.w400);
    await disposeApp(tester);
  });

  testWidgets('an icon-only tab can be built from iconData', (tester) async {
    await pumpApp(tester, _tabs(tabs: [MyTab(iconData: Icons.star)]));
    expect(find.byIcon(Icons.star), findsOneWidget);
    // iconData counts as an icon for the preferred height too.
    expect(
      const MyTab(iconData: Icons.star).preferredSize,
      const Tab(icon: Icon(Icons.star)).preferredSize,
    );
    expect(
      const MyTab(text: 'A', iconData: Icons.star).preferredSize,
      const Tab(text: 'A', icon: Icon(Icons.star)).preferredSize,
    );
    expect(const MyTab(iconData: Icons.star).icon, isA<Icon>());
    await disposeApp(tester);
  });

  final indicators = <String, MyTabIndicator Function(BuildContext)>{
    'line normal gradient': (c) => MyTabIndicator(
      c,
      gradient: const [Colors.red, Colors.blue],
      size: MyTabIndicatorSize.normal,
    ),
    'line full': (c) => MyTabIndicator(c, size: MyTabIndicatorSize.full),
    'line top': (c) => MyTabIndicator(c, position: MyTabIndicatorPosition.top),
    'line center': (c) =>
        MyTabIndicator(c, position: MyTabIndicatorPosition.center),
    'dot': (c) => MyTabIndicator(c, type: MyTabIndicatorType.dot),
    'material full': (c) => MyTabIndicator(
      c,
      type: MyTabIndicatorType.material,
      size: MyTabIndicatorSize.full,
    ),
    'material gradient': (c) => MyTabIndicator(
      c,
      type: MyTabIndicatorType.material,
      gradient: const [Colors.red, Colors.blue],
      size: MyTabIndicatorSize.normal,
    ),
    'material tiny': (c) => MyTabIndicator(
      c,
      type: MyTabIndicatorType.material,
      size: MyTabIndicatorSize.tiny,
    ),
    'capsule': (c) => MyTabIndicator(c, type: MyTabIndicatorType.capsule),
    'capsule stroke': (c) => MyTabIndicator(
      c,
      type: MyTabIndicatorType.capsule,
      style: PaintingStyle.stroke,
    ),
    'none': (c) => MyTabIndicator(c, type: MyTabIndicatorType.none),
  };
  for (final entry in indicators.entries) {
    testWidgets('indicator ${entry.key} paints and animates', (tester) async {
      await pumpApp(tester, _tabs(indicator: entry.value));
      await tester.tap(find.text('Tab 1'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    });
  }

  group('MyTabBar prop updates', () {
    CustomPainter? indicatorPainter(WidgetTester tester) => tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(MyTabBar),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((p) => p.painter)
        .firstWhere((p) => p.runtimeType.toString() == '_IndicatorPainter');

    testWidgets('indicators built with equal values are equal', (tester) async {
      late BuildContext context;
      await pumpApp(
        tester,
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      );
      MyTabIndicator build() => MyTabIndicator(
        context,
        type: MyTabIndicatorType.material,
        gradient: [Colors.red, Colors.blue],
      );
      expect(build(), build());
      expect(build().hashCode, build().hashCode);
      expect(build(), isNot(build().copyWith(radius: 3)));
      expect(MyTabIndicator(context), isNot(build()));
      await disposeApp(tester);
    });

    testWidgets('a parent rebuild keeps the indicator painter', (tester) async {
      Widget build() => _tabs(
        indicator: (c) =>
            MyTabIndicator(c, gradient: [Colors.red, Colors.blue]),
      );
      await pumpApp(tester, build());
      final before = indicatorPainter(tester);
      await tester.pumpWidget(buildTestApp(build()));
      await tester.pump();
      expect(indicatorPainter(tester), same(before));

      // The default indicator is also stable.
      await tester.pumpWidget(buildTestApp(_tabs()));
      final defaults = indicatorPainter(tester);
      await tester.pumpWidget(buildTestApp(_tabs()));
      expect(indicatorPainter(tester), same(defaults));
      await disposeApp(tester);
    });

    testWidgets('the bar fills its parent and ignores non-size media', (
      tester,
    ) async {
      final child = Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 300, height: 400, child: _tabs()),
      );
      Widget build(EdgeInsets padding) => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(padding: padding),
          child: child,
        ),
      );
      await pumpApp(tester, build(EdgeInsets.zero), size: const Size(800, 600));
      expect(tester.getSize(find.byType(MyTabBar)).width, 300);

      // Only the screen size matters to the bar: a padding or keyboard change
      // must not rebuild it.
      final rebuilt = <Widget>[];
      debugOnRebuildDirtyWidget = (element, _) => rebuilt.add(element.widget);
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      await tester.pumpWidget(buildTestApp(build(const EdgeInsets.all(10))));
      debugOnRebuildDirtyWidget = null;
      expect(rebuilt.whereType<MyTabBar>(), isEmpty);

      // In an unbounded parent the bar is as wide as the screen.
      await tester.pumpWidget(
        buildTestApp(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DefaultTabController(
              length: 2,
              child: MyTabBar(
                tabs: [
                  MyTab(text: 'Tab 0'),
                  MyTab(text: 'Tab 1'),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(MyTabBar)).width, 800);
      await disposeApp(tester);
    });
  });

  testWidgets(
    'an icon-and-label tab makes the bar tall enough for every label',
    (tester) async {
      await pumpApp(
        tester,
        DefaultTabController(
          length: 2,
          child: MyTabBar(
            tabs: const [
              MyTab(text: 'Home', iconData: Icons.home),
              MyTab(text: 'Plain'),
            ],
          ),
        ),
      );
      // The text-only tab is padded to the 72 height of the icon tab; in a 48
      // bar that padding squeezed its label to a few pixels. The bar adds its
      // 0.5 divider below the tabs.
      expect(tester.getSize(find.byType(MyTabBar)).height, 72.5);
      expect(
        tester.getSize(find.text('Plain')).height,
        tester.getSize(find.text('Home')).height,
      );
      await disposeApp(tester);
    },
  );
}
