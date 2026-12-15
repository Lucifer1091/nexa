import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Widget _page(BuildContext context, int index) => ColoredBox(
  color: Colors.blue,
  child: Center(child: Text('Page $index')),
);

Widget _box(Widget child) =>
    Center(child: SizedBox(width: 400, height: 200, child: child));

/// Whether the page labelled [text] is centred in the swiper.
bool _centered(WidgetTester tester, String text) {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) return false;
  final rect = tester.getRect(finder.first);
  final box = tester.getRect(find.byType(MySwiper));
  return (rect.center.dx - box.center.dx).abs() < 1;
}

MySwiper _stack({
  required MySwiperController controller,
  required List<int> indexes,
  int itemCount = 5,
  int? index,
  MySwiperLayout layout = MySwiperLayout.stack,
  Axis scrollDirection = Axis.horizontal,
  bool loop = true,
}) {
  return MySwiper(
    layout: layout,
    itemCount: itemCount,
    index: index,
    loop: loop,
    itemWidth: 300,
    itemHeight: 150,
    scrollDirection: scrollDirection,
    controller: controller,
    onIndexChanged: indexes.add,
    customLayout: MySwiperCustomLayout(
      startIndex: -1,
      stateCount: 3,
    )..addTranslate([const Offset(-300, 0), Offset.zero, const Offset(300, 0)]),
    itemBuilder: _page,
  );
}

void main() {
  group('custom layouts', () {
    for (final layout in [
      MySwiperLayout.stack,
      MySwiperLayout.tinder,
      MySwiperLayout.custom,
    ]) {
      testWidgets('$layout starts at and follows index', (tester) async {
        final controller = MySwiperController();
        addTearDown(controller.dispose);
        final indexes = <int>[];
        var index = 2;
        late StateSetter rebuild;
        await pumpApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return _box(
                _stack(
                  controller: controller,
                  indexes: indexes,
                  index: index,
                  layout: layout,
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();
        final next = controller.next();
        await tester.pumpAndSettle();
        await next;
        expect(indexes, [3]);

        rebuild(() => index = 0);
        await tester.pumpAndSettle();
        final again = controller.next();
        await tester.pumpAndSettle();
        await again;
        expect(indexes, [3, 1]);
        await disposeApp(tester);
      });

      testWidgets('$layout supports controller.move', (tester) async {
        final controller = MySwiperController();
        addTearDown(controller.dispose);
        final indexes = <int>[];
        await pumpApp(
          tester,
          _box(
            _stack(controller: controller, indexes: indexes, layout: layout),
          ),
        );
        await tester.pumpAndSettle();
        final move = controller.move(3);
        await tester.pumpAndSettle();
        await move;
        expect(tester.takeException(), isNull);
        expect(indexes, [3]);
        final next = controller.next();
        await tester.pumpAndSettle();
        await next;
        expect(indexes, [3, 4]);
        await disposeApp(tester);
      });
    }

    testWidgets('an empty STACK swiper builds and ignores input', (
      tester,
    ) async {
      final controller = MySwiperController();
      addTearDown(controller.dispose);
      final indexes = <int>[];
      await pumpApp(
        tester,
        _box(_stack(controller: controller, indexes: indexes, itemCount: 0)),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
      await tester.pumpAndSettle();
      final next = controller.next();
      await tester.pumpAndSettle();
      await next;
      expect(tester.takeException(), isNull);
      expect(indexes, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('a vertical drag is measured against the height', (
      tester,
    ) async {
      final controller = MySwiperController();
      addTearDown(controller.dispose);
      final indexes = <int>[];
      await pumpApp(
        tester,
        _box(
          _stack(
            controller: controller,
            indexes: indexes,
            scrollDirection: Axis.vertical,
          ),
        ),
      );
      await tester.pumpAndSettle();
      // 120px of a 200px high swiper is past the threshold; measured against
      // the 400px width it would not be. Slow, so velocity does not count.
      await tester.timedDrag(
        find.byType(MySwiper),
        const Offset(0, -120),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(indexes, [1]);
      await disposeApp(tester);
    });

    testWidgets('TINDER rotates the next card by degrees', (tester) async {
      final controller = MySwiperController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        _box(
          _stack(
            controller: controller,
            indexes: [],
            layout: MySwiperLayout.tinder,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final angles = tester
          .widgetList<Transform>(find.byType(Transform))
          .map(
            (t) => math.atan2(t.transform.storage[1], t.transform.storage[0]),
          )
          .toList();
      expect(
        angles.any((a) => (a - 20 * math.pi / 180).abs() < 1e-6),
        isTrue,
        reason: 'angles: $angles',
      );
      await disposeApp(tester);
    });
  });

  group('autoplay', () {
    testWidgets('stays stopped after stopAutoplay and a drag', (tester) async {
      final controller = MySwiperController();
      addTearDown(controller.dispose);
      final indexes = <int>[];
      await pumpApp(
        tester,
        _box(
          MySwiper(
            itemCount: 4,
            autoplay: true,
            autoplayDelay: 500,
            controller: controller,
            onIndexChanged: indexes.add,
            itemBuilder: _page,
          ),
        ),
      );
      controller.stopAutoplay();
      await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(indexes, [1]);
      final next = controller.next();
      await tester.pumpAndSettle();
      await next;
      expect(indexes, [1, 2]);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(indexes, [1, 2]);
      await disposeApp(tester);
    });

    testWidgets('resumes after a drag paused it', (tester) async {
      final indexes = <int>[];
      await pumpApp(
        tester,
        _box(
          MySwiper(
            itemCount: 4,
            autoplay: true,
            autoplayDelay: 500,
            onIndexChanged: indexes.add,
            itemBuilder: _page,
          ),
        ),
      );
      await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(indexes, [1]);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(indexes, [1, 2]);
      await disposeApp(tester);
    });
  });

  testWidgets('rapid next calls complete every future', (tester) async {
    final controller = MySwiperController();
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      _box(MySwiper(itemCount: 4, controller: controller, itemBuilder: _page)),
    );
    var firstDone = false;
    unawaited(controller.next().then((_) => firstDone = true));
    final second = controller.next();
    await tester.pumpAndSettle();
    await second;
    expect(firstDone, isTrue);
    await disposeApp(tester);
  });

  group('page controller', () {
    testWidgets('a controlled index does not cut off the drag', (tester) async {
      var index = 0;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => _box(
            MySwiper(
              itemCount: 4,
              loop: false,
              index: index,
              onIndexChanged: (i) => setState(() => index = i),
              itemBuilder: _page,
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(MySwiper));
      final gesture = await tester.startGesture(box.center);
      await gesture.moveBy(const Offset(-20, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-250, 0));
      await tester.pump();
      // Past the middle, so the parent has been told about page 1.
      expect(index, 1);
      await tester.pump();
      await tester.pump();
      // Page 1 still follows the finger instead of snapping into place.
      final page1 = tester.getRect(find.text('Page 1')).center.dx;
      expect(page1 - box.center.dx, greaterThan(100));

      await gesture.moveBy(const Offset(-50, 0));
      await tester.pump();
      expect(
        tester.getRect(find.text('Page 1')).center.dx,
        closeTo(page1 - 50, 1),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(index, 1);
      expect(_centered(tester, 'Page 1'), isTrue);
      await disposeApp(tester);
    });

    testWidgets('a programmatic index change animates there', (tester) async {
      var index = 0;
      late StateSetter rebuild;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return _box(
              MySwiper(
                itemCount: 4,
                index: index,
                duration: 300,
                itemBuilder: _page,
              ),
            );
          },
        ),
      );
      rebuild(() => index = 2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_centered(tester, 'Page 2'), isFalse);
      await tester.pumpAndSettle();
      expect(_centered(tester, 'Page 2'), isTrue);
      await disposeApp(tester);
    });

    for (final loop in [false, true]) {
      testWidgets('appending items keeps the current page (loop: $loop)', (
        tester,
      ) async {
        var count = 3;
        late StateSetter rebuild;
        await pumpApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return _box(
                MySwiper(itemCount: count, loop: loop, itemBuilder: _page),
              );
            },
          ),
        );
        await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
        await tester.pumpAndSettle();
        expect(_centered(tester, 'Page 1'), isTrue);

        rebuild(() => count = 5);
        await tester.pumpAndSettle();
        expect(_centered(tester, 'Page 1'), isTrue);

        await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
        await tester.pumpAndSettle();
        expect(_centered(tester, 'Page 2'), isTrue);

        // Removing items clamps to the last remaining page.
        rebuild(() => count = 2);
        await tester.pumpAndSettle();
        expect(_centered(tester, 'Page 1'), isTrue);
        await disposeApp(tester);
      });
    }

    testWidgets('an unchanged index does not snap back on rebuild', (
      tester,
    ) async {
      late StateSetter rebuild;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return _box(
              MySwiper.children(
                children: [for (var i = 0; i < 3; i++) _page(context, i)],
              ),
            );
          },
        ),
      );
      await tester.drag(find.byType(MySwiper), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(_centered(tester, 'Page 1'), isTrue);
      rebuild(() {});
      await tester.pumpAndSettle();
      expect(_centered(tester, 'Page 1'), isTrue);
      await disposeApp(tester);
    });
  });
}
