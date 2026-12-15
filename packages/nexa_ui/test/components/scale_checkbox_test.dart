import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _count = 1000;
final _ids = [for (var i = 0; i < _count; i++) 'id$i'];

void main() {
  group('MyCheckboxGroup scale', () {
    late Map<String, int> builds;
    late MyCheckboxGroupController controller;
    late List<List<String>> changes;

    Widget lazyGroup({List<String>? ids, List<String>? checkedIds}) =>
        MyCheckboxGroup(
          controller: controller,
          ids: ids,
          checkedIds: checkedIds,
          onChangeGroup: changes.add,
          child: ListView.builder(
            itemCount: _count,
            itemExtent: 48,
            itemBuilder: (context, i) => MyCheckbox(
              id: _ids[i],
              title: 'Item $i',
              customIconBuilder: (context, checked) {
                builds.update(_ids[i], (n) => n + 1, ifAbsent: () => 1);
                return Text(checked ?? false ? 'on $i' : 'off $i');
              },
            ),
          ),
        );

    setUp(() {
      builds = {};
      controller = MyCheckboxGroupController();
      changes = [];
    });

    testWidgets('toggleAll covers 1,000 lazily built checkboxes via ids', (
      tester,
    ) async {
      await pumpApp(tester, lazyGroup(ids: _ids), size: const Size(400, 600));
      // Only the visible rows are built.
      expect(builds.length, lessThan(40));
      expect(controller.hasUnchecked(), isTrue);

      controller.toggleAll(true);
      await tester.pump();
      expect(changes, hasLength(1));
      expect(changes.single, hasLength(_count));
      expect(controller.allChecked(), hasLength(_count));
      expect(controller.hasUnchecked(), isFalse);
      expect(controller.hasUnchecked(_count), isFalse);

      // An unbuilt checkbox shows the group's state once scrolled to.
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(900 * 48);
      await tester.pump();
      expect(find.text('on 900'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('checkedIds reach checkboxes that are not built yet', (
      tester,
    ) async {
      await pumpApp(
        tester,
        lazyGroup(checkedIds: const ['id950']),
        size: const Size(400, 600),
      );
      expect(controller.allChecked(), ['id950']);
      // Building does not change the group's checked set.
      expect(changes, isEmpty);
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(950 * 48);
      await tester.pump();
      expect(find.text('on 950'), findsOneWidget);
      expect(controller.allChecked(), ['id950']);
      await disposeApp(tester);
    });

    testWidgets('toggling one checkbox rebuilds only that checkbox', (
      tester,
    ) async {
      await pumpApp(tester, lazyGroup(ids: _ids), size: const Size(400, 600));
      final before = Map.of(builds);
      expect(before.length, greaterThan(5));

      await tester.tap(find.text('Item 3'));
      await tester.pump();
      final rebuilt = [
        for (final id in builds.keys)
          if (builds[id] != before[id]) id,
      ];
      expect(rebuilt, ['id3']);

      // A controller toggle also rebuilds only the affected checkbox.
      final before2 = Map.of(builds);
      controller.toggle('id5', true);
      await tester.pump();
      expect(
        [
          for (final id in builds.keys)
            if (builds[id] != before2[id]) id,
        ],
        ['id5'],
      );
      await disposeApp(tester);
    });
  });
}
