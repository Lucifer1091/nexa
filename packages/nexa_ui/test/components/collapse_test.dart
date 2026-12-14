import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyCollapse reports taps and shows the expanded body', (
    tester,
  ) async {
    final expanded = <bool>[false, true];
    final calls = <(int, bool)>[];
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => MyCollapse(
          expansionCallback: (index, isExpanded) {
            calls.add((index, isExpanded));
            setState(() => expanded[index] = !isExpanded);
          },
          children: [
            for (var i = 0; i < 2; i++)
              MyCollapsePanel(
                isExpanded: expanded[i],
                headerBuilder: (context, isExpanded) => Text('Header $i'),
                expandIconTextBuilder: (context, isExpanded) =>
                    isExpanded ? 'Hide' : 'Show',
                body: Text('Body $i'),
              ),
          ],
        ),
      ),
      scrollable: true,
    );
    expect(find.text('Hide'), findsOneWidget);
    expect(find.text('Show'), findsOneWidget);

    await tester.tap(find.text('Header 0'));
    await tester.pumpAndSettle();
    expect(calls, [(0, false)]);
    expect(expanded, [true, true]);
    expect(find.text('Hide'), findsNWidgets(2));

    await tester.tap(find.text('Header 1'));
    await tester.pumpAndSettle();
    expect(expanded, [true, false]);
    await disposeApp(tester);
  });

  testWidgets('MyCollapse.accordion keeps only one panel open', (tester) async {
    final calls = <(int, bool)>[];
    await pumpApp(
      tester,
      MyCollapse.accordion(
        style: MyCollapseStyle.card,
        initialOpenPanelValue: 'a',
        expansionCallback: (index, isExpanded) =>
            calls.add((index, isExpanded)),
        children: [
          for (final v in ['a', 'b', 'c'])
            MyCollapsePanel(
              value: v,
              headerBuilder: (context, isExpanded) =>
                  Text('H $v ${isExpanded ? 'open' : 'closed'}'),
              body: Text('Body $v'),
            ),
        ],
      ),
      scrollable: true,
    );
    expect(find.text('H a open'), findsOneWidget);

    await tester.tap(find.text('H b closed'));
    await tester.pumpAndSettle();
    expect(find.text('H b open'), findsOneWidget);
    expect(find.text('H a closed'), findsOneWidget);
    // The tapped panel opens, the previously open one is told to close.
    expect(calls, [(1, false), (0, false)]);

    await tester.tap(find.text('H b open'));
    await tester.pumpAndSettle();
    expect(find.text('H b closed'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('switching MyCollapse to accordion mode opens initial value', (
    tester,
  ) async {
    List<MyCollapsePanel> panels() => [
      for (final v in [1, 2])
        MyCollapsePanel(
          value: v,
          headerBuilder: (context, isExpanded) =>
              Text('P$v ${isExpanded ? 'open' : 'closed'}'),
          body: Text('Body $v'),
        ),
    ];
    await pumpApp(tester, MyCollapse(children: panels()), scrollable: true);
    expect(find.text('P2 closed'), findsOneWidget);
    await tester.pumpWidget(
      buildTestApp(
        MyCollapse.accordion(initialOpenPanelValue: 2, children: panels()),
        scrollable: true,
      ),
    );
    await tester.pump();
    expect(find.text('P2 open'), findsOneWidget);
    await tester.pumpWidget(
      buildTestApp(MyCollapse(children: panels()), scrollable: true),
    );
    await tester.pump();
    expect(find.text('P2 closed'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('panel state follows the panel value when a panel is inserted', (
    tester,
  ) async {
    MyCollapsePanel panel(String id, {bool expanded = false}) =>
        MyCollapsePanel(
          value: id,
          isExpanded: expanded,
          headerBuilder: (context, isExpanded) => Text('Header $id'),
          body: Text('Body $id'),
        );
    await pumpApp(
      tester,
      MyCollapse(children: [panel('a', expanded: true), panel('b')]),
      scrollable: true,
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      buildTestApp(
        MyCollapse(
          children: [panel('new'), panel('a', expanded: true), panel('b')],
        ),
        scrollable: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 20));
    // Panel a stays fully open: its body is not animating in again.
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.text('Body a'),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(fade.opacity.value, 1);
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });
}
