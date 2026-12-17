import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// Accessibility of the data, picker and navigation components: date and
/// time pickers, color picker, upload, tree, table, data handler, number
/// ticker, time counter and pagination.

const _surface = Size(1200, 2000);

SemanticsNode _node(WidgetTester tester, Pattern label) =>
    tester.getSemantics(find.bySemanticsLabel(label).first);

/// Pumps [child] at [scale] text size and checks nothing overflows.
Future<void> _expectNoOverflowAt2x(WidgetTester tester, Widget child) async {
  await pumpApp(
    tester,
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: child,
      ),
    ),
    size: _surface,
  );
  await tester.pump(const Duration(seconds: 1));
  expect(tester.takeException(), isNull);
}

Future<void> _expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// Opens a dialog with [open] from a button.
Future<void> _openDialog(
  WidgetTester tester,
  Future<Object?> Function(BuildContext context) open,
) async {
  await pumpApp(
    tester,
    Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => unawaited(open(context)),
          child: const Text('open'),
        ),
      ),
    ),
    size: _surface,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

final _treeNodes = <MyTreeNode<String>>[
  MyTreeItemNode(
    data: 'Fruit',
    expanded: true,
    children: [
      MyTreeItemNode(data: 'Apple', selected: true),
      MyTreeItemNode(data: 'Pear'),
    ],
  ),
  MyTreeItemNode(
    data: 'Veg',
    children: [MyTreeItemNode(data: 'Leek')],
  ),
];

/// Loads the real Geist and Lucide fonts: the default test font draws every
/// glyph one em wide, which overflows the fixed-size calendar cells.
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

  group('pagination', () {
    testWidgets('page and navigation buttons are labelled buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var page = 1;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => MyPagination(
            page: page,
            totalPages: 10,
            showLabel: false,
            onPageChanged: (value) => setState(() => page = value),
          ),
        ),
      );
      expect(
        _node(tester, 'Page 1'),
        isSemantics(isButton: true, isSelected: true, isEnabled: true),
      );
      expect(
        _node(tester, 'Page 2'),
        isSemantics(isButton: true, isSelected: false, hasTapAction: true),
      );
      expect(
        _node(tester, 'Previous'),
        isSemantics(isButton: true, isEnabled: false),
      );
      expect(
        _node(tester, 'Next'),
        isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('Next pages'), findsOneWidget);
      expect(find.bySemanticsLabel('Last page'), findsOneWidget);
      await _expectGuidelines(tester);

      tester.semantics.tap(find.semantics.byLabel('Page 2'));
      await tester.pump();
      expect(page, 2);
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('pagination fits at twice the text size', (tester) async {
      await _expectNoOverflowAt2x(
        tester,
        MyPagination(page: 5, totalPages: 10, onPageChanged: (_) {}),
      );
      await disposeApp(tester);
    });
  });

  group('data handler', () {
    testWidgets('loading, error and empty states are live regions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final handler = MyDataHandler<String>();
      addTearDown(handler.dispose);
      await pumpApp(tester, handler.when(onSuccess: Text.new));
      expect(
        tester.getSemantics(find.text('No data available')),
        isSemantics(isLiveRegion: true),
      );
      handler.startLoading();
      await tester.pump();
      expect(_node(tester, 'Loading…'), isSemantics(isLiveRegion: true));
      handler.onError('boom');
      await tester.pump();
      expect(
        tester.getSemantics(find.text('Error: boom')),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
      await disposeApp(tester);
    });
  });

  group('number ticker and time counter', () {
    testWidgets('the ticker reads the final value', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        MyNumberTicker(
          initialNumber: 0,
          number: 100,
          formatter: (value) => value.toStringAsFixed(0),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('100'), findsOneWidget);
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('the ticker jumps with reduced motion', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MyNumberTicker(
              initialNumber: 0,
              number: 100,
              formatter: (value) => value.toStringAsFixed(0),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('100'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('the counter is one node with units and no live region', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        const MyTimeCounter(time: 3723000, autoStart: false),
      );
      final node = _node(tester, '1 hr. 2 min. 3 sec.');
      expect(node, isSemantics(isLiveRegion: false));
      handle.dispose();
      await disposeApp(tester);
    });
  });

  group('table', () {
    List<Json> rows() => [
      {'name': 'Bob', 'age': 2},
      {'name': 'Ann', 'age': 1},
    ];

    testWidgets('headers, sort buttons and selection are announced', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        MyTable(
          rowHeight: 32,
          columns: [
            MyTableColumn(field: 'sel', selection: true, width: 120),
            MyTableColumn(title: 'Name', field: 'name', sortable: true),
            MyTableColumn(title: 'Age', field: 'age'),
          ],
          data: rows(),
        ),
        size: _surface,
      );
      expect(_node(tester, 'Age'), isSemantics(isHeader: true));
      expect(
        _node(tester, 'Name'),
        isSemantics(
          isHeader: true,
          isButton: true,
          value: 'Not sorted',
          hasTapAction: true,
        ),
      );
      expect(
        _node(tester, 'Select all rows'),
        isSemantics(isChecked: false, hasTapAction: true),
      );

      tester.semantics.tap(find.semantics.byLabel('Select row 1'));
      await tester.pump();
      expect(_node(tester, 'Select row 1'), isSemantics(isChecked: true));
      expect(
        _node(tester, 'Select all rows'),
        isSemantics(isCheckStateMixed: true),
      );

      tester.semantics.tap(find.semantics.byLabel('Name'));
      await tester.pump();
      expect(_node(tester, 'Name'), isSemantics(value: 'Sorted ascending'));
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('a sortable header sorts with the keyboard', (tester) async {
      await pumpApp(
        tester,
        MyTable(
          columns: [
            MyTableColumn(title: 'Name', field: 'name', sortable: true),
          ],
          data: rows(),
        ),
        size: _surface,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('Ann')).dy,
        lessThan(tester.getTopLeft(find.text('Bob')).dy),
      );
      await disposeApp(tester);
    });

    testWidgets('the empty state is a live region', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        MyTable(
          columns: [MyTableColumn(title: 'Name', field: 'name')],
          data: const [],
          empty: const Text('Nothing'),
        ),
      );
      expect(
        tester.getSemantics(find.text('Nothing')),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
      await disposeApp(tester);
    });
  });

  group('tree', () {
    Widget tree() => MyTree<String>(
      nodes: _treeNodes,
      builder: (context, node) =>
          MyTreeItem(onExpand: (_) {}, onTap: () {}, child: Text(node.data)),
    );

    testWidgets('rows expose expanded, selected, mixed and level', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, tree());
      expect(
        _node(tester, 'Fruit'),
        isSemantics(isExpanded: true, isCheckStateMixed: true, hint: 'Level 1'),
      );
      expect(
        _node(
          tester,
          'Fruit',
        ).getSemanticsData().hasAction(SemanticsAction.collapse),
        isTrue,
      );
      expect(
        _node(tester, 'Apple'),
        isSemantics(isSelected: true, hint: 'Level 2'),
      );
      expect(_node(tester, 'Veg'), isSemantics(isExpanded: false));
      expect(
        _node(
          tester,
          'Veg',
        ).getSemanticsData().hasAction(SemanticsAction.expand),
        isTrue,
      );
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('rows fit at twice the text size', (tester) async {
      await _expectNoOverflowAt2x(tester, tree());
      await disposeApp(tester);
    });
  });

  group('upload', () {
    testWidgets('add and delete buttons are labelled, progress is a value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final files = [
        MyUploadFile(
          id: 1,
          source: MyPickedFile.fromData(
            Uint8List(4),
            name: 'cat.png',
            path: 'cat.png',
          ),
          status: MyUploadFileStatus.loading,
          progress: 40,
        ),
      ];
      final removed = <int>[];
      await pumpApp(
        tester,
        MyUpload(
          files: files,
          multiple: true,
          onChange: (changed, type) {
            if (type == MyUploadType.remove) removed.add(changed.single.id);
          },
        ),
      );
      expect(
        _node(tester, 'Upload image'),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        _node(tester, 'cat.png'),
        isSemantics(isImage: true, value: '40%'),
      );
      expect(
        _node(tester, 'Remove cat.png'),
        isSemantics(isButton: true, hasTapAction: true),
      );
      tester.semantics.tap(find.semantics.byLabel('Remove cat.png'));
      await tester.pump();
      expect(removed, [1]);
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('a finished upload is announced', (tester) async {
      final announcements = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
            message,
          ) async {
            final data = (message as Map)['data'] as Map;
            announcements.add(data['message'] as String);
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler(SystemChannels.accessibility, null),
      );
      final dog = MyPickedFile.fromData(
        Uint8List(4),
        name: 'dog.png',
        path: 'dog.png',
      );
      MyUploadFile file(MyUploadFileStatus status) =>
          MyUploadFile(id: 1, source: dog, status: status);
      final notifier = ValueNotifier([file(MyUploadFileStatus.loading)]);
      addTearDown(notifier.dispose);
      await pumpApp(
        tester,
        ValueListenableBuilder(
          valueListenable: notifier,
          builder: (context, files, _) => MyUpload(files: files),
        ),
      );
      notifier.value = [file(MyUploadFileStatus.success)];
      await tester.pump();
      expect(announcements, ['dog.png uploaded']);
      notifier.value = [file(MyUploadFileStatus.loading)];
      await tester.pump();
      notifier.value = [file(MyUploadFileStatus.error)];
      await tester.pump();
      expect(announcements.last, 'dog.png: Error');
      await disposeApp(tester);
    });
  });

  group('color picker', () {
    testWidgets('sliders are adjustable and buttons labelled', (tester) async {
      final handle = tester.ensureSemantics();
      var color = const Color(0xFFFF0000);
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 360,
            child: MyColorPicker(
              value: color,
              showAlpha: true,
              presentation: MyColorPickerPresentation.inline,
              onChanged: (value) => setState(() => color = value),
            ),
          ),
        ),
        size: _surface,
      );
      expect(
        _node(tester, 'Hue'),
        isSemantics(
          isSlider: true,
          value: '0°',
          increasedValue: '10°',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      expect(
        _node(tester, 'Opacity'),
        isSemantics(isSlider: true, value: '100%'),
      );
      expect(
        _node(tester, 'Color'),
        isSemantics(isSlider: true, value: 'Saturation 100%, Brightness 100%'),
      );
      expect(
        _node(tester, 'Pick a color from the screen'),
        isSemantics(isButton: true),
      );
      tester.semantics.increase(find.semantics.byLabel('Hue'));
      await tester.pump();
      expect(HSVColor.fromColor(color).hue.round(), 10);
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('the hue slider moves with the arrow keys', (tester) async {
      var color = const Color(0xFFFF0000);
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 360,
            child: MyColorPicker(
              value: color,
              presentation: MyColorPickerPresentation.inline,
              onChanged: (value) => setState(() => color = value),
            ),
          ),
        ),
        size: _surface,
      );
      // Plane first, then the hue slider.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pump();
      expect(HSVColor.fromColor(color).hue.round(), 36);
      await disposeApp(tester);
    });

    testWidgets('recent colors read their hex value and selection', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final history = MyColorHistoryController();
      addTearDown(history.dispose);
      history.add(const Color(0xFF00FF00));
      await pumpApp(
        tester,
        MyRecentColorsScope(
          controller: history,
          child: const SizedBox(
            width: 360,
            child: MyColorPicker(
              value: Color(0xFF00FF00),
              presentation: MyColorPickerPresentation.inline,
            ),
          ),
        ),
        size: _surface,
      );
      tester.semantics.tap(find.semantics.byLabel('Recent colors'));
      await tester.pump();
      expect(
        _node(tester, '#00FF00'),
        isSemantics(isButton: true, isSelected: true),
      );
      handle.dispose();
      await disposeApp(tester);
    });
  });

  group('date and time pickers', () {
    testWidgets('calendar days carry the full date and state', (tester) async {
      final handle = tester.ensureSemantics();
      await _openDialog(
        tester,
        (context) => MyDatePicker.date(
          context: context,
          initial: DateTime(2024, 5, 15),
          firstDate: DateTime(2024, 5, 3),
          lastDate: DateTime(2024, 5, 31),
        ),
      );
      expect(
        _node(tester, RegExp(r'^15, .*May 15, 2024')),
        isSemantics(isButton: true, isSelected: true, isEnabled: true),
      );
      expect(
        _node(tester, RegExp(r'^2, .*May 2, 2024')),
        isSemantics(isButton: true, isEnabled: false),
      );
      expect(
        _node(tester, 'Previous month'),
        isSemantics(isButton: true, isEnabled: false),
      );
      expect(
        _node(tester, 'Next month'),
        isSemantics(isButton: true, isEnabled: false),
      );
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('range days announce start, end and in range', (tester) async {
      final handle = tester.ensureSemantics();
      await _openDialog(
        tester,
        (context) => MyDatePicker.range(
          context: context,
          firstDate: DateTime(2024, 5),
          lastDate: DateTime(2024, 5, 31),
          currentDate: DateTime(2024, 5, 20),
          initialDateRange: DateTimeRange(
            start: DateTime(2024, 5, 10),
            end: DateTime(2024, 5, 12),
          ),
        ),
      );
      expect(
        _node(tester, RegExp(r'Start date.*May 10, 2024')),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        _node(tester, RegExp(r'^11, .*May 11, 2024$')),
        isSemantics(isSelected: true),
      );
      expect(
        _node(tester, RegExp(r'End date.*May 12, 2024')),
        isSemantics(isSelected: true),
      );
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('time picker hour and minute are adjustable buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _openDialog(
        tester,
        (context) => MyDatePicker.time(
          context: context,
          initial: const TimeOfDay(hour: 9, minute: 30),
          use24HrFormat: true,
        ),
      );
      final hour = find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.value ?? '').endsWith(' 09'),
      );
      expect(
        tester.getSemantics(hour.first),
        isSemantics(
          isButton: true,
          isSelected: true,
          hasTapAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('the duration dial is an adjustable slider', (tester) async {
      final handle = tester.ensureSemantics();
      await _openDialog(
        tester,
        (context) => MyDatePicker.duration(
          context: context,
          initial: const Duration(minutes: 5),
        ),
      );
      final dial = find.semantics.byFlag(SemanticsFlag.isSlider);
      expect(
        dial.evaluate().single,
        isSemantics(label: 'Select duration', value: '0 hr. 5 min.'),
      );
      tester.semantics.increase(dial);
      await tester.pumpAndSettle();
      expect(dial.evaluate().single, isSemantics(value: '0 hr. 6 min.'));
      handle.dispose();
      await disposeApp(tester);
    });
  });

  group('large text', () {
    testWidgets('table fits at twice the text size', (tester) async {
      await _expectNoOverflowAt2x(
        tester,
        MyTable(
          columns: [
            MyTableColumn(title: 'Name', field: 'name', sortable: true),
          ],
          data: const [
            {'name': 'Ann'},
          ],
        ),
      );
      await disposeApp(tester);
    });

    testWidgets('time counter fits at twice the text size', (tester) async {
      await _expectNoOverflowAt2x(
        tester,
        const MyTimeCounter(time: 3723000, autoStart: false),
      );
      await disposeApp(tester);
    });

    testWidgets('upload fits at twice the text size', (tester) async {
      await _expectNoOverflowAt2x(
        tester,
        const MyUpload(
          files: [MyUploadFile(id: 1, status: MyUploadFileStatus.error)],
        ),
      );
      await disposeApp(tester);
    });

    testWidgets('inline color picker fits at twice the text size', (
      tester,
    ) async {
      await _expectNoOverflowAt2x(
        tester,
        const SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: MyColorPicker(
              value: Color(0xFF3366FF),
              presentation: MyColorPickerPresentation.inline,
            ),
          ),
        ),
      );
      await disposeApp(tester);
    });
  });
}
