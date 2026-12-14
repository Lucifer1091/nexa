import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _size = Size(800, 1200);

Widget _panel(String text) => Container(
  color: Colors.white,
  width: 200,
  height: 200,
  alignment: Alignment.center,
  child: Text(text),
);

void main() {
  for (final from in MySlideFrom.values) {
    testWidgets('MySlidePopupRoute slides from ${from.name}', (tester) async {
      final context = await pumpNavContext(tester, size: _size);
      final events = <String>[];
      final popped = Navigator.of(context).push(
        MySlidePopupRoute<String>(
          slideTransitionFrom: from,
          modalBarrierFull: from == MySlideFrom.center,
          modalTop: 10,
          open: () => events.add('open'),
          opened: () => events.add('opened'),
          close: () => events.add('close'),
          builder: (_) => _panel('panel ${from.name}'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('panel ${from.name}'), findsOneWidget);
      expect(events, ['open', 'opened']);

      Navigator.of(context).pop('done');
      await tester.pumpAndSettle();
      expect(await popped, 'done');
      expect(events.last, 'close');
      expect(find.text('panel ${from.name}'), findsNothing);
    });
  }

  testWidgets('tapping the mask calls barrierClick and closes', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    var clicks = 0;
    final popped = Navigator.of(context).push(
      MySlidePopupRoute<void>(
        barrierClick: () => clicks++,
        builder: (_) => _panel('masked'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(400, 100));
    await tester.pumpAndSettle();
    expect(find.text('masked'), findsNothing);
    expect(clicks, 1);
    await popped;
  });

  testWidgets('a non-dismissible popup ignores mask taps', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    var clicks = 0;
    final popped = Navigator.of(context).push(
      MySlidePopupRoute<void>(
        isDismissible: false,
        barrierClick: () => clicks++,
        builder: (_) => _panel('sticky'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(400, 100));
    await tester.pumpAndSettle();
    expect(find.text('sticky'), findsOneWidget);
    expect(clicks, 1);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await popped;
  });

  testWidgets('focusMove popup with a text field keeps working', (
    tester,
  ) async {
    final context = await pumpNavContext(tester, size: _size);
    final popped = Navigator.of(context).push(
      MySlidePopupRoute<void>(
        slideTransitionFrom: MySlideFrom.top,
        focusMove: true,
        modalWidth: 400,
        modalHeight: 500,
        modalLeft: 20,
        builder: (_) =>
            const SizedBox(height: 120, child: TextField(key: Key('field'))),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('field')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('field')), 'hi');
    await tester.pumpAndSettle();
    expect(find.text('hi'), findsOneWidget);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await popped;
  });

  testWidgets('MyPopupBottomDisplayPanel close button', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    var closes = 0;
    final popped = Navigator.of(context).push(
      MySlidePopupRoute<void>(
        builder: (_) => MyPopupBottomDisplayPanel(
          title: 'Display',
          titleLeft: true,
          closeColor: Colors.red,
          closeClick: () => closes++,
          child: const SizedBox(height: 150, child: Text('display body')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Display'), findsOneWidget);
    expect(find.text('display body'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    expect(closes, 1);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await popped;
  });

  Future<void> pushDraggable(WidgetTester tester) async {
    final context = await pumpNavContext(tester, size: _size);
    unawaited(
      Navigator.of(context).push(
        MySlidePopupRoute<void>(
          builder: (_) => const MyPopupBottomDisplayPanel(
            title: 'Drag',
            hideClose: true,
            draggable: true,
            minHeightRatio: 0.1,
            child: SizedBox(height: 400, child: Text('drag body')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Offset handleOf(WidgetTester tester) =>
      tester.getTopLeft(find.byType(MyPopupBottomDisplayPanel)) +
      const Offset(400, 8);

  testWidgets('draggable display panel handles drags and double taps', (
    tester,
  ) async {
    await pushDraggable(tester);
    final panel = find.byType(MyPopupBottomDisplayPanel);
    await tester.dragFrom(handleOf(tester), const Offset(0, 150));
    await tester.pumpAndSettle();
    await tester.dragFrom(handleOf(tester), const Offset(0, -900));
    await tester.pumpAndSettle();

    // Double tap the handle toggles fullscreen.
    final top = handleOf(tester);
    await tester.tapAt(top);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(top);
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);

    Navigator.of(tester.element(panel)).pop();
    await tester.pumpAndSettle();
  });

  testWidgets('dragging the handle down shrinks the panel', (tester) async {
    await pushDraggable(tester);
    final panel = find.byType(MyPopupBottomDisplayPanel);
    final start = tester.getSize(panel).height;
    await tester.dragFrom(handleOf(tester), const Offset(0, 150));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, lessThan(start));
    Navigator.of(tester.element(panel)).pop();
    await tester.pumpAndSettle();
  });

  Future<StateSetter> pushContent(
    WidgetTester tester,
    Widget Function(double extra) content,
  ) async {
    final context = await pumpNavContext(tester, size: _size);
    late StateSetter setContent;
    var extra = 0.0;
    unawaited(
      Navigator.of(context).push(
        MySlidePopupRoute<void>(
          builder: (_) => StatefulBuilder(
            builder: (context, setState) {
              setContent = (fn) => setState(() {
                fn();
                extra += 100;
              });
              return MyPopupBottomDisplayPanel(
                title: 'Scroll',
                hideClose: true,
                draggable: true,
                minHeightRatio: 0.1,
                child: content(extra),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return setContent;
  }

  testWidgets('a horizontal carousel in the content does not resize it', (
    tester,
  ) async {
    await pushContent(
      tester,
      (_) => SizedBox(
        height: 120,
        child: ListView(
          key: const Key('carousel'),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          children: [
            for (var i = 0; i < 10; i++)
              SizedBox(width: 150, child: Text('card $i')),
          ],
        ),
      ),
    );
    final panel = find.byType(MyPopupBottomDisplayPanel);
    final start = tester.getSize(panel).height;
    await tester.drag(find.byKey(const Key('carousel')), const Offset(150, 0));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, start);
    Navigator.of(tester.element(panel)).pop();
    await tester.pumpAndSettle();
  });

  testWidgets('the content is measured again after a content drag', (
    tester,
  ) async {
    final setContent = await pushContent(
      tester,
      (extra) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 50 + extra),
          SizedBox(
            height: 150,
            child: ListView(
              key: const Key('list'),
              physics: const BouncingScrollPhysics(),
              children: [
                for (var i = 0; i < 20; i++)
                  SizedBox(height: 40, child: Text('row $i')),
              ],
            ),
          ),
        ],
      ),
    );
    final panel = find.byType(MyPopupBottomDisplayPanel);
    // Pull the list down at its top edge: the panel follows the drag.
    await tester.drag(find.byKey(const Key('list')), const Offset(0, 60));
    await tester.pumpAndSettle();
    final dragged = tester.getSize(panel).height;

    // Growing the content resizes the panel to it again.
    setContent(() {});
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).height, greaterThan(dragged));
    Navigator.of(tester.element(panel)).pop();
    await tester.pumpAndSettle();
  });

  testWidgets('MyPopupBottomConfirmPanel left and right actions', (
    tester,
  ) async {
    final context = await pumpNavContext(tester, size: _size);
    final taps = <String>[];
    final popped = Navigator.of(context).push(
      MySlidePopupRoute<void>(
        builder: (_) => MyPopupBottomConfirmPanel(
          title: 'Confirm panel',
          leftText: 'Back',
          rightText: 'Done',
          draggable: true,
          leftClick: () => taps.add('left'),
          rightClick: () => taps.add('right'),
          child: const SizedBox(height: 200),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back'));
    await tester.tap(find.text('Done'));
    expect(taps, ['left', 'right']);

    final panel = find.byType(MyPopupBottomConfirmPanel);
    await tester.dragFrom(
      tester.getTopLeft(panel) + const Offset(400, 8),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    await tester.dragFrom(
      tester.getTopLeft(panel) + const Offset(400, 8),
      const Offset(0, 900),
    );
    await tester.pumpAndSettle();

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await popped;
  });

  testWidgets('MyPopupCenterPanel close buttons', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    var closes = 0;
    for (final under in [false, true]) {
      final popped = Navigator.of(context).push(
        MySlidePopupRoute<void>(
          slideTransitionFrom: MySlideFrom.center,
          builder: (_) => MyPopupCenterPanel(
            closeUnderBottom: under,
            closeClick: () => closes++,
            child: const SizedBox(
              width: 200,
              height: 150,
              child: Text('center'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byIcon(under ? Icons.cancel_outlined : Icons.close_rounded),
      );
      Navigator.of(context).pop();
      await tester.pumpAndSettle();
      await popped;
    }
    expect(closes, 2);
  });
}
