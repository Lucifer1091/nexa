import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

List<ActionSheetItem> _items(int n, {bool icons = false, String? group}) => [
  for (var i = 0; i < n; i++)
    ActionSheetItem(
      label: 'Option $i',
      icon: icons ? const Icon(Icons.star) : null,
      group: group,
    ),
];

const _tall = Size(800, 1400);

void main() {
  testWidgets('list sheet selects an item and closes', (tester) async {
    final context = await pumpNavContext(tester, size: _tall);
    final selected = <String>[];
    var closed = 0;
    MyActionSheet(
      context,
      visible: true,
      description: 'Pick one',
      items: _items(4),
      onSelected: (item, index) => selected.add('${item.label}@$index'),
      onClose: () => closed++,
    );
    await tester.pumpAndSettle();
    expect(find.text('Pick one'), findsOneWidget);
    await tester.tap(find.text('Option 2'));
    await tester.pumpAndSettle();
    expect(selected, ['Option 2@2']);
    expect(find.text('Option 0'), findsNothing);
    expect(closed, 1);
  });

  testWidgets('disabled items ignore taps; cancel calls onCancel', (
    tester,
  ) async {
    final context = await pumpNavContext(tester, size: _tall);
    var selected = 0;
    var cancelled = 0;
    MyActionSheet.showListActionSheet(
      context,
      align: MyActionSheetAlign.left,
      cancelText: 'Nope',
      items: [
        ActionSheetItem(
          label: 'Off',
          disabled: true,
          icon: const Icon(Icons.close),
        ),
        ActionSheetItem(
          label: 'Badge',
          icon: const Icon(Icons.mail),
          badge: const MyBadge(MyBadgeType.message, count: 3),
        ),
      ],
      onSelected: (_, _) => selected++,
      onCancel: () => cancelled++,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    expect(selected, 0);
    expect(find.text('Off'), findsOneWidget);
    await tester.tap(find.text('Nope'));
    await tester.pumpAndSettle();
    expect(cancelled, 1);
    expect(find.text('Off'), findsNothing);
  });

  testWidgets('tapping the overlay closes the sheet unless disabled', (
    tester,
  ) async {
    final context = await pumpNavContext(tester, size: _tall);
    MyActionSheet.showListActionSheet(
      context,
      items: _items(2),
      align: MyActionSheetAlign.right,
      closeOnOverlayClick: false,
      showCancel: false,
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Option 0'), findsOneWidget);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();

    MyActionSheet.showListActionSheet(context, items: _items(2));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Option 0'), findsNothing);
  });

  testWidgets('only one sheet per navigator is open at a time', (tester) async {
    final context = await pumpNavContext(tester, size: _tall);
    MyActionSheet.showListActionSheet(
      context,
      items: [ActionSheetItem(label: 'A')],
    );
    MyActionSheet.showListActionSheet(
      context,
      items: [ActionSheetItem(label: 'B')],
    );
    await tester.pumpAndSettle();
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsNothing);
  });

  testWidgets('grid sheet selects an item', (tester) async {
    final context = await pumpNavContext(tester, size: _tall);
    final selected = <int>[];
    MyActionSheet.showGridActionSheet(
      context,
      items: _items(8, icons: true),
      description: 'Grid',
      onSelected: (_, index) => selected.add(index),
    );
    await tester.pumpAndSettle();
    expect(find.text('Grid'), findsOneWidget);
    await tester.tap(find.text('Option 5'));
    await tester.pumpAndSettle();
    expect(selected, [5]);
    expect(find.text('Option 5'), findsNothing);
  });

  testWidgets('grid sheet with pagination swipes pages', (tester) async {
    final context = await pumpNavContext(tester, size: _tall);
    final selected = <int>[];
    MyActionSheet.showGridActionSheet(
      context,
      items: _items(12, icons: true),
      showPagination: true,
      count: 8,
      onSelected: (_, index) => selected.add(index),
    );
    await tester.pumpAndSettle();
    expect(find.text('Option 0'), findsOneWidget);
    await tester.fling(find.text('Option 0'), const Offset(-600, 0), 1500);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Option 9'));
    await tester.pumpAndSettle();
    expect(selected, [9]);
  });

  testWidgets('scrollable grid sheet and badges', (tester) async {
    final context = await pumpNavContext(tester, size: _tall);
    var cancelled = 0;
    MyActionSheet.showGridActionSheet(
      context,
      items: [
        ..._items(10, icons: true),
        ActionSheetItem(
          label: 'Badged',
          icon: const Icon(Icons.mail),
          badge: const MyBadge(MyBadgeType.redPoint),
        ),
      ],
      scrollable: true,
      rows: 1,
      onCancel: () => cancelled++,
    );
    await tester.pumpAndSettle();
    expect(find.text('Option 0'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(cancelled, 1);
  });

  testWidgets('group sheet groups items by group name', (tester) async {
    final context = await pumpNavContext(tester, size: _tall);
    final selected = <String>[];
    MyActionSheet.showGroupActionSheet(
      context,
      items: [
        ..._items(3, icons: true, group: 'Share'),
        ActionSheetItem(
          label: 'Copy',
          icon: const Icon(Icons.copy),
          group: 'Edit',
        ),
        ActionSheetItem(label: 'Hidden'),
      ],
      onSelected: (item, _) => selected.add(item.label),
    );
    await tester.pumpAndSettle();
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Hidden'), findsNothing);
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(selected, ['Copy']);
  });

  testWidgets('MyActionSheet open() and close()', (tester) async {
    final context = await pumpNavContext(tester, size: _tall);
    final sheet = MyActionSheet(
      context,
      theme: MyActionSheetTheme.grid,
      items: _items(3, icons: true),
    )..open();
    await tester.pumpAndSettle();
    expect(find.text('Option 1'), findsOneWidget);
    sheet.close();
    await tester.pumpAndSettle();
    expect(find.text('Option 1'), findsNothing);

    MyActionSheet(
      context,
      theme: MyActionSheetTheme.group,
      showOverlay: false,
      items: _items(2, icons: true, group: 'G'),
    ).show();
    await tester.pumpAndSettle();
    expect(find.text('G'), findsOneWidget);
  });
}
