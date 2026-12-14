import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

List<MySideBarItem> _sideItems(int count) => [
  for (var i = 0; i < count; i++)
    MySideBarItem(
      label: 'Option $i',
      value: i,
      icon: i == 1 ? Icons.home : null,
      enabled: i != 2,
      badge: i == 3 ? const MyBadge(MyBadgeType.message, count: 5) : null,
    ),
];

class _PaginationHarness extends StatefulWidget {
  const _PaginationHarness({required this.onChanged});

  final ValueChanged<int> onChanged;

  @override
  State<_PaginationHarness> createState() => _PaginationHarnessState();
}

class _PaginationHarnessState extends State<_PaginationHarness> {
  int page = 1;

  @override
  Widget build(BuildContext context) => MyPagination(
    page: page,
    totalPages: 10,
    maxPages: 3,
    onPageChanged: (value) {
      widget.onChanged(value);
      setState(() => page = value);
    },
  );
}

void main() {
  group('MySideBar', () {
    testWidgets('tapping an enabled item selects it', (tester) async {
      final selected = <int>[];
      await pumpApp(
        tester,
        Row(
          children: [
            SizedBox(
              width: 120,
              child: MySideBar(
                height: 400,
                children: _sideItems(5),
                onSelected: selected.add,
              ),
            ),
          ],
        ),
      );
      await tester.tap(find.text('Option 1'));
      await tester.pump();
      expect(selected, [1]);

      // Disabled items and the current item do not report.
      await tester.tap(find.text('Option 2'));
      await tester.tap(find.text('Option 1'));
      await tester.pump();
      expect(selected, [1]);
      expect(find.text('5'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('the controller selects items, loads and scrolls', (
      tester,
    ) async {
      final controller = MySideBarController();
      addTearDown(controller.dispose);
      final changed = <int>[];
      await pumpApp(
        tester,
        Row(
          children: [
            SizedBox(
              width: 120,
              child: MySideBar(
                height: 200,
                controller: controller,
                defaultValue: 0,
                style: MySideBarStyle.outline,
                loading: true,
                onChanged: changed.add,
              ),
            ),
          ],
        ),
      );
      expect(find.byType(MyLoader), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));

      controller.init([
        for (var i = 0; i < 12; i++)
          MySideItemProps(index: i, value: i, label: 'Item $i'),
      ]);
      await tester.pump();
      expect(find.byType(MyLoader), findsNothing);
      expect(find.text('Item 0'), findsOneWidget);

      controller.selectTo(3);
      await tester.pumpAndSettle();
      // init selects the controller's current value (0), then 3.
      expect(changed, [0, 3]);
      controller.selectTo(8);
      await tester.pumpAndSettle();
      controller.selectTo(0);
      await tester.pumpAndSettle();
      expect(changed, [0, 3, 8, 0]);

      controller.closeLoading(true);
      await tester.pump();
      expect(find.byType(MyLoader), findsOneWidget);
      await disposeApp(tester);
      // The disposed sidebar no longer listens.
      controller.selectTo(1);
    });

    testWidgets('value picks the initial item and rebuilds keep it', (
      tester,
    ) async {
      Widget build(List<MySideBarItem> items) => Row(
        children: [
          SizedBox(
            width: 120,
            child: MySideBar(
              height: 400,
              value: 4,
              selectedColor: Colors.red,
              selectedBgColor: Colors.white,
              unSelectedBgColor: Colors.grey,
              children: items,
            ),
          ),
        ],
      );
      await pumpApp(tester, build(_sideItems(5)));
      await tester.pumpWidget(buildTestApp(build(_sideItems(6))));
      await tester.pump();
      expect(find.text('Option 5'), findsOneWidget);
      // An unknown value selects nothing.
      await tester.pumpWidget(
        buildTestApp(
          MySideBar(height: 300, value: 99, children: _sideItems(2)),
        ),
      );
      await disposeApp(tester);
    });
  });

  group('MySideBar props', () {
    Widget sideBar({bool? loading, int? value, MySideBarController? c}) => Row(
      children: [
        SizedBox(
          width: 120,
          child: MySideBar(
            height: 200,
            loading: loading,
            value: value,
            controller: c,
            children: _sideItems(5),
          ),
        ),
      ],
    );

    bool selected(WidgetTester tester, String label) => tester
        .widget<MyWrapSideBarItem>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(MyWrapSideBarItem),
          ),
        )
        .selected;

    testWidgets('loading follows the widget', (tester) async {
      final controller = MySideBarController();
      addTearDown(controller.dispose);
      await pumpApp(tester, sideBar(loading: true, c: controller));
      expect(find.byType(MyLoader), findsOneWidget);
      await tester.pumpWidget(
        buildTestApp(sideBar(loading: false, c: controller)),
      );
      await tester.pump();
      expect(find.byType(MyLoader), findsNothing);
      expect(find.text('Option 0'), findsOneWidget);
      expect(controller.loading, isFalse);
      await tester.pumpWidget(
        buildTestApp(sideBar(loading: true, c: controller)),
      );
      await tester.pump();
      expect(find.byType(MyLoader), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('value follows the widget', (tester) async {
      await pumpApp(tester, sideBar(value: 0));
      expect(selected(tester, 'Option 0'), isTrue);
      await tester.pumpWidget(buildTestApp(sideBar(value: 3)));
      await tester.pumpAndSettle();
      expect(selected(tester, 'Option 3'), isTrue);
      expect(selected(tester, 'Option 0'), isFalse);
      await disposeApp(tester);
    });

    testWidgets('selecting a far item scrolls all the way to it', (
      tester,
    ) async {
      final controller = MySideBarController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        Row(
          children: [
            SizedBox(
              width: 120,
              child: MySideBar(height: 200, controller: controller),
            ),
          ],
        ),
      );
      controller.init([
        for (var i = 0; i < 30; i++)
          MySideItemProps(index: i, value: i, label: 'Item $i'),
      ]);
      await tester.pump();
      controller.selectTo(20);
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(MySideBar));
      final item = tester.getRect(find.text('Item 20'));
      expect(bar.top <= item.top && item.bottom <= bar.bottom, isTrue);
      controller.selectTo(1);
      await tester.pumpAndSettle();
      final first = tester.getRect(find.text('Item 1'));
      expect(bar.top <= first.top && first.bottom <= bar.bottom, isTrue);
      await disposeApp(tester);
    });
  });

  group('MyNavBar', () {
    testWidgets('tapping an item reports its index', (tester) async {
      final taps = <int>[];
      Widget build(int index) => Align(
        alignment: Alignment.bottomCenter,
        child: MyNavBar(
          currentIndex: index,
          onTap: taps.add,
          items: [
            MyNavBarItem(
              icon: const Icon(Icons.home),
              activeIcon: const Icon(Icons.home_filled),
              title: const Text('Home'),
            ),
            MyNavBarItem(
              icon: const Icon(Icons.favorite),
              title: const Text('Likes'),
              selectedColor: Colors.pink,
              unselectedColor: Colors.grey,
            ),
            MyNavBarItem(
              icon: const Icon(Icons.person),
              title: const Text('Profile'),
            ),
          ],
        ),
      );
      await pumpApp(tester, build(0));
      expect(find.byIcon(Icons.home_filled), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite));
      expect(taps, [1]);
      await tester.pumpWidget(buildTestApp(build(1)));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.home), findsOneWidget);
      await tester.tap(find.byIcon(Icons.person));
      expect(taps, [1, 2]);
      await disposeApp(tester);
    });

    testWidgets('a tap on the padding around the icon selects the item', (
      tester,
    ) async {
      final taps = <int>[];
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: MyNavBar(
            onTap: taps.add,
            items: [
              MyNavBarItem(
                icon: const Icon(Icons.home),
                title: const Text('A'),
              ),
              MyNavBarItem(
                icon: const Icon(Icons.star),
                title: const Text('B'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final pill = tester.getRect(
        find
            .ancestor(
              of: find.byIcon(Icons.star),
              matching: find.byType(Material),
            )
            .first,
      );
      // Above the icon, and left of it: both in the padding.
      await tester.tapAt(pill.topCenter + const Offset(0, 3));
      await tester.tapAt(pill.centerLeft + const Offset(6, 0));
      expect(taps, [1, 1]);
      await disposeApp(tester);
    });

    testWidgets('two items with right-to-left text', (tester) async {
      await pumpApp(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: MyNavBar(
              items: [
                MyNavBarItem(
                  icon: const Icon(Icons.home),
                  title: const Text('A'),
                ),
                MyNavBarItem(
                  icon: const Icon(Icons.star),
                  title: const Text('B'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyPagination', () {
    testWidgets('page, next, previous, ellipsis, first and last', (
      tester,
    ) async {
      final pages = <int>[];
      await pumpApp(
        tester,
        _PaginationHarness(onChanged: pages.add),
        size: const Size(800, 600),
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsNothing);

      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.tap(find.text('Previous'));
      await tester.pump();
      expect(pages, [2, 3, 2]);

      await tester.tap(find.byKey(const ValueKey('my_pagination.next_more')));
      await tester.pump();
      expect(pages.last, 4);
      await tester.tap(find.byKey(const ValueKey('my_pagination.last')));
      await tester.pump();
      expect(pages.last, 10);
      expect(find.text('10'), findsOneWidget);

      // On the last page Next is disabled.
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(pages.last, 10);

      await tester.tap(
        find.byKey(const ValueKey('my_pagination.previous_more')),
      );
      await tester.pump();
      expect(pages.last, 7);
      await tester.tap(find.byKey(const ValueKey('my_pagination.first')));
      await tester.pump();
      expect(pages.last, 1);

      // The selected page is not tappable.
      final count = pages.length;
      await tester.tap(find.text('1'));
      await tester.pump();
      expect(pages, hasLength(count));
      await disposeApp(tester);
    });

    testWidgets('hidden navigation and icon-only buttons', (tester) async {
      final pages = <int>[];
      await pumpApp(
        tester,
        Column(
          children: [
            MyPagination(
              page: 1,
              totalPages: 3,
              hidePreviousOnFirstPage: true,
              showLabel: false,
              buttonSize: MyButtonSize.large,
              ellipsis: const Text('...'),
              onPageChanged: pages.add,
            ),
            MyPagination(
              page: 3,
              totalPages: 3,
              hideNextOnLastPage: true,
              buttonSize: MyButtonSize.extraSmall,
              onPageChanged: pages.add,
            ),
            for (final size in [MyButtonSize.extraLarge, MyButtonSize.medium])
              MyPagination(
                page: 50,
                totalPages: 100,
                buttonSize: size,
                showSkipToFirstPage: false,
                showSkipToLastPage: false,
                onPageChanged: pages.add,
              ),
            MyPagination(page: 0, totalPages: 0, onPageChanged: pages.add),
          ],
        ),
        size: const Size(900, 800),
      );
      expect(
        find.byKey(const ValueKey('my_pagination.previous')),
        findsNWidgets(4),
      );
      expect(find.byKey(const ValueKey('my_pagination.first')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('my_pagination.next')).first);
      await tester.pump();
      expect(pages, [2]);
      await disposeApp(tester);
    });
  });

  group('MyBreadcrumb', () {
    testWidgets('links call onTap, disabled links do not', (tester) async {
      final taps = <String>[];
      await pumpApp(
        tester,
        MyBreadcrumb(
          separator: MyBreadcrumb.slashSeparator,
          separatorColor: Colors.red,
          children: [
            MyBreadcrumbLink(text: 'Home', onTap: () => taps.add('home')),
            MyBreadcrumbLink(
              text: 'Off',
              enabled: false,
              onTap: () => taps.add('off'),
            ),
            const MyBreadcrumbEllipsis(),
            MyBreadcrumbLink(
              onTap: () => taps.add('docs'),
              child: const Text('Docs'),
            ),
            const Text('Current'),
          ],
        ),
      );
      await tester.tap(find.text('Home'));
      await tester.tap(find.text('Off'), warnIfMissed: false);
      await tester.tap(find.text('Docs'));
      await tester.pump();
      expect(taps, ['home', 'docs']);
      expect(find.text('/'), findsNWidgets(4));
      await disposeApp(tester);
    });

    testWidgets('dropdown opens a menu and items respond', (tester) async {
      final taps = <String>[];
      final controller = MyPopoverController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        Center(
          child: MyBreadcrumb(
            children: [
              MyBreadcrumbDropdown(
                items: [
                  MyBreadcrumbMenuItem(
                    text: 'Themes',
                    onTap: () => taps.add('themes'),
                  ),
                  MyBreadcrumbMenuItem(
                    child: const Text('Docs'),
                    onTap: () => taps.add('docs'),
                  ),
                ],
                child: const Text('More'),
              ),
              MyBreadcrumbDropdown(
                controller: controller,
                showDropdownArrow: false,
                items: const [Text('Controlled item')],
                child: const Text('Controlled'),
              ),
              const MyBreadcrumbSeparator(icon: Icons.add, color: Colors.red),
            ],
          ),
        ),
        size: const Size(800, 600),
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.text('Themes'), findsOneWidget);
      await tester.tap(find.text('Themes'));
      await tester.pumpAndSettle();
      expect(taps, ['themes']);

      controller.show();
      await tester.pumpAndSettle();
      expect(find.text('Controlled item'), findsOneWidget);
      controller.hide();
      await tester.pumpAndSettle();
      expect(find.text('Controlled item'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('empty breadcrumb renders nothing', (tester) async {
      await pumpApp(tester, const MyBreadcrumb(children: []));
      expect(find.byType(Wrap), findsNothing);
      await disposeApp(tester);
    });
  });

  group('MyBackTop', () {
    testWidgets('scrolls the controller back to the top', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var taps = 0;
      await pumpApp(
        tester,
        Stack(
          children: [
            ListView(
              controller: controller,
              children: [
                for (var i = 0; i < 50; i++)
                  SizedBox(height: 60, child: Text('Row $i')),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: MyBackTop(
                controller: controller,
                showText: true,
                onTap: () => taps++,
              ),
            ),
          ],
        ),
      );
      controller.jumpTo(1000);
      await tester.pump();
      await tester.tap(find.byType(MyBackTop));
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
      expect(taps, 1);
      expect(find.text('Top'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('half-circle style works without a controller', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MyBackTop(
                style: MyBackTopStyle.halfCircle,
                showText: true,
                color: Colors.black,
                foreground: Colors.white,
                onTap: () => taps++,
              ),
              const MyBackTop(style: MyBackTopStyle.halfCircle),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(MyBackTop).first);
      expect(taps, 1);
      expect(find.text('Back'), findsOneWidget);
      final icon = tester.widget<Icon>(find.byType(Icon).first);
      expect(icon.color, Colors.white);
      await disposeApp(tester);
    });
  });
}
