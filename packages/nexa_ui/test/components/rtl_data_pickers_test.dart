import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// Pumps [child] in the test app under right-to-left text.
Future<void> _pumpRtl(WidgetTester tester, Widget child, {Size? size}) =>
    pumpApp(
      tester,
      Directionality(textDirection: TextDirection.rtl, child: child),
      size: size,
    );

/// The element of a private widget type, found by name.
Finder _byTypeName(String name) =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

double _x(WidgetTester tester, Finder finder) => tester.getCenter(finder).dx;

/// Finds a MyButton icon (drawn as a RichText glyph, not an Icon widget).
Finder _glyph(IconData icon) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText &&
      widget.text.toPlainText() == String.fromCharCode(icon.codePoint),
);

/// Loads the real Geist and Lucide fonts, so the calendar header text fits
/// (the default test font draws every glyph one em wide).
Future<void> _loadFonts() async {
  final geist = FontLoader('packages/nexa_theme/Geist')
    ..addFont(
      rootBundle.load('packages/nexa_theme/lib/fonts/geist/Geist-Variable.ttf'),
    );
  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(
      rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
    );
  await geist.load();
  await lucide.load();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('calendar arrows point outwards and page by reading order', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      SingleChildScrollView(
        child: MyCalendarPickerDialog(
          selectionMode: MyCalendarSelectionMode.single,
          initial: MyCalendarValue.single(DateTime(2024, 3, 10)),
        ),
      ),
      size: const Size(800, 1400),
    );
    await tester.pumpAndSettle();

    // The previous button leads (on the right) and points right.
    final prev = _glyph(LucideIcons.arrowRight);
    final next = _glyph(LucideIcons.arrowLeft);
    expect(prev, findsOneWidget);
    expect(next, findsOneWidget);
    expect(_x(tester, prev), greaterThan(_x(tester, next)));

    await tester.tap(prev);
    await tester.pumpAndSettle();
    expect(find.textContaining('February 2024'), findsOneWidget);
    await tester.tap(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.textContaining('April 2024'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('range picker puts quick ranges at the start in RTL', (
    tester,
  ) async {
    setSurface(tester, const Size(1200, 2000));
    // The dialog is pushed on the Navigator, so the direction wraps it.
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, navigator) => MyUILayer(
          theme: MyColorScheme.fromName('blue'),
          // Inside the layer, whose localizations set the direction too.
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: navigator!,
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => MyDatePicker.range(
                  context: context,
                  firstDate: DateTime(2024, 3),
                  lastDate: DateTime(2024, 4, 30),
                  currentDate: DateTime(2024, 3, 15),
                  initialDateRange: DateTimeRange(
                    start: DateTime(2024, 3, 4),
                    end: DateTime(2024, 3, 8),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final quick = find.byType(MyQuickSelectorWidget);
    expect(quick, findsOneWidget);
    expect(_x(tester, quick), greaterThan(_x(tester, find.text('15').first)));

    // The selected start day rounds its start (right) corners.
    final startDay = tester.widget<Container>(
      find
          .ancestor(of: find.text('4').first, matching: find.byType(Container))
          .first,
    );
    final radius =
        (startDay.decoration! as BoxDecoration).borderRadius!
            as BorderRadiusDirectional;
    expect(radius.topStart, isNot(Radius.zero));
    expect(radius.topEnd, Radius.zero);
    expect(radius.resolve(TextDirection.rtl).topRight, isNot(Radius.zero));
    await disposeApp(tester);
  });

  testWidgets('color picker hue slider runs from the right in RTL', (
    tester,
  ) async {
    final changed = <Color>[];
    await _pumpRtl(
      tester,
      Center(
        child: SizedBox(
          width: 360,
          child: MyColorPicker(
            value: const Color(0xFFFF0000),
            presentation: MyColorPickerPresentation.inline,
            showAlpha: true,
            onChanged: changed.add,
          ),
        ),
      ),
      size: const Size(800, 1400),
    );
    final hue = tester.getRect(_byTypeName('_HueSlider'));
    // A quarter of the way from the reading start (the right edge).
    await tester.tapAt(Offset(hue.right - hue.width / 4, hue.center.dy));
    await tester.pumpAndSettle();
    expect(HSVColor.fromColor(changed.last).hue, closeTo(90, 3));

    final alpha = tester.getRect(_byTypeName('_AlphaSlider'));
    await tester.tapAt(Offset(alpha.right - alpha.width / 4, alpha.center.dy));
    await tester.pumpAndSettle();
    expect(changed.last.a, closeTo(0.25, 0.05));
    await disposeApp(tester);
  });

  testWidgets('upload delete button sits at the top end corner', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      MyUpload(
        files: [
          MyUploadFile(
            id: 1,
            source: MyPickedFile.fromData(
              Uint8List(10),
              name: 'a.png',
              path: 'a.png',
            ),
          ),
        ],
        onChange: (_, _) {},
      ),
    );
    // The delete button moves to the top end corner: the left in RTL.
    final close = find.byIcon(Icons.close_rounded);
    final thumb = find.byType(MyImage);
    expect(
      tester.getTopLeft(close).dx,
      moreOrLessEquals(tester.getTopLeft(thumb).dx + 2, epsilon: 1),
    );
    expect(_x(tester, close), lessThan(_x(tester, thumb)));
    await disposeApp(tester);
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  testWidgets('tree chevron points left and arrowLeft expands in RTL', (
    tester,
  ) async {
    var nodes = <MyTreeNode<String>>[
      MyTreeItemNode(
        data: 'Banana',
        children: [MyTreeItemNode(data: 'Yellow Banana')],
      ),
      MyTreeItemNode(data: 'Date'),
    ];
    await _pumpRtl(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          void set(List<MyTreeNode<String>> value) =>
              setState(() => nodes = value);
          return SizedBox(
            width: 400,
            height: 600,
            child: MyTree<String>(
              nodes: nodes,
              branchLine: const MyTreeBranchLinePath(),
              onSelectionChanged: MyTree.defaultSelectionHandler(nodes, set),
              builder: (context, node) => MyTreeItem(
                onExpand: MyTree.defaultItemExpandHandler(nodes, node, set),
                child: Text(node.data),
              ),
            ),
          );
        },
      ),
    );
    final chevron = find.byIcon(LucideIcons.chevronLeft);
    expect(chevron, findsOneWidget);
    expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
    // The expand icon leads the row, on the right of the label.
    expect(_x(tester, chevron), greaterThan(_x(tester, find.text('Banana'))));

    await tester.tap(find.text('Banana'));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsOneWidget);
    // Expanded, the chevron turns down (a quarter turn counterclockwise).
    final rotation = tester.widget<AnimatedRotation>(
      find.ancestor(of: chevron, matching: find.byType(AnimatedRotation)),
    );
    expect(rotation.turns, -0.25);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Yellow Banana'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('table pins and aligns columns to the reading start', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      MyTable(
        width: 600,
        columns: [
          MyTableColumn(
            title: 'Pinned',
            field: 'name',
            fixed: MyTableColumnFixed.start,
            width: 150,
          ),
          MyTableColumn(
            title: 'Age',
            field: 'age',
            width: 300,
            align: MyTableColumnAlign.start,
          ),
          MyTableColumn(
            title: 'Last',
            field: 'name',
            fixed: MyTableColumnFixed.end,
            width: 150,
          ),
        ],
        data: const [
          {'name': 'Alice', 'age': 25},
        ],
      ),
    );
    final table = tester.getRect(find.byType(MyTable));
    expect(
      tester.getTopRight(find.text('Pinned')).dx,
      greaterThan(table.right - 150),
    );
    expect(tester.getTopLeft(find.text('Last')).dx, lessThan(table.left + 150));

    // Start-aligned content hugs the right edge of its cell.
    final age = find.text('25');
    final cell = find.ancestor(of: age, matching: find.byType(DecoratedBox));
    expect(_x(tester, age), greaterThan(_x(tester, cell.first)));

    // The thick border of the start-pinned column faces the scrolling ones.
    final pinned = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('Pinned'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final border = (pinned.decoration as BoxDecoration).border!;
    expect((border as BorderDirectional).end.width, 2);
    await disposeApp(tester);
  });

  testWidgets('pagination chevrons mirror in RTL', (tester) async {
    await _pumpRtl(
      tester,
      MyPagination(
        page: 5,
        totalPages: 10,
        showLabel: false,
        onPageChanged: (_) {},
      ),
    );
    Finder icon(String key, IconData data) => find.descendant(
      of: find.byKey(ValueKey('my_pagination.$key')),
      matching: _glyph(data),
    );

    expect(icon('previous', LucideIcons.chevronRight), findsOneWidget);
    expect(icon('next', LucideIcons.chevronLeft), findsOneWidget);
    expect(icon('first', LucideIcons.chevronsRight), findsOneWidget);
    expect(icon('last', LucideIcons.chevronsLeft), findsOneWidget);
    expect(
      _x(tester, find.byKey(const ValueKey('my_pagination.previous'))),
      greaterThan(_x(tester, find.byKey(const ValueKey('my_pagination.next')))),
    );
    await disposeApp(tester);
  });

  testWidgets('time counter keeps clock order but mirrors unit order', (
    tester,
  ) async {
    await _pumpRtl(
      tester,
      const MyTimeCounter(time: 185000, format: 'mm:ss', autoStart: false),
    );
    expect(_x(tester, find.text('03')), lessThan(_x(tester, find.text('05'))));
    await disposeApp(tester);

    await _pumpRtl(
      tester,
      const MyTimeCounter(
        time: 185000,
        format: 'mm:ss',
        autoStart: false,
        splitWithUnit: true,
      ),
    );
    expect(
      _x(tester, find.text('03')),
      greaterThan(_x(tester, find.text('05'))),
    );
    await disposeApp(tester);
  });
}
