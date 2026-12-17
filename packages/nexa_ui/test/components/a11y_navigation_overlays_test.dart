import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

// Accessibility checks for the navigation and overlay components: semantics
// roles and states, labels, tap targets, keyboard use, large text and
// reduced motion.

/// Sets the platform accessibility features until the test ends.
void _features(
  WidgetTester tester, {
  bool disableAnimations = false,
  bool accessibleNavigation = false,
}) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(
        disableAnimations: disableAnimations,
        accessibleNavigation: accessibleNavigation,
      );
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Sets the text scale until the test ends.
void _textScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Runs the tap target, label and contrast guidelines.
Future<void> _guidelines(WidgetTester tester, {bool contrast = true}) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  if (contrast) {
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }
}

/// Performs the custom semantics action labelled [label] on the node of
/// [finder] or the closest ancestor that offers it.
void _customAction(WidgetTester tester, Finder finder, String label) {
  final int id = CustomSemanticsAction.getIdentifier(
    CustomSemanticsAction(label: label),
  );
  SemanticsNode? node = tester.getSemantics(finder);
  while (node != null &&
      !(node.getSemanticsData().customSemanticsActionIds?.contains(id) ??
          false)) {
    node = node.parent;
  }
  expect(node, isNotNull, reason: 'no node offers "$label"');
  node!.owner!.performAction(node.id, SemanticsAction.customAction, id);
}

Widget _tabs({int initialIndex = 0, List<int>? taps}) => DefaultTabController(
  length: 4,
  initialIndex: initialIndex,
  child: Align(
    alignment: Alignment.topCenter,
    child: MyTabBar(
      onTap: taps?.add,
      tabs: const [
        MyTab(text: 'One'),
        MyTab(text: 'Two'),
        MyTab(text: 'Three', enabled: false),
        MyTab(text: 'Four'),
      ],
    ),
  ),
);

void main() {
  group('MySwipeCell', () {
    Widget cell(List<String> pressed) => Column(
      children: [
        MySwipeCell(
          cell: const MyCell(title: 'Row'),
          end: MySwipeCellPanel(
            children: [
              MySwipeCellAction(
                label: 'Delete',
                backgroundColor: Colors.red,
                onPressed: (_) => pressed.add('delete'),
              ),
              MySwipeCellAction(
                icon: Icons.archive,
                semanticLabel: 'Archive',
                backgroundColor: Colors.blue,
                onPressed: (_) => pressed.add('archive'),
              ),
            ],
          ),
        ),
      ],
    );

    testWidgets('actions run from custom semantics actions without swiping', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final pressed = <String>[];
      await pumpApp(tester, cell(pressed));
      _customAction(tester, find.text('Row'), 'Archive');
      _customAction(tester, find.text('Row'), 'Delete');
      await tester.pump();
      expect(pressed, ['archive', 'delete']);
      handle.dispose();
    });

    testWidgets('open actions are labelled buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, cell([]));
      await tester.drag(find.text('Row'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Delete')),
        isSemantics(label: 'Delete', isButton: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('Archive'), findsOneWidget);
      handle.dispose();
    });
  });

  group('MySwiper', () {
    testWidgets('autoplay pauses while focus is inside the swiper', (
      tester,
    ) async {
      final indexes = <int>[];
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await pumpApp(
        tester,
        Center(
          child: SizedBox(
            width: 400,
            height: 200,
            child: MySwiper(
              itemCount: 3,
              autoplay: true,
              autoplayDelay: 1000,
              onIndexChanged: indexes.add,
              itemBuilder: (context, index) => Focus(
                focusNode: index == 0 ? focusNode : null,
                child: Text('Page $index'),
              ),
            ),
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();
      expect(indexes, isEmpty);

      focusNode.unfocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();
      expect(indexes, [1]);
      await disposeApp(tester);
    });
  });

  group('MyTabBar', () {
    testWidgets('tabs expose role, selection and position', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, _tabs(initialIndex: 1));
      expect(
        tester.getSemantics(find.text('Two')),
        isSemantics(
          label: 'Two\nTab 2 of 4',
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      expect(tester.getSemantics(find.text('Two')).role, SemanticsRole.tab);
      expect(
        tester.getSemantics(find.text('One')),
        isSemantics(isSelected: false, hasSelectedState: true),
      );
      expect(
        tester.getSemantics(find.text('Three')),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
      await _guidelines(tester);
      handle.dispose();
    });

    testWidgets('arrow keys, Home and End move the selection', (tester) async {
      final taps = <int>[];
      await pumpApp(tester, _tabs(taps: taps));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      // The disabled third tab is skipped.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(taps, [1, 3, 1, 0, 3]);
    });

    testWidgets('large text does not overflow', (tester) async {
      _textScale(tester, 2);
      await pumpApp(tester, _tabs());
      expect(tester.takeException(), isNull);
    });
  });

  group('MySteps', () {
    testWidgets('steps announce position and status', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = MyStepController(
        total: 3,
        current: 1,
        states: {2: MyStepState.error},
      );
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        MySteps(
          controller: controller,
          clickable: true,
          steps: [
            MyStepItem(title: 'Cart'),
            MyStepItem(title: 'Pay'),
            MyStepItem(title: 'Done'),
          ],
        ),
      );
      expect(
        tester.getSemantics(find.text('Cart')),
        isSemantics(
          label: 'Step 1 of 3, completed\nCart',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Pay')),
        isSemantics(label: 'Step 2 of 3, current\nPay', isSelected: true),
      );
      expect(
        tester.getSemantics(find.text('Done')),
        isSemantics(label: 'Step 3 of 3, error\nDone'),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(controller.value.current, 0);
      handle.dispose();
    });
  });

  group('MyCollapse', () {
    testWidgets('the header is a button with the expanded state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var expanded = false;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: MyCollapse(
              expansionCallback: (index, isExpanded) =>
                  setState(() => expanded = !isExpanded),
              children: [
                MyCollapsePanel(
                  isExpanded: expanded,
                  headerBuilder: (context, isExpanded) => const Text('Header'),
                  body: const Text('Body'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Header')),
        isSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(expanded, isTrue);
      expect(
        tester.getSemantics(find.text('Header')),
        isSemantics(hasExpandedState: true, isExpanded: true),
      );
      await _guidelines(tester);
      handle.dispose();
    });
  });

  group('MyIndexes', () {
    Widget indexes(List<String> selected) => MyIndexes(
      indexList: const ['A', 'B', 'C'],
      onSelect: selected.add,
      builder: (context, index) =>
          SizedBox(height: 400, child: Text('Section $index')),
    );

    testWidgets('the index bar is an adjustable control', (tester) async {
      final handle = tester.ensureSemantics();
      final selected = <String>[];
      await pumpApp(tester, indexes(selected));
      final bar = find.bySemanticsLabel('Index');
      expect(bar, findsOneWidget);
      expect(
        tester.getSemantics(bar),
        isSemantics(
          isSlider: true,
          value: 'A',
          increasedValue: 'B',
          hasIncreaseAction: true,
          hasDecreaseAction: false,
        ),
      );
      final barNode = tester.getSemantics(bar);
      barNode.owner!.performAction(barNode.id, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(selected, ['B']);
      handle.dispose();
    });

    testWidgets('arrow keys move through the index', (tester) async {
      final selected = <String>[];
      await pumpApp(tester, indexes(selected));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(selected, ['B', 'C', 'B']);
    });

    testWidgets('section headers are headings', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, indexes([]));
      expect(
        tester.getSemantics(find.text('A').first),
        isSemantics(isHeader: true),
      );
      handle.dispose();
    });
  });

  group('MySideBar', () {
    testWidgets('items are buttons with selected and enabled state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final selected = <int>[];
      await pumpApp(
        tester,
        Row(
          children: [
            SizedBox(
              width: 120,
              child: MySideBar(
                height: 400,
                defaultValue: 0,
                onSelected: selected.add,
                children: [
                  MySideBarItem(label: 'Option 0', value: 0),
                  MySideBarItem(
                    label: 'Option 1',
                    value: 1,
                    badge: const MyBadge(MyBadgeType.message, count: 5),
                  ),
                  MySideBarItem(label: 'Option 2', value: 2, enabled: false),
                ],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Option 0')),
        isSemantics(isButton: true, isSelected: true),
      );
      // The badge count is merged into the item's announcement.
      expect(
        tester.getSemantics(find.text('Option 1')).getSemanticsData().label,
        allOf(contains('Option 1'), contains('5')),
      );
      expect(
        tester.getSemantics(find.text('Option 2')),
        isSemantics(isButton: true, isEnabled: false),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(selected, [1]);
      handle.dispose();
    });
  });

  group('MyNavBar', () {
    testWidgets('items are selected buttons named by their title', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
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
                title: const Text('Home'),
              ),
              MyNavBarItem(
                icon: const Icon(Icons.search),
                title: const Text('Search'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Home'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Search')),
        isSemantics(
          label: 'Search',
          hint: 'Tab 2 of 2',
          isButton: true,
          isSelected: false,
          hasSelectedState: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, [1]);
      await _guidelines(tester, contrast: false);
      handle.dispose();
    });
  });

  group('MyBreadcrumb', () {
    testWidgets('links meet tap targets, current page and separators', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        Center(
          child: MyBreadcrumb(
            children: [
              MyBreadcrumbLink(text: 'Home', onTap: () {}),
              MyBreadcrumbDropdown(
                items: const [MyBreadcrumbMenuItem(text: 'Docs')],
                child: const MyBreadcrumbEllipsis(),
              ),
              const Text('Data'),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Breadcrumb'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Data')),
        isSemantics(value: 'Current page'),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Show more')),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
      );
      expect(
        tester.getSize(find.byType(MyBreadcrumbLink).first).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
      await _guidelines(tester, contrast: false);
      handle.dispose();
    });
  });

  group('MyDrawer', () {
    testWidgets('names its route, closes on Escape and restores focus', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final trigger = FocusNode();
      addTearDown(trigger.dispose);
      late BuildContext context;
      await pumpNavApp(tester, (c) {
        context = c;
        return Center(
          child: Focus(focusNode: trigger, child: const Text('Trigger')),
        );
      });
      trigger.requestFocus();
      await tester.pump();
      MyDrawer(
        context,
        visible: true,
        showOverlay: false,
        title: 'Menu',
        items: [MyDrawerItem(title: 'Item 0')],
      );
      await tester.pumpAndSettle();
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label == 'Menu' &&
              node.getSemanticsData().flagsCollection.namesRoute,
        ),
        findsOne,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Item 0'), findsNothing);
      expect(trigger.hasPrimaryFocus, isTrue);
      handle.dispose();
    });

    testWidgets('slides without motion when animations are disabled', (
      tester,
    ) async {
      _features(tester, disableAnimations: true);
      final context = await pumpNavContext(tester);
      MyDrawer(context, visible: true, items: [MyDrawerItem(title: 'Item')]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      // Fully in place on the first frames of the transition.
      final Rect rect = tester.getRect(find.text('Item'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Item')), rect);
    });
  });

  group('popup panels', () {
    testWidgets('title names the route and close is labelled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: MyPopupBottomDisplayPanel(
            title: 'Details',
            closeClick: () {},
            child: const SizedBox(height: 100),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Details')),
        isSemantics(isHeader: true, namesRoute: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Close')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('confirm panel actions are 48 pixel buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: MyPopupBottomConfirmPanel(
            title: 'Pick',
            leadingClick: () {},
            trailingClick: () {},
            child: const SizedBox(height: 100),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Cancel')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });

  group('MyActionSheet', () {
    testWidgets('items and cancel are buttons; Escape closes', (tester) async {
      final handle = tester.ensureSemantics();
      final context = await pumpNavContext(tester);
      MyActionSheet.showListActionSheet(
        context,
        items: [
          MyActionSheetItem(label: 'Share'),
          MyActionSheetItem(label: 'Off', disabled: true),
        ],
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Share')),
        isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Off')),
        isSemantics(isButton: true, isEnabled: false),
      );
      expect(
        tester.getSemantics(find.text('Cancel')),
        isSemantics(label: 'Cancel', isButton: true),
      );
      await _guidelines(tester, contrast: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Share'), findsNothing);
      handle.dispose();
    });

    testWidgets('large text does not overflow', (tester) async {
      _textScale(tester, 2);
      final context = await pumpNavContext(tester);
      MyActionSheet.showListActionSheet(
        context,
        items: [MyActionSheetItem(label: 'Share')],
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('MyDialog', () {
    testWidgets('dialog role, named by its title, labelled close, Escape '
        'closes and focus returns', (tester) async {
      final handle = tester.ensureSemantics();
      final trigger = FocusNode();
      addTearDown(trigger.dispose);
      late BuildContext context;
      await pumpNavApp(tester, (c) {
        context = c;
        return Center(
          child: Focus(focusNode: trigger, child: const Text('Trigger')),
        );
      });
      trigger.requestFocus();
      await tester.pump();
      unawaited(
        MyDialog.show<void>(
          context: context,
          builder: (context) => const MyDialogScaffold(
            showCloseButton: true,
            body: Padding(
              padding: EdgeInsets.all(24),
              child: MyDialogTitle(title: 'Delete file?'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Delete file?')),
        isSemantics(isHeader: true, namesRoute: true),
      );
      expect(
        find.semantics.byPredicate((node) => node.role == SemanticsRole.dialog),
        findsOne,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Close')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSize(find.bySemanticsLabel('Close')),
        const Size.square(kMinInteractiveDimension),
      );
      // Focus is trapped: tabbing never leaves the dialog.
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(trigger.hasFocus, isFalse);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Delete file?'), findsNothing);
      expect(trigger.hasPrimaryFocus, isTrue);
      handle.dispose();
    });
  });

  group('MyToast', () {
    testWidgets('is a live region with a dismiss action', (tester) async {
      final handle = tester.ensureSemantics();
      final context = await pumpNavContext(tester);
      MyToast.simple(context: context, title: 'Saved');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        tester.getSemantics(find.text('Saved')),
        isSemantics(isLiveRegion: true),
      );
      _customAction(tester, find.text('Saved'), 'Dismiss');
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
      handle.dispose();
    });

    testWidgets('stays while accessible navigation is on', (tester) async {
      _features(tester, accessibleNavigation: true);
      final context = await pumpNavContext(tester);
      MyToast.simple(context: context, title: 'Saved');
      await tester.pump();
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      // Removed again so no timer outlives the test.
      MyToast.closeAll(context);
      await disposeApp(tester);
    });
  });

  group('MyNoticeBar', () {
    testWidgets('close is a labelled 48 pixel button; text read once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var closed = 0;
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: MyNoticeBar(
            content: 'Maintenance tonight',
            marquee: true,
            suffixIcon: Icons.close,
            onSuffixTap: () => closed++,
          ),
        ),
      );
      await tester.pump();
      expect(find.bySemanticsLabel('Maintenance tonight'), findsOneWidget);
      final close = find.bySemanticsLabel('Close');
      expect(
        tester.getSemantics(close),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSize(close),
        const Size.square(kMinInteractiveDimension),
      );
      await tester.tap(close);
      expect(closed, 1);
      await _guidelines(tester, contrast: false);
      await disposeApp(tester);
      handle.dispose();
    });

    testWidgets('the marquee is static and complete with reduced motion', (
      tester,
    ) async {
      _features(tester, disableAnimations: true);
      _textScale(tester, 2);
      const long =
          'A long notice that would scroll as a marquee but must be shown '
          'in full when motion is reduced';
      await pumpApp(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: MyNoticeBar(content: long, marquee: true),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text(long), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('MyBackTop', () {
    testWidgets('is a labelled, focusable 48 pixel button', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MyBackTop(onTap: () => taps++),
              MyBackTop(
                style: MyBackTopStyle.halfCircle,
                showText: true,
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Back to top'), findsNWidgets(2));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Back to top').first),
        isSemantics(isButton: true, hasTapAction: true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, 1);
      await _guidelines(tester, contrast: false);
      handle.dispose();
    });

    testWidgets('large text does not overflow', (tester) async {
      _textScale(tester, 2);
      await pumpApp(
        tester,
        const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MyBackTop(showText: true),
              MyBackTop(style: MyBackTopStyle.halfCircle, showText: true),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('MyHoverCard', () {
    testWidgets('opens on keyboard focus and closes on Escape', (tester) async {
      await pumpApp(
        tester,
        Center(
          child: MyHoverCard(
            hoverBuilder: (context) => const Text('Card'),
            child: MyButton(text: 'User', onTap: () {}),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Card'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Card'), findsNothing);
    });
  });

  group('MyDropDownMenu', () {
    testWidgets('the trigger reports the expanded state', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        Center(
          child: MyDropDownMenu(
            triggerBuilder: (context, controller, open) =>
                MyButton(text: 'Menu', onTap: controller.toggle),
            children: [MyMenuButton(text: 'Profile', onPressed: () {})],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Menu')),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
      );
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Menu')),
        isSemantics(hasExpandedState: true, isExpanded: true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsNothing);
      handle.dispose();
    });

    testWidgets('a submenu trigger reports the expanded state', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = MyPopoverController(isOpen: true);
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        Center(
          child: MyDropDownMenu(
            controller: controller,
            triggerBuilder: (context, controller, open) =>
                MyButton(text: 'Menu', onTap: controller.toggle),
            children: [
              MyMenuButton(
                text: 'More',
                subMenu: [MyMenuButton(text: 'Inner', onPressed: () {})],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('More')),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );
      handle.dispose();
    });
  });

  group('MyRefreshTrigger', () {
    testWidgets('refreshes through a custom semantics action', (tester) async {
      final handle = tester.ensureSemantics();
      var refreshes = 0;
      await pumpApp(
        tester,
        MyRefreshTrigger(
          onRefresh: () async => refreshes++,
          child: ListView(children: const [Text('Row')]),
        ),
      );
      _customAction(tester, find.text('Row'), 'Refresh');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(refreshes, 1);
      expect(
        tester.getSemantics(find.text('Refresh complete', skipOffstage: false)),
        isSemantics(isLiveRegion: true),
      );
      await tester.pumpAndSettle(const Duration(seconds: 1));
      handle.dispose();
    });
  });
}
