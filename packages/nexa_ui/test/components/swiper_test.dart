import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Widget _page(BuildContext context, int index) => ColoredBox(
  color: Colors.blue,
  child: Center(child: Text('Page $index')),
);

Widget _box(Widget child, {double height = 200}) => Center(
  child: SizedBox(width: 400, height: height, child: child),
);

bool _visible(WidgetTester tester, String text) {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) return false;
  final rect = tester.getRect(finder.first);
  final box = tester.getRect(find.byType(MySwiper));
  return box.contains(rect.center);
}

void main() {
  testWidgets('dragging moves to the next page and reports the index', (
    tester,
  ) async {
    final indexes = <int>[];
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          loop: false,
          onIndexChanged: indexes.add,
          itemBuilder: _page,
        ),
      ),
    );
    expect(_visible(tester, 'Page 0'), isTrue);

    await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(indexes, [1]);
    expect(_visible(tester, 'Page 1'), isTrue);

    await tester.drag(find.byType(MySwiper), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(indexes, [1, 0]);
    await disposeApp(tester);
  });

  testWidgets('loop wraps from the first page back to the last', (
    tester,
  ) async {
    final indexes = <int>[];
    await pumpApp(
      tester,
      _box(
        MySwiper(itemCount: 3, onIndexChanged: indexes.add, itemBuilder: _page),
      ),
    );
    await tester.drag(find.byType(MySwiper), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(indexes, [2]);
    expect(_visible(tester, 'Page 2'), isTrue);
    await disposeApp(tester);
  });

  testWidgets('autoplay advances on its own and stops on dispose', (
    tester,
  ) async {
    final indexes = <int>[];
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          autoplay: true,
          autoplayDelay: 1000,
          onIndexChanged: indexes.add,
          pagination: const MySwiperPagination(
            builder: MySwiperPagination.dots,
          ),
          itemBuilder: _page,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(indexes, [1]);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(indexes, [1, 2]);

    // A user drag pauses autoplay until it ends.
    await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(indexes.last, 0);
    await disposeApp(tester);
  });

  testWidgets('tapping a page calls onTap with its index', (tester) async {
    final taps = <int>[];
    await pumpApp(
      tester,
      _box(MySwiper(itemCount: 3, onTap: taps.add, itemBuilder: _page)),
    );
    await tester.tap(find.byType(MySwiper));
    await tester.pump();
    expect(taps, [0]);
    await disposeApp(tester);
  });

  testWidgets('controller drives next, previous, move and autoplay', (
    tester,
  ) async {
    final controller = MySwiperController();
    addTearDown(controller.dispose);
    final indexes = <int>[];
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 4,
          controller: controller,
          onIndexChanged: indexes.add,
          autoplayDelay: 500,
          itemBuilder: _page,
        ),
      ),
    );

    final next = controller.next();
    await tester.pumpAndSettle();
    await next;
    expect(indexes, [1]);

    final previous = controller.previous();
    await tester.pumpAndSettle();
    await previous;
    expect(indexes, [1, 0]);

    final move = controller.move(3);
    await tester.pumpAndSettle();
    await move;
    expect(indexes.last, 3);

    final jump = controller.move(1, animation: false);
    await tester.pumpAndSettle();
    await jump;
    expect(indexes.last, 1);

    controller.startAutoplay();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(indexes.last, 2);
    controller.stopAutoplay();
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(indexes.last, 2);
    await disposeApp(tester);
  });

  testWidgets('MySwiperControl buttons move between pages', (tester) async {
    final indexes = <int>[];
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          loop: false,
          control: const MySwiperControl(),
          onIndexChanged: indexes.add,
          itemBuilder: _page,
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Next'));
    await tester.pumpAndSettle();
    expect(indexes, [1]);
    await tester.tap(find.bySemanticsLabel('Previous'));
    await tester.pumpAndSettle();
    expect(indexes, [1, 0]);
    await disposeApp(tester);
  });

  testWidgets('arrow pagination moves between pages', (tester) async {
    final indexes = <int>[];
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          loop: false,
          pagination: const MySwiperPagination(
            alignment: Alignment.center,
            builder: MySwiperPagination.controls,
          ),
          onIndexChanged: indexes.add,
          itemBuilder: _page,
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.arrow_forward_ios_outlined));
    await tester.pumpAndSettle();
    expect(indexes, [1]);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_outlined));
    await tester.pumpAndSettle();
    expect(indexes, [1, 0]);
    await disposeApp(tester);
  });

  testWidgets('fraction pagination shows the active page', (tester) async {
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 5,
          pagination: const MySwiperPagination(
            builder: MyFractionPagination(width: 80),
          ),
          itemBuilder: _page,
        ),
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text(' / 5'), findsOneWidget);
    await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    await disposeApp(tester);
  });

  final paginations = <String, MySwiperPlugin>{
    'dots': const MySwiperPagination(),
    'dotsBar': const MySwiperPagination(builder: MySwiperPagination.dotsBar),
    'controls': const MySwiperPagination(builder: MySwiperPagination.controls),
    'my pagination': const MySwiperPagination(),
    // The test font is wider than real fonts, so give the box room.
    'my fraction': const MySwiperPagination(
      builder: MyFractionPagination(width: 80),
    ),
    'custom': MySwiperCustomPagination(
      builder: (context, config) => Text('custom ${config.activeIndex}'),
    ),
  };
  for (final entry in paginations.entries) {
    for (final direction in Axis.values) {
      testWidgets('${entry.key} pagination, ${direction.name}', (tester) async {
        await pumpApp(
          tester,
          _box(
            MySwiper(
              itemCount: 4,
              scrollDirection: direction,
              pagination: entry.value,
              plugins: const [MySwiperControl()],
              itemBuilder: _page,
            ),
          ),
        );
        await tester.drag(
          find.byType(MySwiper),
          direction == Axis.horizontal
              ? const Offset(-300, 0)
              : const Offset(0, -150),
        );
        await tester.pumpAndSettle();
        expect(_visible(tester, 'Page 1'), isTrue);
        await disposeApp(tester);
      });
    }
  }

  testWidgets('outer pagination with SwiperPagination sits below', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 4,
          outer: true,
          viewportFraction: 0.75,
          transformer: MyPageTransformer.margin(),
          pagination: const MySwiperPagination(
            alignment: Alignment.center,
            builder: MySwiperPagination.dots,
          ),
          itemBuilder: _page,
        ),
      ),
    );
    await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
  });

  testWidgets('outer pagination accepts MySwiperPagination', (tester) async {
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 4,
          outer: true,
          pagination: const MySwiperPagination(),
          itemBuilder: _page,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
  });

  final transformers = <String, MySwiper Function()>{
    'scaleAndFade transformer': () => MySwiper(
      itemCount: 3,
      viewportFraction: 0.75,
      transformer: MyPageTransformer.scaleAndFade(),
      itemBuilder: _page,
    ),
    'custom MyPageTransformer': () => MySwiper(
      itemCount: 3,
      transformer: MyPageTransformer(fade: 0.5, scale: 0.5, margin: 2),
      itemBuilder: _page,
    ),
    'scale and fade arguments': () => MySwiper(
      itemCount: 2,
      loop: false,
      viewportFraction: 0.75,
      scale: 0.8,
      fade: 0.5,
      itemBuilder: _page,
    ),
    'children factory': () => MySwiper.children(
      pagination: const MySwiperPagination(),
      children: const [Text('Page 0'), Text('Page 1'), Text('Page 2')],
    ),
    'list factory': () => MySwiper.list(
      list: const ['a', 'b', 'c'],
      builder: (context, data, index) => Text('Page $index'),
    ),
    'stack layout': () => MySwiper(
      itemCount: 4,
      layout: MySwiperLayout.stack,
      itemWidth: 300,
      itemHeight: 150,
      itemBuilder: _page,
    ),
    'tinder layout': () => MySwiper(
      itemCount: 4,
      layout: MySwiperLayout.tinder,
      itemWidth: 300,
      itemHeight: 150,
      itemBuilder: _page,
    ),
    'custom layout': () => MySwiper(
      itemCount: 4,
      layout: MySwiperLayout.custom,
      itemWidth: 300,
      itemHeight: 150,
      customLayout: MySwiperCustomLayout(startIndex: -1, stateCount: 3)
          .addRotate([-0.5, 0.0, 0.5])
          .addTranslate([
            const Offset(-300, 0),
            Offset.zero,
            const Offset(300, 0),
          ])
          .addOpacity([0.5, 1, 0.5])
          .addScale([0.8, 1, 0.8], Alignment.center),
      itemBuilder: _page,
    ),
    'vertical stack layout': () => MySwiper(
      itemCount: 4,
      loop: false,
      layout: MySwiperLayout.stack,
      scrollDirection: Axis.vertical,
      itemWidth: 300,
      itemHeight: 150,
      itemBuilder: _page,
    ),
  };
  for (final entry in transformers.entries) {
    testWidgets('${entry.key} builds and swipes', (tester) async {
      await pumpApp(tester, _box(entry.value()));
      // Custom layouts measure themselves after the first frame.
      await tester.pump();
      expect(find.text('Page 0'), findsWidgets);
      await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(MySwiper), const Offset(0, -100));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(MySwiper), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    });
  }

  testWidgets('custom layouts follow the controller', (tester) async {
    final controller = MySwiperController();
    addTearDown(controller.dispose);
    final indexes = <int>[];
    for (final layout in [MySwiperLayout.stack, MySwiperLayout.tinder]) {
      await pumpApp(
        tester,
        _box(
          MySwiper(
            key: ValueKey(layout),
            itemCount: 4,
            layout: layout,
            itemWidth: 300,
            itemHeight: 150,
            controller: controller,
            onIndexChanged: indexes.add,
            itemBuilder: _page,
          ),
        ),
      );
      await tester.pump();
      final next = controller.next();
      await tester.pumpAndSettle();
      await next;
      final previous = controller.previous();
      await tester.pumpAndSettle();
      await previous;
      await tester.drag(find.byType(MySwiper), const Offset(-250, 0));
      await tester.pumpAndSettle();
      await disposeApp(tester);
    }
    expect(indexes, [1, 0, 1, 1, 0, 1]);
  });

  for (final layout in [
    MyPageIndicatorLayout.slide,
    MyPageIndicatorLayout.worm,
    MyPageIndicatorLayout.color,
    MyPageIndicatorLayout.scale,
    MyPageIndicatorLayout.drop,
    MyPageIndicatorLayout.none,
  ]) {
    testWidgets('page indicator ${layout.name} follows the pages', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _box(
          MySwiper(
            itemCount: 3,
            loop: false,
            indicatorLayout: layout,
            pagination: const MySwiperPagination(
              builder: MySwiperPagination.dots,
            ),
            itemBuilder: _page,
          ),
        ),
      );
      await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      expect(_visible(tester, 'Page 1'), isTrue);
      await disposeApp(tester);
    });
  }

  testWidgets('changing index or item count rebuilds the page controller', (
    tester,
  ) async {
    Widget build(int count, int index) =>
        _box(MySwiper(itemCount: count, index: index, itemBuilder: _page));
    await pumpApp(tester, build(3, 0));
    await tester.pumpWidget(buildTestApp(build(5, 2)));
    await tester.pumpAndSettle();
    expect(_visible(tester, 'Page 2'), isTrue);
    await tester.pumpWidget(
      buildTestApp(
        _box(
          MySwiper(
            itemCount: 5,
            index: 2,
            layout: MySwiperLayout.stack,
            itemWidth: 300,
            itemHeight: 150,
            itemBuilder: _page,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });
}
