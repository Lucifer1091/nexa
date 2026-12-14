import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MySwitch toggles itself when onChanged returns false', (
    tester,
  ) async {
    final changes = <bool>[];
    await pumpApp(
      tester,
      Center(
        child: MySwitch(
          onChanged: (value) {
            changes.add(value);
            return false;
          },
        ),
      ),
    );
    await tester.tap(find.byType(MySwitch));
    await tester.pumpAndSettle();
    expect(changes, [true]);
    expect(
      tester.widget<MyCupertinoSwitch>(find.byType(MyCupertinoSwitch)).value,
      isTrue,
    );

    await tester.tap(find.byType(MySwitch));
    await tester.pumpAndSettle();
    expect(changes, [true, false]);
    await disposeApp(tester);
  });

  testWidgets('MySwitch leaves state to the parent when handled', (
    tester,
  ) async {
    final changes = <bool>[];
    await pumpApp(
      tester,
      Center(
        child: MySwitch(
          onChanged: (value) {
            changes.add(value);
            return true;
          },
        ),
      ),
    );
    await tester.tap(find.byType(MySwitch));
    await tester.pumpAndSettle();
    expect(changes, [true]);
    expect(
      tester.widget<MyCupertinoSwitch>(find.byType(MyCupertinoSwitch)).value,
      isFalse,
    );
    await disposeApp(tester);
  });

  testWidgets('disabled and loading switches ignore taps', (tester) async {
    final changes = <bool>[];
    bool record(bool v) {
      changes.add(v);
      return false;
    }

    await pumpApp(
      tester,
      Column(
        children: [
          MySwitch(enable: false, onChanged: record),
          MySwitch(type: MySwitchType.loading, isOn: true, onChanged: record),
        ],
      ),
    );
    await tester.tap(find.byType(MySwitch).first, warnIfMissed: false);
    await tester.tap(find.byType(MySwitch).last, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(changes, isEmpty);
    await disposeApp(tester);
  });

  testWidgets('every type and size renders', (tester) async {
    await pumpApp(
      tester,
      Wrap(
        children: [
          for (final size in MySwitchSize.values)
            MySwitch(isOn: true, size: size),
          const MySwitch(isOn: true, type: MySwitchType.icon),
          const MySwitch(type: MySwitchType.icon),
          const MySwitch(
            type: MySwitchType.text,
            openText: 'On',
            closeText: 'Off',
            thumbContentOffColor: Colors.red,
            thumbContentOnColor: Colors.green,
          ),
          const MySwitch(isOn: true, type: MySwitchType.text),
          const MySwitch(trackOnColor: Colors.green, isOn: true),
        ],
      ),
    );
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyCupertinoSwitch can be dragged', (tester) async {
    var value = false;
    await pumpApp(
      tester,
      Center(
        child: StatefulBuilder(
          builder: (context, setState) => MyCupertinoSwitch(
            value: value,
            activeColor: Colors.blue,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );
    await tester.drag(find.byType(MyCupertinoSwitch), const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    await tester.drag(find.byType(MyCupertinoSwitch), const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(value, isFalse);
    await tester.tap(find.byType(MyCupertinoSwitch));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    await disposeApp(tester);
  });

  testWidgets('an uncontrolled switch survives a same-prop rebuild', (
    tester,
  ) async {
    Widget build(bool isOn) => Center(
      child: MySwitch(isOn: isOn, onChanged: (_) => false),
    );
    bool value() =>
        tester.widget<MyCupertinoSwitch>(find.byType(MyCupertinoSwitch)).value;
    await pumpApp(tester, build(false));
    await tester.tap(find.byType(MySwitch));
    await tester.pumpAndSettle();
    expect(value(), isTrue);

    await tester.pumpWidget(buildTestApp(build(false)));
    await tester.pumpAndSettle();
    expect(value(), isTrue);

    // A changed prop is still followed.
    await tester.pumpWidget(buildTestApp(build(true)));
    await tester.pumpAndSettle();
    await tester.pumpWidget(buildTestApp(build(false)));
    await tester.pumpAndSettle();
    expect(value(), isFalse);
    await disposeApp(tester);
  });
}
