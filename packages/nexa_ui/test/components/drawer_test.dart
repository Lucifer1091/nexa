import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _size = Size(800, 1200);

void main() {
  testWidgets('MyDrawer shows items, reports taps and closes', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    final taps = <String>[];
    var closes = 0;
    final drawer = MyDrawer(
      context,
      visible: true,
      title: 'Menu',
      footer: const Text('footer'),
      items: [
        for (var i = 0; i < 5; i++)
          MyDrawerItem(title: 'Item $i', icon: const Icon(Icons.star)),
      ],
      onItemTap: (index, item) => taps.add('$index:${item.title}'),
      onClose: () => closes++,
    );
    await tester.pumpAndSettle();
    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('footer'), findsOneWidget);
    await tester.tap(find.text('Item 3'));
    await tester.pumpAndSettle();
    expect(taps, ['3:Item 3']);

    // Showing again while open is a no-op.
    drawer.show();
    await tester.pumpAndSettle();

    drawer.close();
    await tester.pumpAndSettle();
    expect(find.text('Menu'), findsNothing);
    expect(closes, 1);
  });

  testWidgets('MyDrawer closes on overlay tap and can reopen', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    var closes = 0;
    final drawer = MyDrawer(
      context,
      placement: MyDrawerPlacement.left,
      titleWidget: const Text('Custom title'),
      drawerTop: 50,
      width: 300,
      bordered: false,
      showLastBorder: false,
      hover: false,
      backgroundColor: Colors.white,
      items: [MyDrawerItem(title: 'Only', content: const Text('content'))],
      onClose: () => closes++,
    )..open();
    await tester.pumpAndSettle();
    expect(find.text('Custom title'), findsOneWidget);
    await tester.tapAt(const Offset(780, 600));
    await tester.pumpAndSettle();
    expect(find.text('Custom title'), findsNothing);
    expect(closes, 1);

    drawer.open();
    await tester.pumpAndSettle();
    expect(find.text('Custom title'), findsOneWidget);
    drawer.close();
    await tester.pumpAndSettle();
    expect(closes, 2);
  });

  testWidgets('MyDrawer with custom content and no overlay', (tester) async {
    final context = await pumpNavContext(tester, size: _size);
    MyDrawer(
      context,
      visible: true,
      showOverlay: false,
      content: const Center(child: Text('custom content')),
    );
    await tester.pumpAndSettle();
    expect(find.text('custom content'), findsOneWidget);
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
  });

  testWidgets('MyDrawerWidget renders standalone', (tester) async {
    await pumpNavApp(
      tester,
      (_) => MyDrawerWidget(
        title: 'Standalone',
        items: [
          MyDrawerItem(title: 'A'),
          MyDrawerItem(title: 'B'),
        ],
      ),
      size: _size,
    );
    expect(find.text('Standalone'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });
}
