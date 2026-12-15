import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:nexa_ui/src/widgets/lists/reorderable_grid_view/src/drag_info.dart';

import '../support/pump.dart';

class _ReorderDemo extends StatefulWidget {
  const _ReorderDemo({required this.onReorder, this.sliver = false});

  final ReorderCallback onReorder;
  final bool sliver;

  @override
  State<_ReorderDemo> createState() => _ReorderDemoState();
}

class _ReorderDemoState extends State<_ReorderDemo> {
  final List<String> items = List.generate(4, (i) => 'Card $i');

  void _reorder(int oldIndex, int newIndex) {
    widget.onReorder(oldIndex, newIndex);
    setState(() {
      final item = items.removeAt(oldIndex);
      items.insert(newIndex, item);
    });
  }

  Widget _item(String label) => Container(
    key: ValueKey(label),
    color: const Color(0xFF2196F3),
    child: Center(child: Text(label)),
  );

  @override
  Widget build(BuildContext context) {
    if (widget.sliver) {
      return CustomScrollView(
        slivers: [
          MyReorderableSliverGridView.count(
            crossAxisCount: 2,
            dragStartDelay: Duration.zero,
            onReorder: _reorder,
            header: const [Text('header')],
            footer: const [Text('footer')],
            children: [for (final item in items) _item(item)],
          ),
        ],
      );
    }
    return SizedBox(
      width: 400,
      height: 400,
      child: MyReorderableGridView.builder(
        itemCount: items.length,
        dragStartDelay: Duration.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
        ),
        onReorder: _reorder,
        itemBuilder: (context, index) => _item(items[index]),
      ),
    );
  }
}

/// Like [pumpApp] but places [child] inside the app's Navigator, so widgets
/// that insert overlay entries (drag proxies) find an [Overlay].
Future<void> _pumpRouted(WidgetTester tester, Widget child) =>
    pumpApp(tester, child, size: const Size(800, 800));

/// A [MyReorderableGridView.builder] over [items]; changing [items] rebuilds
/// the grid (also mid-drag).
Widget _notifierGrid(
  ValueNotifier<List<String>> items, {
  required ReorderCallback onReorder,
  Axis scrollDirection = Axis.vertical,
  int crossAxisCount = 2,
  ScrollController? controller,
  MyDragWidgetBuilder? dragWidgetBuilder,
  bool count = false,
}) {
  Widget item(String label) => Container(
    key: ValueKey(label),
    color: const Color(0xFF2196F3),
    child: Center(child: Text(label)),
  );
  return Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 400,
      height: 400,
      child: ValueListenableBuilder<List<String>>(
        valueListenable: items,
        builder: (context, list, _) => count
            ? MyReorderableGridView.count(
                crossAxisCount: crossAxisCount,
                dragStartDelay: Duration.zero,
                onReorder: onReorder,
                children: [for (final label in list) item(label)],
              )
            : MyReorderableGridView.builder(
                itemCount: list.length,
                dragStartDelay: Duration.zero,
                scrollDirection: scrollDirection,
                controller: controller,
                dragWidgetBuilder: dragWidgetBuilder,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                ),
                onReorder: onReorder,
                itemBuilder: (context, index) => item(list[index]),
              ),
      ),
    ),
  );
}

/// Starts a drag on [from] and moves it by [by] in [steps] steps.
Future<TestGesture> _dragBy(
  WidgetTester tester,
  Offset from,
  Offset by, {
  int steps = 5,
}) async {
  final gesture = await tester.startGesture(from);
  await tester.pump(const Duration(milliseconds: 50));
  for (var i = 1; i <= steps; i++) {
    await gesture.moveTo(from + by * (i / steps));
    await tester.pump(const Duration(milliseconds: 50));
  }
  return gesture;
}

void main() {
  group('MyBulletList', () {
    testWidgets('renders every symbol type', (tester) async {
      await pumpApp(
        tester,
        const Column(
          children: [
            MyBulletList(children: [Text('a'), Text('b')]),
            MyBulletList(
              symbolType: MySymbolType.numbered,
              prefixText: '#',
              children: [Text('one'), Text('two')],
            ),
            MyBulletList(
              symbolType: MySymbolType.custom,
              customSymbol: Icon(Icons.star),
              children: [Text('c')],
            ),
            MyBulletList(),
          ],
        ),
      );
      expect(find.text('a'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.textContaining('1'), findsWidgets);
      await disposeApp(tester);
    });
  });

  group('MyListView / MyGridView', () {
    testWidgets('list renders header, items, separators, footer', (
      tester,
    ) async {
      await pumpApp(
        tester,
        SizedBox(
          height: 600,
          child: MyListView<String>(
            items: const ['A', 'B', 'C'],
            header: const Text('header'),
            footer: const Text('footer'),
            paginationWidget: const Text('loading'),
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (index, item) => Text('$index:$item'),
          ),
        ),
      );
      expect(find.text('header'), findsOneWidget);
      expect(find.text('0:A'), findsOneWidget);
      expect(find.text('2:C'), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(2));
      expect(find.text('footer'), findsOneWidget);
      expect(find.text('loading'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('plain list without slots', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          height: 400,
          child: MyListView<int>(
            items: const [1, 2],
            itemExtent: 40,
            padding: const EdgeInsets.all(8),
            itemBuilder: (index, item) => Text('item $item'),
          ),
        ),
      );
      expect(find.text('item 2'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('grid renders header, items and footer', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          height: 600,
          child: MyGridView<String>(
            items: const ['A', 'B', 'C', 'D'],
            padding: const EdgeInsets.all(8),
            header: const Text('header'),
            footer: const Text('footer'),
            paginationWidget: const Text('loading'),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3,
            ),
            itemBuilder: (index, item) => Text('$index:$item'),
          ),
        ),
      );
      expect(find.text('header'), findsOneWidget);
      expect(find.text('3:D'), findsOneWidget);
      expect(find.text('footer'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyPageIndicator', () {
    testWidgets('tapping a dot reports its index', (tester) async {
      int? tapped;
      await pumpApp(
        tester,
        Center(
          child: MyPageIndicator(
            length: 4,
            currentIndex: 1,
            width: 20,
            height: 20,
            onTap: (i) => tapped = i,
          ),
        ),
      );
      final dots = find.descendant(
        of: find.byType(MyPageIndicator),
        matching: find.byType(AnimatedContainer),
      );
      expect(dots, findsNWidgets(4));
      await tester.tap(dots.at(3));
      await tester.pump();
      expect(tapped, 3);
      await disposeApp(tester);
    });

    testWidgets('shrunk indicator and empty length', (tester) async {
      await pumpApp(
        tester,
        const Column(
          children: [
            MyPageIndicator(length: 3, currentIndex: 9, shrinkIndicator: true),
            MyPageIndicator(length: 0, currentIndex: 0),
          ],
        ),
      );
      expect(find.byType(MyPageIndicator), findsNWidgets(2));
      await disposeApp(tester);
    });
  });

  group('MyTimerPageIndicator', () {
    testWidgets('auto-plays to the next step and wraps around', (tester) async {
      final steps = <int>[];
      await pumpApp(
        tester,
        Center(
          child: MyTimerPageIndicator(
            totalLength: 2,
            durationInSeconds: 1,
            onStepChanged: steps.add,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(steps, isEmpty);
      await tester.pump(const Duration(milliseconds: 600));
      expect(steps, [1]);
      await tester.pump(const Duration(seconds: 1));
      expect(steps, [1, 0]);

      // Pausing the app stops the timer; resuming continues it.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 3));
      expect(steps, [1, 0]);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(steps, [1, 0, 1]);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await disposeApp(tester);
    });

    testWidgets('without autoPlay it stays on the first step', (tester) async {
      final steps = <int>[];
      await pumpApp(
        tester,
        Center(
          child: MyTimerPageIndicator(
            totalLength: 3,
            durationInSeconds: 1,
            autoPlay: false,
            onStepChanged: steps.add,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      expect(steps, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('handles zero length and reacts to autoPlay changes', (
      tester,
    ) async {
      final steps = <int>[];
      Widget build({required int length, required bool autoPlay}) => Center(
        child: MyTimerPageIndicator(
          totalLength: length,
          durationInSeconds: 1,
          autoPlay: autoPlay,
          onStepChanged: steps.add,
        ),
      );
      await pumpApp(tester, build(length: 0, autoPlay: true));
      await tester.pump(const Duration(milliseconds: 2500));
      expect(tester.takeException(), isNull);
      expect(steps, isEmpty);

      await tester.pumpWidget(buildTestApp(build(length: 3, autoPlay: false)));
      await tester.pump(const Duration(seconds: 2));
      expect(steps, isEmpty);

      await tester.pumpWidget(buildTestApp(build(length: 3, autoPlay: true)));
      await tester.pump(const Duration(milliseconds: 1100));
      expect(steps, [1]);

      await tester.pumpWidget(buildTestApp(build(length: 3, autoPlay: false)));
      await tester.pump(const Duration(seconds: 3));
      expect(steps, [1]);
      await disposeApp(tester);
    });
  });

  group('MyStoryboard', () {
    MyStoryBuilder story(String label) =>
        (BuildContext context, AnimationController c, double h) =>
            Center(child: Text(label));

    testWidgets('auto-plays through stories and calls onEnd', (tester) async {
      var ended = 0;
      await pumpApp(
        tester,
        MyStoryboard(
          storyDuration: const Duration(seconds: 1),
          header: const PreferredSize(
            preferredSize: Size.fromHeight(20),
            child: Text('header'),
          ),
          stories: [story('one'), story('two')],
          onEnd: () => ended++,
        ),
        size: const Size(400, 800),
      );
      expect(find.text('one'), findsOneWidget);
      expect(find.text('header'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.text('two'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(ended, 1);
      await disposeApp(tester);
    });

    testWidgets('tapping right/left halves navigates', (tester) async {
      await pumpApp(
        tester,
        MyStoryboard(
          autoPlay: false,
          stories: [story('one'), story('two'), story('three')],
        ),
        size: const Size(400, 800),
      );
      await tester.tapAt(const Offset(350, 400));
      await tester.pump();
      expect(find.text('two'), findsOneWidget);
      await tester.tapAt(const Offset(50, 400));
      await tester.pump();
      expect(find.text('one'), findsOneWidget);

      // Long press pauses, release resumes.
      final gesture = await tester.startGesture(const Offset(200, 400));
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.up();
      await tester.pump();
      await disposeApp(tester);
    });
  });

  group('MyIndexedStack', () {
    testWidgets('switches the visible child when index changes', (
      tester,
    ) async {
      Widget build(int index) => MyIndexedStack(
        index: index,
        children: const [Text('first'), Text('second'), Text('third')],
      );
      await pumpApp(tester, build(0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('first'), findsOneWidget);
      expect(find.text('second'), findsNothing);

      await tester.pumpWidget(buildTestApp(build(2)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('third'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('external controller drives pages and caching', (tester) async {
      final controller = MyIndexedStackController(
        totalPages: 5,
        maxCachedPages: 2,
        preloadIndexes: const [4],
        removableIndexes: const [3],
      );
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        MyIndexedStack(
          controller: controller,
          animate: false,
          children: [for (var i = 0; i < 5; i++) Text('page $i')],
        ),
      );
      expect(find.text('page 0'), findsOneWidget);
      expect(controller.isLoaded(4), isTrue);
      expect(controller.canGoBack, isFalse);

      controller.jumpTo(1);
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.currentIndex, 1);
      expect(controller.canGoBack, isTrue);
      expect(find.text('page 1'), findsOneWidget);

      controller.jumpTo(2);
      controller.jumpTo(3);
      await tester.pump();
      // At most maxCachedPages besides protected (current + preload).
      expect(controller.loadedIndexes.contains(4), isTrue);
      expect(controller.loadedIndexes.contains(3), isTrue);

      controller.preloadPage(0);
      controller.preloadAdjacentPages(2);
      controller.disposePage(0);
      expect(controller.isLoaded(0), isFalse);
      controller.disposePages([1, 2]);
      controller.didHaveMemoryPressure();
      controller.reset();
      await tester.pump();
      // reset() drops the cache but keeps the current and preloaded pages.
      expect(controller.currentIndex, 3);
      expect(controller.loadedIndexes, {3, 4});
      await disposeApp(tester);
    });

    testWidgets('swaps internal controller when children change', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const MyIndexedStack(index: 1, children: [Text('a'), Text('b')]),
      );
      await tester.pumpWidget(
        buildTestApp(
          const MyIndexedStack(
            index: 0,
            duration: Duration(milliseconds: 100),
            children: [Text('a'), Text('b'), Text('c')],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('a'), findsOneWidget);
      await disposeApp(tester);
    });

    test('keeps visited pages unless disposeUnused is set', () {
      final keep = MyIndexedStackController(totalPages: 5);
      addTearDown(keep.dispose);
      for (var i = 1; i <= 3; i++) {
        keep.jumpTo(i);
      }
      expect(keep.loadedIndexes, {0, 1, 2, 3});

      final evict = MyIndexedStackController(
        totalPages: 5,
        disposeUnused: true,
      );
      addTearDown(evict.dispose);
      for (var i = 1; i <= 3; i++) {
        evict.jumpTo(i);
      }
      expect(evict.loadedIndexes, {1, 2, 3});
    });

    testWidgets('keeps loaded pages when the number of children changes', (
      tester,
    ) async {
      Widget build(int index, int count) => MyIndexedStack(
        index: index,
        animate: false,
        children: [for (var i = 0; i < count; i++) Text('p$i')],
      );
      await pumpApp(tester, build(0, 3));
      await tester.pumpWidget(buildTestApp(build(2, 3)));
      await tester.pump();
      expect(find.text('p0', skipOffstage: false), findsOneWidget);

      await tester.pumpWidget(buildTestApp(build(2, 4)));
      await tester.pump();
      expect(find.text('p0', skipOffstage: false), findsOneWidget);
      expect(find.text('p2'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyMarqueeWidget', () {
    testWidgets('scrolls overflowing content back and forth', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 200,
          height: 40,
          child: MyMarqueeWidget(
            animationDuration: const Duration(milliseconds: 500),
            backDuration: const Duration(milliseconds: 500),
            pauseDuration: const Duration(milliseconds: 100),
            child: Row(
              children: [for (var i = 0; i < 10; i++) Text('label $i  ')],
            ),
          ),
        ),
      );
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
      expect(scrollable.position.pixels, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 1200));
      await disposeApp(tester);
    });

    testWidgets('one-direction marquee jumps back', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 40,
          child: MyMarqueeWidget(
            marqueedirection: MyMarqueeDirection.oneDirection,
            animationDuration: const Duration(milliseconds: 300),
            pauseDuration: const Duration(milliseconds: 100),
            child: Row(children: [for (var i = 0; i < 8; i++) Text('x$i  ')]),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 2000));
      await disposeApp(tester);
    });
  });

  group('MyOverflowableStack', () {
    testWidgets('overflowing child still receives taps', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: MyOverflowableStack(
            children: [
              const SizedBox(width: 50, height: 50),
              Positioned(
                left: 60,
                top: 0,
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap: () => taps++,
                  child: const ColoredBox(color: Color(0xFFFF0000)),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tapAt(const Offset(80, 20));
      expect(taps, 1);
      await disposeApp(tester);
    });
  });

  group('MyReorderableGridView', () {
    testWidgets('dragging a card reorders and calls onReorder', (tester) async {
      final calls = <(int, int)>[];
      await _pumpRouted(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: _ReorderDemo(onReorder: (a, b) => calls.add((a, b))),
        ),
      );
      final from = tester.getCenter(find.text('Card 0'));
      final to = tester.getCenter(find.text('Card 3'));
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(from, to, i / 10)!);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(calls, isNotEmpty);
      expect(calls.single.$1, 0);
      expect(calls.single.$2, greaterThan(0));
      await disposeApp(tester);
    });

    testWidgets('removing the grid mid-drag removes the drag proxy', (
      tester,
    ) async {
      final visible = ValueNotifier(true);
      addTearDown(visible.dispose);
      await _pumpRouted(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: visible,
          builder: (context, show, _) => show
              ? Align(
                  alignment: Alignment.topLeft,
                  child: _ReorderDemo(onReorder: (_, _) {}),
                )
              : const Text('gone'),
        ),
      );
      final from = tester.getCenter(find.text('Card 0'));
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 1; i <= 5; i++) {
        await gesture.moveTo(from + Offset(0, 20.0 * i));
        await tester.pump(const Duration(milliseconds: 50));
      }

      visible.value = false;
      await tester.pumpAndSettle();
      expect(find.text('gone'), findsOneWidget);
      expect(find.text('Card 0'), findsNothing);
      await gesture.up();
      await tester.pump();
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    });

    testWidgets('sliver variant reorders too', (tester) async {
      final calls = <(int, int)>[];
      await _pumpRouted(
        tester,
        _ReorderDemo(sliver: true, onReorder: (a, b) => calls.add((a, b))),
      );
      expect(find.text('header'), findsOneWidget);
      final from = tester.getCenter(find.text('Card 0'));
      final to = tester.getCenter(find.text('Card 1'));
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(from, to, i / 10)!);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(calls, isNotEmpty);
      await disposeApp(tester);
    });

    testWidgets('screenshot proxy shows the captured image without encoding '
        'it and disposes it after the drop', (tester) async {
      final items = ValueNotifier(List.generate(4, (i) => 'Card $i'));
      addTearDown(items.dispose);
      final shots = <ImageProvider?>[];
      await _pumpRouted(
        tester,
        _notifierGrid(
          items,
          onReorder: (_, _) {},
          dragWidgetBuilder: MyDragWidgetBuilder(
            takeScreenshot: true,
            builder: (index, child, screenshot) {
              shots.add(screenshot);
              return screenshot == null ? child : Image(image: screenshot);
            },
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Card 0')),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 30));
      // Lets the real (engine) capture complete.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      expect(shots, isNotEmpty);
      // The captured ui.Image is shown as is: no PNG MemoryImage.
      expect(shots.every((s) => s is DragScreenshotImage), isTrue);
      final shot = shots.last! as DragScreenshotImage;
      expect(
        find.byWidgetPredicate((w) => w is Image && w.image == shot),
        findsOneWidget,
      );
      expect(shot.image.debugDisposed, isFalse);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(shot.image.debugDisposed, isTrue);
      await disposeApp(tester);
    });

    testWidgets('a horizontal grid auto-scrolls when dragging near its '
        'trailing edge', (tester) async {
      final items = ValueNotifier(List.generate(40, (i) => 'Card $i'));
      addTearDown(items.dispose);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await _pumpRouted(
        tester,
        _notifierGrid(
          items,
          onReorder: (_, _) {},
          scrollDirection: Axis.horizontal,
          controller: controller,
        ),
      );
      expect(controller.offset, 0);
      // Items are 200x200: drag the first one over the right edge (x = 400).
      final gesture = await _dragBy(
        tester,
        tester.getCenter(find.text('Card 0')),
        const Offset(250, 0),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(controller.offset, greaterThan(0));
      await gesture.up();
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });

    testWidgets('removing the dragged item mid-drag cancels the drag', (
      tester,
    ) async {
      final items = ValueNotifier(List.generate(4, (i) => 'Card $i'));
      addTearDown(items.dispose);
      final calls = <(int, int)>[];
      await _pumpRouted(
        tester,
        _notifierGrid(items, onReorder: (a, b) => calls.add((a, b))),
      );
      final gesture = await _dragBy(
        tester,
        tester.getCenter(find.text('Card 0')),
        const Offset(100, 100),
      );
      // The proxy shows the dragged item.
      expect(find.text('Card 0'), findsWidgets);

      items.value = ['Card 1', 'Card 2', 'Card 3'];
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      // Neither the grid nor the drag proxy shows it any more.
      expect(find.text('Card 0'), findsNothing);
      // The item that took index 0 is shown, not hidden as if dragged.
      expect(find.text('Card 1'), findsOneWidget);

      await gesture.moveBy(const Offset(10, 10));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(calls, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('removing an item before the dragged one keeps its index '
        'right', (tester) async {
      final items = ValueNotifier(List.generate(4, (i) => 'Card $i'));
      addTearDown(items.dispose);
      final calls = <(int, int)>[];
      await _pumpRouted(
        tester,
        // The list delegate matches items by key, so "Card 2" keeps its
        // state when an item before it goes away.
        _notifierGrid(
          items,
          count: true,
          onReorder: (a, b) => calls.add((a, b)),
        ),
      );
      final gesture = await _dragBy(
        tester,
        tester.getCenter(find.text('Card 2')),
        const Offset(0, 40),
        steps: 2,
      );
      items.value = ['Card 1', 'Card 2', 'Card 3'];
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // "Card 2" is now at index 1 and was dropped where it is.
      expect(calls.single.$1, 1);
      expect(calls.single.$2, inInclusiveRange(0, 2));
      await disposeApp(tester);
    });

    testWidgets('semantics move actions call onReorder', (tester) async {
      final handle = tester.ensureSemantics();
      final calls = <(int, int)>[];
      await _pumpRouted(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: _ReorderDemo(onReorder: (a, b) => calls.add((a, b))),
        ),
      );

      Future<void> perform(String card, String label) async {
        final node = tester.getSemantics(find.text(card));
        final id = CustomSemanticsAction.getIdentifier(
          CustomSemanticsAction(label: label),
        );
        expect(node.getSemanticsData().customSemanticsActionIds, contains(id));
        node.owner!.performAction(node.id, SemanticsAction.customAction, id);
        await tester.pumpAndSettle();
      }

      // Order: Card 0, 1, 2, 3 in a vertical, left-to-right grid.
      await perform('Card 1', 'Move right');
      expect(calls.last, (1, 2));
      // Now: Card 0, 2, 1, 3.
      await perform('Card 1', 'Move left');
      expect(calls.last, (2, 1));
      await perform('Card 3', 'Move to the start');
      expect(calls.last, (3, 0));
      await perform('Card 3', 'Move to the end');
      expect(calls.last, (0, 3));

      // The first item cannot move further to the start.
      final first = tester.getSemantics(find.text('Card 0'));
      expect(
        first.getSemanticsData().customSemanticsActionIds,
        isNot(
          contains(
            CustomSemanticsAction.getIdentifier(
              const CustomSemanticsAction(label: 'Move left'),
            ),
          ),
        ),
      );
      handle.dispose();
      await disposeApp(tester);
    });
  });

  group('MyMarqueeWidget rebuilds', () {
    testWidgets('keeps scrolling under a parent that rebuilds often', (
      tester,
    ) async {
      final tick = ValueNotifier(0);
      addTearDown(tick.dispose);
      await pumpApp(
        tester,
        SizedBox(
          width: 200,
          height: 40,
          child: ValueListenableBuilder<int>(
            valueListenable: tick,
            // A new, non-const but equal child on every rebuild.
            builder: (context, _, _) => MyMarqueeWidget(
              animationDuration: const Duration(milliseconds: 500),
              backDuration: const Duration(milliseconds: 500),
              pauseDuration: const Duration(milliseconds: 300),
              child: Row(
                children: [for (var i = 0; i < 10; i++) Text('label $i  ')],
              ),
            ),
          ),
        ),
      );
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      // Rebuild every 100ms, faster than the 300ms pause.
      for (var i = 0; i < 8; i++) {
        tick.value++;
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(scrollable.position.pixels, greaterThan(0));
      await disposeApp(tester);
    });
  });
}
