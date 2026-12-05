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
            directionalTdRadios: const [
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
            directionalTdRadios: const [
              MyRadio(id: 'v0', title: 'V0'),
              MyRadio(id: 'v1', title: 'V1'),
            ],
          ),
          MyRadioGroup(
            selectId: 'c1',
            cardMode: true,
            direction: Axis.horizontal,
            rowCount: 2,
            directionalTdRadios: const [
              MyRadio(id: 'c0', title: 'C0', cardMode: true),
              MyRadio(id: 'c1', title: 'C1', cardMode: true),
            ],
          ),
          MyRadioGroup(
            selectId: 'p0',
            passThrough: true,
            contentDirection: MyContentDirection.left,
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
}
