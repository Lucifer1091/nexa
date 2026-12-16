import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _cities = ['Guangzhou', 'Shaoguan', 'Shenzhen', 'Zhuhai', 'Shantou'];

const _regions = {
  'Guangdong': {
    'Shenzhen': ['Nanshan', 'Futian'],
    'Guangzhou': ['Huadu'],
  },
  'Zhejiang': {
    'Hangzhou': ['Xihu', 'Yuhang', 'Xiaoshan'],
    'Ningbo': ['Beilun'],
  },
};

/// Pumps [child] as the Navigator's home route so bottom sheets can be shown
/// from its context (pumpApp puts the child above the Navigator).
Future<void> _pumpRouted(WidgetTester tester, Widget child) =>
    pumpApp(tester, child, size: const Size(800, 1200));

/// Pumps a button that runs [open] with a context below the Navigator.
Future<void> _pumpLauncher(
  WidgetTester tester,
  void Function(BuildContext context) open,
) async {
  await _pumpRouted(
    tester,
    Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => open(context),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

/// Scrolls the wheel holding [item] by [rows] rows (positive scrolls down
/// the list, that is towards later items).
Future<void> _scrollWheel(WidgetTester tester, String item, int rows) async {
  await tester.drag(
    find.text(item),
    Offset(0, -40.0 * rows),
    warnIfMissed: false,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('MyPicker.showMultiPicker', () {
    testWidgets('confirm reports the initial indexes', (tester) async {
      List<int>? confirmed;
      await _pumpLauncher(tester, (context) {
        unawaited(
          MyPicker.showMultiPicker<void>(
            context,
            title: 'Select Region',
            initialIndexes: const [2],
            data: const [_cities],
            onConfirm: (selected) {
              confirmed = selected.cast<int>();
              Navigator.of(context).pop();
            },
          ),
        );
      });
      expect(find.text('Select Region'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(confirmed, [2]);
      expect(find.text('Select Region'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('scrolling a column changes the selection', (tester) async {
      List<int>? confirmed;
      await _pumpLauncher(tester, (context) {
        unawaited(
          MyPicker.showMultiPicker<void>(
            context,
            title: 'Time',
            data: const [
              ['2020', '2021', '2022', '2023'],
              ['Spring', 'Summer', 'Autumn', 'Winter'],
            ],
            trailingText: 'Done',
            leadingText: 'Close',
            onConfirm: (selected) => confirmed = selected.cast<int>(),
          ),
        );
      });
      await _scrollWheel(tester, '2020', 2);
      await _scrollWheel(tester, 'Spring', 1);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(confirmed, [2, 1]);

      // Without onCancel the left button closes the sheet.
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Time'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('onCancel receives the current indexes', (tester) async {
      List<int>? cancelled;
      await _pumpLauncher(tester, (context) {
        unawaited(
          MyPicker.showMultiPicker<void>(
            context,
            data: const [_cities],
            initialIndexes: const [1],
            onConfirm: null,
            onCancel: (selected) {
              cancelled = selected.cast<int>();
              Navigator.of(context).pop();
            },
          ),
        );
      });
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(cancelled, [1]);
      await disposeApp(tester);
    });

    testWidgets('itemBuilder renders custom items', (tester) async {
      await _pumpLauncher(tester, (context) {
        unawaited(
          MyPicker.showMultiPicker<void>(
            context,
            data: const [_cities],
            onConfirm: (_) {},
            customSelectWidget: const SizedBox(height: 40),
            itemBuilder:
                (context, content, column, index, calculator, distance) {
                  calculator
                    ..calculateColor(context, distance)
                    ..calculateFontWeight(context, distance)
                    ..calculateFont(context, distance);
                  return Text('[$content]');
                },
          ),
        );
      });
      expect(find.text('[Guangzhou]'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });
  });

  group('MyPicker.showMultiLinkedPicker', () {
    testWidgets('confirm reports the initial path', (tester) async {
      List<dynamic>? confirmed;
      await _pumpLauncher(tester, (context) {
        unawaited(
          MyPicker.showMultiLinkedPicker(
            context,
            title: 'Region',
            data: _regions,
            columnNum: 3,
            initialData: const ['Zhejiang', 'Hangzhou', 'Yuhang'],
            onConfirm: (selected) => confirmed = List.of(selected),
          ),
        );
      });
      expect(find.text('Region'), findsOneWidget);
      expect(find.text('Xihu'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(confirmed, ['Zhejiang', 'Hangzhou', 'Yuhang']);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Region'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('scrolling a parent column refreshes its children', (
      tester,
    ) async {
      List<dynamic>? confirmed;
      List<dynamic>? cancelled;
      await _pumpLauncher(tester, (context) {
        unawaited(
          MyPicker.showMultiLinkedPicker(
            context,
            data: _regions,
            columnNum: 3,
            // Unknown entries fall back to the first item of each column.
            initialData: const ['Nowhere'],
            onConfirm: (selected) => confirmed = List.of(selected),
            onCancel: (selected) {
              cancelled = List.of(selected);
              Navigator.of(context).pop();
            },
          ),
        );
      });
      expect(find.text('Nanshan'), findsOneWidget);
      await _scrollWheel(tester, 'Guangdong', 1);
      expect(find.text('Nanshan'), findsNothing);
      expect(find.text('Xihu'), findsOneWidget);
      await _scrollWheel(tester, 'Hangzhou', 1);
      expect(find.text('Beilun'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(confirmed, ['Zhejiang', 'Ningbo', 'Beilun']);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(cancelled, ['Zhejiang', 'Ningbo', 'Beilun']);
      await disposeApp(tester);
    });
  });

  group('MyMultiLinkedPickerModel', () {
    test('handles leaf values and short paths', () {
      final model = MyMultiLinkedPickerModel(
        data: const {
          'a': {
            'x': 'leaf',
            'y': ['1', '2'],
          },
          'b': ['only'],
        },
        columnNum: 3,
        initialData: const ['a', 'x'],
      );
      addTearDown(model.dispose);
      expect(model.selectedData, ['a', 'x', 'leaf']);
      expect(model.presentData[2], ['leaf']);

      model.refreshPresentDataAndController(1, 1, false);
      expect(model.selectedData, ['a', 'y', '1']);

      model.refreshPresentDataAndController(0, 1, false);
      expect(model.selectedData.first, 'b');
      expect(model.presentData[1], ['only']);
    });
  });

  testWidgets('MyMultiPicker can be embedded directly', (tester) async {
    List<int>? confirmed;
    await pumpApp(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: MyMultiPicker(
          title: null,
          data: const [_cities],
          pickerHeight: 200,
          pickerItemCount: 5,
          titleHeight: 48,
          topRadius: 0,
          backgroundColor: Colors.white,
          onConfirm: (selected) => confirmed = selected.cast<int>(),
        ),
      ),
    );
    await _scrollWheel(tester, 'Guangzhou', 3);
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    expect(confirmed, [3]);
    await disposeApp(tester);
  });

  testWidgets('MyPickerItem follows a replaced scroll controller', (
    tester,
  ) async {
    final first = _CountingController();
    final second = _CountingController();
    addTearDown(second.dispose);

    Widget build(FixedExtentScrollController controller) => SizedBox(
      height: 200,
      child: ListWheelScrollView(
        controller: controller,
        itemExtent: 40,
        children: [
          for (var i = 0; i < 5; i++)
            MyPickerItem(
              fixedExtentScrollController: controller,
              colIndex: 0,
              index: i,
              content: 'Row $i',
              itemHeight: 40,
            ),
        ],
      ),
    );

    await pumpApp(tester, build(first));
    expect(first.listeners, greaterThan(0));
    final rows = first.listeners;

    await tester.pumpWidget(buildTestApp(build(second)));
    // Like the picker, dispose the old controller once it is replaced.
    first.dispose();
    expect(first.listeners, 0);
    expect(second.listeners, rows);

    // Scrolling the new controller still restyles the rows.
    second.jumpToItem(3);
    await tester.pump();
    expect(tester.takeException(), isNull);
    final selected = tester.widget<MyText>(
      find.widgetWithText(MyText, 'Row 3'),
    );
    expect(selected.style?.fontWeight, FontWeight.w600);
    await disposeApp(tester);
  });
}

class _CountingController extends FixedExtentScrollController {
  int listeners = 0;

  @override
  void addListener(VoidCallback listener) {
    listeners++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    listeners--;
    super.removeListener(listener);
  }
}
