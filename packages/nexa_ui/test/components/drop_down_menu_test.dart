import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('the trigger opens the menu and an item closes it', (
    tester,
  ) async {
    final opens = <bool>[];
    final pressed = <String>[];
    await pumpApp(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: MyDropDownMenu(
          onOpenChanged: opens.add,
          triggerBuilder: (context, controller, open) =>
              MyButton(text: open ? 'Close' : 'Open', onTap: controller.toggle),
          children: [
            const MyMenuLabel(text: 'My Account'),
            const MyMenuDivider(),
            MyMenuButton(
              text: 'Profile',
              trailing: const MyMenuShortcut(
                activator: SingleActivator(LogicalKeyboardKey.keyP),
              ),
              onPressed: () => pressed.add('Profile'),
            ),
            MyMenuButton(
              text: 'API',
              enabled: false,
              onPressed: () => pressed.add('API'),
            ),
          ],
        ),
      ),
    );
    expect(find.text('Profile'), findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(opens, [true]);
    expect(find.text('My Account'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);

    await tester.tap(find.text('API'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(pressed, isEmpty);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(pressed, ['Profile']);
    expect(opens.last, isFalse);
    expect(find.text('Profile'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('a supplied controller drives the menu', (tester) async {
    final controller = MyPopoverController();
    addTearDown(controller.dispose);
    var showStatusBar = true;
    var mode = 'System';
    await pumpApp(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: StatefulBuilder(
          builder: (context, setState) => MyDropDownMenu(
            controller: controller,
            closeOnSelect: false,
            triggerBuilder: (context, controller, open) =>
                Text(open ? 'menu open' : 'menu closed'),
            children: [
              MyMenuCheckbox(
                value: showStatusBar,
                text: 'Show status bar',
                onChanged: (v) => setState(() => showStatusBar = v),
              ),
              MyMenuRadioGroup<String>(
                value: mode,
                onChanged: (v) => setState(() => mode = v),
                children: const [
                  MyMenuRadio(value: 'Light', text: 'Light mode'),
                  MyMenuRadio(value: 'Dark', text: 'Dark mode'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    controller.show();
    await tester.pumpAndSettle();
    expect(find.text('menu open'), findsOneWidget);

    await tester.tap(find.text('Show status bar'));
    await tester.pumpAndSettle();
    expect(showStatusBar, isFalse);
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(mode, 'Dark');

    controller.hide();
    await tester.pumpAndSettle();
    expect(find.text('menu closed'), findsOneWidget);
    expect(find.text('Dark mode'), findsNothing);
    await disposeApp(tester);
  });
}
