import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyRadioGroup selects a single radio', (tester) async {
    final changes = <String?>[];
    await pumpApp(
      tester,
      MyRadioGroup(
        selectId: 'a',
        onRadioGroupChange: changes.add,
        child: const Column(
          children: [
            MyRadio(id: 'a', title: 'Alpha'),
            MyRadio(id: 'b', title: 'Beta', subtitle: 'Second'),
            MyRadio(id: 'c', title: 'Gamma', enabled: false),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(changes, ['b']);

    // A disabled radio cannot be picked.
    await tester.tap(find.text('Gamma'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(changes, ['b']);

    // Without strictMode, tapping the selected radio again deselects it.
    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(changes.last, isNull);
    await disposeApp(tester);
  });

  testWidgets('strict mode keeps a selection', (tester) async {
    final changes = <String?>[];
    await pumpApp(
      tester,
      MyRadioGroup(
        selectId: 'a',
        strictMode: true,
        radioCheckStyle: MyRadioStyle.square,
        onRadioGroupChange: changes.add,
        child: const Column(
          children: [
            MyRadio(id: 'a', title: 'Alpha'),
            MyRadio(id: 'b', title: 'Beta'),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();
    expect(changes.where((c) => c == null), isEmpty);
    await disposeApp(tester);
  });

  testWidgets('directional, card and divider layouts render', (tester) async {
    final changes = <String?>[];
    await pumpApp(
      tester,
      Column(
        children: [
          MyRadioGroup(
            selectId: '0',
            direction: Axis.horizontal,
            radios: const [
              MyRadio(id: '0', title: 'H0', showDivider: false),
              MyRadio(
                id: '1',
                title: 'H1',
                showDivider: false,
                radioStyle: MyRadioStyle.square,
              ),
            ],
          ),
          MyRadioGroup(
            selectId: 'v1',
            direction: Axis.vertical,
            showDivider: true,
            onRadioGroupChange: changes.add,
            radios: const [
              MyRadio(id: 'v0', title: 'V0'),
              MyRadio(id: 'v1', title: 'V1'),
            ],
          ),
          MyRadioGroup(
            selectId: 'c1',
            cardMode: true,
            direction: Axis.horizontal,
            rowCount: 2,
            radios: const [
              MyRadio(id: 'c0', title: 'C0', cardMode: true),
              MyRadio(id: 'c1', title: 'C1', cardMode: true),
            ],
          ),
          MyRadioGroup(
            selectId: 'p0',
            passThrough: true,
            contentDirection: MyContentDirection.start,
            child: const MyRadio(id: 'p0', title: 'P0'),
          ),
        ],
      ),
      scrollable: true,
    );
    expect(find.byType(MyRadio), findsNWidgets(7));
    await tester.tap(find.text('V0'));
    await tester.pumpAndSettle();
    expect(changes, ['v0']);
    await tester.tap(find.text('C0'));
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  testWidgets('a parent rebuild keeps the user selection', (tester) async {
    Widget build(String selectId) => MyRadioGroup(
      selectId: selectId,
      child: const Column(
        children: [
          MyRadio(id: 'a', title: 'Alpha'),
          MyRadio(id: 'b', title: 'Beta'),
          MyRadio(id: 'c', title: 'Gamma'),
        ],
      ),
    );
    Map<String, bool?> states() => tester
        .state<MyRadioGroupState>(find.byType(MyRadioGroup))
        .checkBoxStates;
    await pumpApp(tester, build('a'));
    await tester.tap(find.text('Beta'));
    await tester.pump();
    expect(states()['b'], isTrue);

    // MyRadioGroup builds a fresh [selectId] list each time.
    await tester.pumpWidget(buildTestApp(build('a')));
    await tester.pump();
    expect(states()['b'], isTrue);
    expect(states()['a'], isNot(isTrue));

    // A different selectId is still applied.
    await tester.pumpWidget(buildTestApp(build('c')));
    await tester.pump();
    expect(states()['c'], isTrue);
    expect(states()['b'], isNot(isTrue));
    await disposeApp(tester);
  });
}
