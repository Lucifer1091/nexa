import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

List<Json> _rows() => [
  {'name': 'Carol', 'age': 30},
  {'name': 'Alice', 'age': 25},
  {'name': 'Bob', 'age': 35},
];

List<String> _names(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    if (const ['Alice', 'Bob', 'Carol'].contains(text.data)) text.data!,
];

/// The row checkboxes, top to bottom (the header box is excluded).
Finder _rowBoxes() =>
    find.byWidgetPredicate((w) => w is MyCheckbox && w.id != 'header');

bool _isChecked(WidgetTester tester, int row) =>
    tester.widget<MyCheckbox>(_rowBoxes().at(row)).checked ?? false;

void main() {
  testWidgets('cell taps report row index, row data and column', (
    tester,
  ) async {
    final taps = <(int, Object?, String?)>[];
    await pumpApp(
      tester,
      MyTable(
        bordered: true,
        stripe: true,
        columns: [
          MyTableColumn(title: 'Name', field: 'name'),
          MyTableColumn(
            title: 'Age',
            field: 'age',
            align: MyTableColumnAlign.right,
            ellipsis: true,
            ellipsisTitle: true,
          ),
          MyTableColumn(
            title: 'Custom',
            field: 'x',
            align: MyTableColumnAlign.center,
            cellBuilder: (context, index) => Text('custom $index'),
          ),
        ],
        data: _rows(),
        onCellTap: (index, row, col) =>
            taps.add((index, row?['name'], col.field)),
      ),
    );
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('custom 2'), findsOneWidget);
    await tester.tap(find.text('Bob'));
    await tester.tap(find.text('25'));
    expect(taps, [(2, 'Bob', 'name'), (1, 'Alice', 'age')]);
    await disposeApp(tester);
  });

  testWidgets('sortable header cycles ascending, descending, unsorted', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MyTable(
        columns: [
          MyTableColumn(title: 'Name', field: 'name', sortable: true),
          MyTableColumn(title: 'Age', field: 'age', sortable: true),
        ],
        data: _rows(),
      ),
    );
    final sortName = find.descendant(
      of: find.byType(MyGestureDetector),
      matching: find.byType(CustomPaint),
    );
    expect(_names(tester), ['Carol', 'Alice', 'Bob']);
    await tester.tap(sortName.first);
    await tester.pump();
    expect(_names(tester), ['Alice', 'Bob', 'Carol']);
    await tester.tap(sortName.first);
    await tester.pump();
    expect(_names(tester), ['Carol', 'Bob', 'Alice']);
    await tester.tap(sortName.first);
    await tester.pump();
    // Sorting by age.
    await tester.tap(sortName.last);
    await tester.pump();
    expect(_names(tester), ['Alice', 'Carol', 'Bob']);
    await disposeApp(tester);
  });

  testWidgets('row selection reports selected rows; header selects all', (
    tester,
  ) async {
    final selections = <List<dynamic>?>[];
    final rowEvents = <(int, bool)>[];
    final data = _rows();
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => MyTable(
          columns: [
            MyTableColumn(title: 'Sel', selection: true, width: 120),
            MyTableColumn(title: 'Name', field: 'name'),
          ],
          data: data,
          onSelect: (rows) => setState(() => selections.add(rows)),
          onRowSelect: (index, checked) => rowEvents.add((index, checked)),
        ),
      ),
    );
    expect(_rowBoxes(), findsNWidgets(3));
    await tester.tap(_rowBoxes().at(1));
    await tester.pump();
    expect(rowEvents, [(1, true)]);
    expect(selections.last, [
      {'name': 'Alice', 'age': 25},
    ]);
    // The parent rebuilt in onSelect; the selection must survive it.
    expect(_isChecked(tester, 1), isTrue);

    await tester.tap(
      find.byWidgetPredicate((w) => w is MyCheckbox && w.id == 'header'),
    );
    await tester.pump();
    expect(selections.last, hasLength(3));
    expect(
      [for (var i = 0; i < 3; i++) _isChecked(tester, i)],
      [true, true, true],
    );

    await tester.tap(
      find.byWidgetPredicate((w) => w is MyCheckbox && w.id == 'header'),
    );
    await tester.pump();
    expect(selections.last, isEmpty);
    await disposeApp(tester);
  });

  testWidgets('checked and selectable callbacks seed the selection', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MyTable(
        columns: [
          MyTableColumn(
            title: 'Sel',
            selection: true,
            checked: (index, row) => index == 0,
            selectable: (index, row) => index != 2,
          ),
          MyTableColumn(title: 'Name', field: 'name'),
        ],
        data: _rows(),
      ),
    );
    expect(_isChecked(tester, 0), isTrue);
    expect(_isChecked(tester, 1), isFalse);
    expect(tester.widget<MyCheckbox>(_rowBoxes().at(2)).enabled, isFalse);
    // Half selected header icon.
    expect(find.byIcon(Icons.indeterminate_check_box_rounded), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('empty, loading, headerless and scrolling tables', (
    tester,
  ) async {
    final scrolled = <double>[];
    await pumpApp(
      tester,
      Column(
        children: [
          MyTable(
            columns: [MyTableColumn(title: 'Name', field: 'name')],
            empty: const Text('nothing'),
          ),
          MyTable(
            columns: [MyTableColumn(title: 'Name', field: 'name')],
            loading: true,
            loadingWidget: const Text('busy'),
          ),
          MyTable(
            showHeader: false,
            height: 60,
            columns: [MyTableColumn(title: 'Hidden', field: 'name')],
            data: _rows(),
            onScroll: (c) => scrolled.add(c.offset),
          ),
        ],
      ),
      size: const Size(800, 1200),
    );
    expect(find.text('nothing'), findsOneWidget);
    expect(find.text('busy'), findsOneWidget);
    await tester.drag(find.text('Carol'), const Offset(0, -50));
    await tester.pump();
    expect(scrolled, isNotEmpty);
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  testWidgets('wide tables scroll horizontally', (tester) async {
    await pumpApp(
      tester,
      MyTable(
        width: 300,
        columns: [
          for (var i = 0; i < 5; i++)
            MyTableColumn(title: 'C$i', field: 'name', width: 120),
        ],
        data: _rows(),
      ),
    );
    expect(find.text('C4'), findsOneWidget);
    await tester.drag(find.text('C0'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  testWidgets('fixed columns report the right row on tap', (tester) async {
    final taps = <(int, Object?)>[];
    Widget table({double width = 400, bool loading = false}) => MyTable(
      width: width,
      loading: loading,
      columns: [
        MyTableColumn(
          title: 'Name',
          field: 'name',
          fixed: MyTableColumnFixed.left,
          width: 100,
        ),
        MyTableColumn(title: 'Age', field: 'age', width: 200),
        MyTableColumn(title: 'Age2', field: 'age', width: 200),
        MyTableColumn(
          title: 'Op',
          field: 'name',
          fixed: MyTableColumnFixed.right,
          width: 80,
          cellBuilder: (context, index) => Text('op $index'),
        ),
      ],
      data: _rows(),
      onCellTap: (index, row, col) => taps.add((index, row?['name'])),
    );
    await pumpApp(tester, table());
    await tester.tap(find.text('Bob').first);
    expect(taps.single, (2, 'Bob'));
    expect(find.text('op 0'), findsOneWidget);
    expect(find.text('op 2'), findsOneWidget);

    // Wide enough that nothing scrolls, and the loading variant.
    await tester.pumpWidget(buildTestApp(table(width: 800)));
    await tester.pumpWidget(buildTestApp(table(loading: true)));
    await tester.pump();
    await disposeApp(tester);
  });

  testWidgets('scrolling table gives unsized columns a width', (tester) async {
    await pumpApp(
      tester,
      MyTable(
        width: 400,
        columns: [
          MyTableColumn(title: 'A', field: 'name', width: 300),
          MyTableColumn(title: 'B', field: 'age', width: 300),
          MyTableColumn(title: 'C', field: 'name'),
        ],
        data: _rows(),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('C'), findsOneWidget);
    expect(
      tester
          .getSize(
            find
                .ancestor(of: find.text('C'), matching: find.byType(SizedBox))
                .last,
          )
          .width,
      greaterThanOrEqualTo(100),
    );
    await disposeApp(tester);
  });

  testWidgets('sorting mixed and null values does not throw', (tester) async {
    await pumpApp(
      tester,
      MyTable(
        columns: [
          MyTableColumn(title: 'Name', field: 'name'),
          MyTableColumn(title: 'Score', field: 'score', sortable: true),
        ],
        data: [
          {'name': 'Carol', 'score': 'N/A'},
          {'name': 'Alice', 'score': 3},
          {'name': 'Bob', 'score': null},
          {'name': 'Dave', 'score': 1.5},
        ],
      ),
    );
    List<String> names() => [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (const ['Alice', 'Bob', 'Carol', 'Dave'].contains(text.data))
          text.data!,
    ];
    final sort = find.descendant(
      of: find.byType(MyGestureDetector),
      matching: find.byType(CustomPaint),
    );
    await tester.tap(sort.first);
    await tester.pump();
    expect(tester.takeException(), isNull);
    // Numbers numerically, then other values, nulls last.
    expect(names(), ['Dave', 'Alice', 'Carol', 'Bob']);
    await tester.tap(sort.first);
    await tester.pump();
    // Descending keeps nulls last.
    expect(names(), ['Carol', 'Alice', 'Dave', 'Bob']);
    await disposeApp(tester);
  });

  testWidgets('select all skips rows that are not selectable', (tester) async {
    final selections = <List<dynamic>?>[];
    await pumpApp(
      tester,
      MyTable(
        columns: [
          MyTableColumn(
            title: 'Sel',
            selection: true,
            width: 120,
            // Row 0 is checked but locked, row 2 is locked and unchecked.
            checked: (index, row) => index == 0,
            selectable: (index, row) => index == 1,
          ),
          MyTableColumn(title: 'Name', field: 'name'),
        ],
        data: _rows(),
        onSelect: selections.add,
      ),
    );
    // The locked checked row doesn't count: nothing selectable is checked.
    expect(find.byIcon(Icons.indeterminate_check_box_rounded), findsNothing);
    final header = find.byWidgetPredicate(
      (w) => w is MyCheckbox && w.id == 'header',
    );
    await tester.tap(header);
    await tester.pump();
    expect(
      [for (final row in selections.last!) (row as Json)['name']],
      ['Carol', 'Alice'],
    );
    expect(_isChecked(tester, 2), isFalse);
    await disposeApp(tester);
  });

  testWidgets('right-pinned columns draw the border on the first one', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MyTable(
        width: 400,
        columns: [
          MyTableColumn(title: 'Name', field: 'name', width: 200),
          MyTableColumn(title: 'Age', field: 'age', width: 200),
          MyTableColumn(
            title: 'R1',
            field: 'name',
            fixed: MyTableColumnFixed.right,
            width: 100,
          ),
          MyTableColumn(
            title: 'R2',
            field: 'name',
            fixed: MyTableColumnFixed.right,
            width: 100,
          ),
        ],
        data: _rows(),
      ),
    );
    double leftBorder(String title) {
      final box = tester.widget<DecoratedBox>(
        find
            .ancestor(of: find.text(title), matching: find.byType(DecoratedBox))
            .first,
      );
      return ((box.decoration as BoxDecoration).border! as Border).left.width;
    }

    expect(leftBorder('R1'), 2);
    expect(leftBorder('R2'), isNot(2));
    await disposeApp(tester);
  });
}
