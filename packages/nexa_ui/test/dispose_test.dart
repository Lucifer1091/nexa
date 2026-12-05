import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

/// Pumps [child] inside MyUILayer, then removes it so every State disposes.
/// The leak tracker (test/flutter_test_config.dart) fails the test when a
/// controller created by the widget is not disposed.
Future<void> _pumpAndDispose(WidgetTester tester, Widget child) async {
  Widget app(Widget body) => MaterialApp(
    builder: (context, _) => MyUILayer(
      theme: MyColorScheme.fromName('blue'),
      child: Scaffold(body: body),
    ),
  );
  await tester.pumpWidget(app(child));
  await tester.pump();
  // Rebuild once: widgets must not create new controllers on every build.
  await tester.pumpWidget(app(child));
  await tester.pump();
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('MySideBar disposes its scroll controller', (tester) async {
    await _pumpAndDispose(
      tester,
      const MySideBar(
        children: [
          MySideBarItem(label: 'One', value: 1),
          MySideBarItem(label: 'Two', value: 2),
        ],
      ),
    );
  });

  testWidgets('MyTable disposes its scroll controller', (tester) async {
    await _pumpAndDispose(
      tester,
      MyTable(
        columns: [MyTableColumn(title: 'Name', field: 'name')],
        data: const [
          {'name': 'nexa'},
        ],
      ),
    );
  });

  testWidgets('MyMultiPicker disposes its column controllers', (tester) async {
    await _pumpAndDispose(
      tester,
      MyMultiPicker(
        title: 'Pick',
        onConfirm: (_) {},
        data: const [
          ['a', 'b'],
          ['c', 'd'],
        ],
        pickerHeight: 200,
        pickerItemCount: 5,
      ),
    );
  });

  testWidgets('MyMultiLinkedPicker disposes its model', (tester) async {
    await _pumpAndDispose(
      tester,
      MyMultiLinkedPicker(
        onConfirm: (_) {},
        selectedData: const ['a', 'x'],
        data: const {
          'a': ['x', 'y'],
          'b': ['z'],
        },
        columnNum: 2,
        pickerHeight: 200,
      ),
    );
  });

  testWidgets('TDPopupBottomDisplayPanel disposes its animation', (
    tester,
  ) async {
    await _pumpAndDispose(
      tester,
      const TDPopupBottomDisplayPanel(child: SizedBox(height: 100)),
    );
  });

  testWidgets('MySwiper keeps one page controller and disposes it', (
    tester,
  ) async {
    await _pumpAndDispose(
      tester,
      SizedBox(
        height: 120,
        child: MySwiper(
          itemCount: 3,
          itemBuilder: (context, index) => Text('Page $index'),
        ),
      ),
    );
  });
}
