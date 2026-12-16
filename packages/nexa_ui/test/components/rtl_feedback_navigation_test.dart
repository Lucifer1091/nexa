import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _size = Size(800, 600);

/// Like `buildTestApp`, but the whole app, routes and overlays included, is
/// laid out right to left.
Widget _rtlApp(Widget child) {
  return MaterialApp(
    // MyUILayer's Localizations sets the direction from the locale, so the
    // right-to-left Directionality goes below it.
    builder: (context, navigator) => MyUILayer(
      theme: MyColorScheme.fromName('blue'),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: navigator!,
      ),
    ),
    home: Scaffold(body: child),
  );
}

Future<void> _pumpRtl(
  WidgetTester tester,
  Widget child, {
  Size size = _size,
}) async {
  setSurface(tester, size);
  await tester.pumpWidget(_rtlApp(child));
  await tester.pump();
}

/// Pumps an empty right-to-left page and returns a context below the
/// Navigator.
Future<BuildContext> _rtlNavContext(
  WidgetTester tester, {
  Size size = _size,
}) async {
  late BuildContext captured;
  await _pumpRtl(
    tester,
    Builder(
      builder: (context) {
        captured = context;
        return const SizedBox.expand();
      },
    ),
    size: size,
  );
  return captured;
}

double _x(WidgetTester tester, Finder finder) =>
    tester.getCenter(finder.first).dx;

void main() {
  group('MySwipeCell in right-to-left', () {
    testWidgets('swiping towards the reading end opens the start pane, '
        'which sits on the right', (tester) async {
      final changes = <(MySwipeDirection, bool)>[];
      await _pumpRtl(
        tester,
        Column(
          children: [
            MySwipeCell(
              onChange: (direction, open) => changes.add((direction, open)),
              start: MySwipeCellPanel(
                extentRatio: 0.5,
                children: [MySwipeCellAction(label: 'Start')],
              ),
              end: MySwipeCellPanel(
                extentRatio: 0.5,
                children: [MySwipeCellAction(label: 'End')],
              ),
              cell: const MyCell(title: 'Row'),
            ),
          ],
        ),
      );
      // The reading end is on the left, so drag left.
      await tester.drag(find.text('Row'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(changes.last, (MySwipeDirection.startToEnd, true));
      expect(_x(tester, find.text('Start')), greaterThan(_size.width / 2));

      unawaited(MySwipeCell.of(tester.element(find.text('Row')))!.close());
      await tester.pumpAndSettle();
      await tester.drag(find.text('Row'), const Offset(500, 0));
      await tester.pumpAndSettle();
      expect(changes.last, (MySwipeDirection.endToStart, true));
      expect(_x(tester, find.text('End')), lessThan(_size.width / 2));
      await disposeApp(tester);
    });
  });

  group('MySwiper in right-to-left', () {
    Widget page(BuildContext context, int index) => Text('Page $index');

    testWidgets('the default layout swipes like a PageView', (tester) async {
      final indexes = <int>[];
      await _pumpRtl(
        tester,
        Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: MySwiper(
              itemCount: 3,
              loop: false,
              onIndexChanged: indexes.add,
              itemBuilder: page,
            ),
          ),
        ),
      );
      // Later pages are on the left, so dragging right moves forward.
      await tester.drag(find.byType(MySwiper), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(indexes, [1]);
      await disposeApp(tester);
    });

    testWidgets('the stack layout swipes towards the reading start to go '
        'forward and mirrors its items', (tester) async {
      final indexes = <int>[];
      await _pumpRtl(
        tester,
        Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: MySwiper(
              itemCount: 3,
              loop: false,
              layout: MySwiperLayout.stack,
              itemWidth: 300,
              itemHeight: 150,
              onIndexChanged: indexes.add,
              itemBuilder: page,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(MySwiper), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(indexes, [1]);

      // The earlier card peeks out on the right.
      final scales = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(MySwiper),
              matching: find.byType(Transform),
            ),
          )
          .where((t) => t.alignment == Alignment.centerRight);
      expect(scales, isNotEmpty);
      await disposeApp(tester);
    });

    testWidgets('arrows put previous on the right', (tester) async {
      await _pumpRtl(
        tester,
        Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: MySwiper(
              itemCount: 3,
              itemBuilder: page,
              control: const MySwiperControl(),
              pagination: const MySwiperPagination(
                builder: MySwiperPagination.controls,
              ),
            ),
          ),
        ),
      );
      expect(
        _x(tester, find.bySemanticsLabel('Previous')),
        greaterThan(_x(tester, find.bySemanticsLabel('Next'))),
      );
      await disposeApp(tester);
    });
  });

  testWidgets('MyTabBar lays tabs out from the right in right-to-left', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      const DefaultTabController(
        length: 2,
        child: Column(
          children: [
            MyTabBar(
              tabs: [
                MyTab(text: 'First', iconData: Icons.home),
                MyTab(text: 'Second'),
              ],
            ),
          ],
        ),
      ),
    );
    expect(
      _x(tester, find.text('First')),
      greaterThan(_x(tester, find.text('Second'))),
    );
    // The icon comes before the label, so it is to the right of it.
    expect(
      _x(tester, find.byIcon(Icons.home)),
      greaterThan(_x(tester, find.text('First'))),
    );
    await disposeApp(tester);
  });

  testWidgets('vertical MySteps puts the icon column on the right', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      MySteps(
        direction: Axis.vertical,
        steps: [
          MyStepItem(title: 'Step 1', content: 'Content 1'),
          MyStepItem(title: 'Step 2', content: 'Content 2'),
        ],
      ),
    );
    final title = tester.getRect(find.text('Step 1'));
    expect(title.right, greaterThan(_size.width / 2));
    expect(find.text('1'), findsOneWidget);
    expect(_x(tester, find.text('1')), greaterThan(title.right));
    await disposeApp(tester);
  });

  testWidgets('MyCollapse puts the expand icon at the reading end', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      SingleChildScrollView(
        child: MyCollapse(
          children: [
            MyCollapsePanel(
              headerBuilder: (context, isExpanded) => const Text('Header'),
              expandIconTextBuilder: (context, isExpanded) => 'Show',
              body: const Text('Body'),
            ),
          ],
        ),
      ),
    );
    expect(
      _x(tester, find.byType(MyNonAnimatedExpandIcon)),
      lessThan(_x(tester, find.text('Show'))),
    );
    expect(
      _x(tester, find.text('Show')),
      lessThan(_x(tester, find.text('Header'))),
    );
    await disposeApp(tester);
  });

  testWidgets('MyIndexes shows its index bar on the left', (tester) async {
    await _pumpRtl(
      tester,
      MyIndexes(
        indexList: const ['A', 'B', 'C'],
        builder: (context, index) =>
            SizedBox(height: 300, child: Text('$index item')),
      ),
    );
    final entry = find.descendant(
      of: find.byType(MyIndexesList),
      matching: find.text('B'),
    );
    final double barX = _x(tester, entry);
    expect(barX, lessThan(40));

    // The tip bubble pops out towards the content, on the right of the bar.
    await tester.tap(entry);
    await tester.pump();
    final bubbles = find.descendant(
      of: find.byType(MyIndexesList),
      matching: find.text('B'),
    );
    expect(bubbles, findsNWidgets(2));
    final xs = [
      for (final element in bubbles.evaluate())
        tester.getCenter(find.byElementPredicate((e) => e == element)).dx,
    ];
    expect(xs.reduce((a, b) => a > b ? a : b), greaterThan(barX + 24));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  testWidgets('MySideBar puts the item icon right of its label', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      Row(
        children: [
          SizedBox(
            width: 200,
            child: MySideBar(
              height: 300,
              value: 0,
              children: [
                MySideBarItem(label: 'Home', value: 0, icon: Icons.home),
                MySideBarItem(label: 'Other', value: 1),
              ],
            ),
          ),
        ],
      ),
    );
    // The side bar itself starts at the right.
    expect(_x(tester, find.text('Home')), greaterThan(_size.width - 200));
    expect(
      _x(tester, find.byIcon(Icons.home)),
      greaterThan(_x(tester, find.text('Home'))),
    );
    await disposeApp(tester);
  });

  testWidgets('MyNavBar shows the selected title before its icon', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: MyNavBar(
          items: [
            MyNavBarItem(icon: const Icon(Icons.home), title: const Text('A')),
            MyNavBarItem(icon: const Icon(Icons.star), title: const Text('B')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      _x(tester, find.byIcon(Icons.home)),
      greaterThan(_x(tester, find.text('A'))),
    );
    expect(
      _x(tester, find.byIcon(Icons.home)),
      greaterThan(_x(tester, find.byIcon(Icons.star))),
    );
    await disposeApp(tester);
  });

  testWidgets('MyBreadcrumb runs from the right and mirrors its chevron', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      const Center(
        child: MyBreadcrumb(
          children: [
            MyBreadcrumbLink(text: 'Home'),
            MyBreadcrumbLink(text: 'Page'),
          ],
        ),
      ),
    );
    expect(
      _x(tester, find.text('Home')),
      greaterThan(_x(tester, find.text('Page'))),
    );
    final flip = tester.widget<Transform>(
      find.ancestor(of: find.byType(Icon), matching: find.byType(Transform)),
    );
    // A horizontal flip scales x by -1.
    expect(flip.transform.storage[0], -1);
    await disposeApp(tester);
  });

  testWidgets('MyBreadcrumb.textDirection mirrors the trail on its own', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: MyBreadcrumb(
          textDirection: TextDirection.rtl,
          children: [
            MyBreadcrumbLink(text: 'Home'),
            MyBreadcrumbLink(text: 'Page'),
          ],
        ),
      ),
    );
    expect(
      _x(tester, find.text('Home')),
      greaterThan(_x(tester, find.text('Page'))),
    );
    expect(
      find.ancestor(of: find.byType(Icon), matching: find.byType(Transform)),
      findsOneWidget,
    );
    await disposeApp(tester);
  });

  testWidgets('MyDrawer start placement slides in from the right', (
    tester,
  ) async {
    final context = await _rtlNavContext(tester);
    final drawer = MyDrawer(
      context,
      visible: true,
      placement: MyDrawerPlacement.start,
      items: [MyDrawerItem(title: 'Item')],
    );
    await tester.pumpAndSettle();
    expect(_x(tester, find.text('Item')), greaterThan(_size.width - 280));
    drawer.close();
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  testWidgets('MySlidePopupRoute.end and modalStart follow the reading '
      'direction', (tester) async {
    final context = await _rtlNavContext(tester);
    unawaited(
      Navigator.of(context).push(
        MySlidePopupRoute<void>(
          slideTransitionFrom: MySlideFrom.end,
          modalStart: 100,
          builder: (_) =>
              const SizedBox(width: 100, height: 100, child: Text('Popup')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The end edge is the left one; modalStart insets from the right.
    final rect = tester.getRect(find.byType(SizedBox).last);
    expect(rect.left, 0);
    expect(rect.right, lessThanOrEqualTo(_size.width - 100));
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  group('popup panels in right-to-left', () {
    testWidgets('the confirm panel puts its leading action on the right', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: MyPopupBottomConfirmPanel(
            title: 'Title',
            leadingText: 'Cancel',
            trailingText: 'OK',
            child: const SizedBox(height: 100),
          ),
        ),
      );
      expect(
        _x(tester, find.text('Cancel')),
        greaterThan(_x(tester, find.text('OK'))),
      );
      await disposeApp(tester);
    });

    testWidgets('the display panel puts its close button on the left', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: MyPopupBottomDisplayPanel(
            title: 'Title',
            titleAtStart: true,
            child: const SizedBox(height: 100),
          ),
        ),
      );
      expect(_x(tester, find.byIcon(Icons.close_rounded)), lessThan(100));
      expect(_x(tester, find.text('Title')), greaterThan(_size.width / 2));
      await disposeApp(tester);
    });
  });

  testWidgets('MyActionSheet align start puts items on the right', (
    tester,
  ) async {
    final context = await _rtlNavContext(tester, size: const Size(400, 800));
    MyActionSheet.showListActionSheet(
      context,
      align: MyActionSheetAlign.start,
      items: [MyActionSheetItem(label: 'Option')],
    );
    await tester.pumpAndSettle();
    expect(_x(tester, find.text('Option')), greaterThan(200));
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  group('dialogs in right-to-left', () {
    testWidgets('the close button is in the top left corner', (tester) async {
      final context = await _rtlNavContext(tester);
      unawaited(
        MyDialog.show<void>(
          context: context,
          builder: (_) => const MyAlertDialog(
            title: 'Title',
            content: 'Body',
            showCloseButton: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _x(tester, find.byIcon(LucideIcons.x)),
        lessThan(_x(tester, find.text('Title'))),
      );
      // The leading (cancel) button is on the right.
      final translations = MyTranslations.of(tester.element(find.text('Body')));
      expect(
        _x(tester, find.text(translations.cancel)),
        greaterThan(_x(tester, find.text(translations.confirm))),
      );
      Navigator.of(context).pop();
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });

    testWidgets('slideStartEnd comes in from the right', (tester) async {
      final context = await _rtlNavContext(tester);
      unawaited(
        MyDialog.show<void>(
          context: context,
          duration: const Duration(seconds: 1),
          dialogAnimation: MyDialogAnimation.slideStartEnd,
          builder: (_) => const Text('slide body'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final slide = tester.widget<SlideTransition>(
        find
            .ancestor(
              of: find.text('slide body'),
              matching: find.byType(SlideTransition),
            )
            .first,
      );
      expect(slide.textDirection, TextDirection.rtl);
      expect(slide.position.value.dx, lessThan(0));
      // The x offset is mirrored, so the dialog is right of its rest place.
      expect(_x(tester, find.text('slide body')), greaterThan(_size.width / 2));
      await tester.pumpAndSettle();
      Navigator.of(context).pop();
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });

    testWidgets('MyDraggableDialog measures its offset from the right', (
      tester,
    ) async {
      final drags = <double>[];
      await _pumpRtl(
        tester,
        MyDraggableDialog(
          autoCenter: false,
          dialogStart: 10,
          dialogTop: 10,
          onDrag: (x, y) => drags.add(x),
          child: const SizedBox(width: 100, height: 100, child: Text('Drag')),
        ),
      );
      await tester.pump();
      final rect = tester.getRect(find.text('Drag'));
      expect(rect.right, _size.width - 10);
      // Dragging left moves away from the start edge.
      await tester.drag(find.text('Drag'), const Offset(-50, 0));
      await tester.pumpAndSettle();
      expect(drags.last, greaterThan(10));
      await disposeApp(tester);
    });
  });

  group('MyToast in right-to-left', () {
    testWidgets('a start-centered toast sits on the right with its icon '
        'first', (tester) async {
      final context = await _rtlNavContext(tester);
      MyToast.success(
        context: context,
        title: 'Saved',
        toastAlignment: AlignmentDirectional.centerStart,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(_x(tester, find.text('Saved')), greaterThan(_size.width / 2));
      expect(
        _x(tester, find.byIcon(LucideIcons.circleCheckBig)),
        greaterThan(_x(tester, find.text('Saved'))),
      );
      final slide = tester.widget<SlideTransition>(
        find
            .ancestor(
              of: find.text('Saved'),
              matching: find.byType(SlideTransition),
            )
            .first,
      );
      expect(slide.textDirection, TextDirection.rtl);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await disposeApp(tester);
    });
  });

  group('MyNoticeBar in right-to-left', () {
    testWidgets('leading is on the right, trailing on the left', (
      tester,
    ) async {
      await _pumpRtl(
        tester,
        const MyNoticeBar(
          content: 'Notice',
          leading: Text('L'),
          trailing: Text('T'),
        ),
      );
      expect(
        _x(tester, find.text('L')),
        greaterThan(_x(tester, find.text('T'))),
      );
      expect(
        _x(tester, find.text('Notice')),
        greaterThan(_size.width / 2),
        reason: 'the text starts at the reading start',
      );
      await disposeApp(tester);
    });

    testWidgets('the marquee moves the text left to right', (tester) async {
      await _pumpRtl(
        tester,
        const MyNoticeBar(content: 'Scrolling notice', marquee: true),
      );
      await tester.pump();
      final before = _x(tester, find.text('Scrolling notice'));
      await tester.pump(const Duration(milliseconds: 500));
      final after = _x(tester, find.text('Scrolling notice'));
      expect(after, greaterThan(before));
      await disposeApp(tester);
    });
  });

  testWidgets('MyBackTop half circle is rounded on its right side', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      const Center(child: MyBackTop(style: MyBackTopStyle.halfCircle)),
    );
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MyBackTop),
            matching: find.byType(Container),
          )
          .first,
    );
    final radius = (box.decoration! as BoxDecoration).borderRadius!.resolve(
      TextDirection.rtl,
    );
    expect(radius.topRight.x, 999);
    expect(radius.topLeft.x, 0);
    await disposeApp(tester);
  });

  testWidgets('horizontal MyRefreshTrigger pulls from the right edge', (
    tester,
  ) async {
    var refreshes = 0;
    await _pumpRtl(
      tester,
      MyRefreshTrigger(
        direction: Axis.horizontal,
        minExtent: 40,
        onRefresh: () async => refreshes++,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (var i = 0; i < 3; i++)
              SizedBox(width: 60, child: Text('Col $i')),
          ],
        ),
      ),
    );
    // The list starts on the right, so pulling means dragging left.
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Col 1')),
    );
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(refreshes, 1);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });
}
