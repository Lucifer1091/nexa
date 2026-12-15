import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _fruits = ['Apple', 'Apricot', 'Banana', 'Grape'];

void main() {
  testWidgets('MyAutoComplete registers a key handler only while open', (
    tester,
  ) async {
    const count = 50;
    final controllers = [
      for (var i = 0; i < count; i++) TextEditingController(),
    ];
    for (final c in controllers) {
      addTearDown(c.dispose);
    }
    final selected = <String>[];
    await pumpApp(
      tester,
      SingleChildScrollView(
        child: Column(
          children: [
            for (var i = 0; i < count; i++)
              MyAutoComplete.filtered(
                controller: controllers[i],
                options: _fruits,
                onSelected: selected.add,
                child: MyInput(
                  controller: controllers[i],
                  placeholder: 'Field $i',
                ),
              ),
          ],
        ),
      ),
      size: const Size(800, 3000),
    );
    // No instance listens globally while nothing is focused.
    expect(MyAutoComplete.debugKeyHandlerCount, 0);

    await tester.tap(find.byType(EditableText).at(3));
    await tester.pump();
    // Focused but no suggestions open yet.
    expect(MyAutoComplete.debugKeyHandlerCount, 0);

    await tester.enterText(find.byType(EditableText).at(3), 'ap');
    await tester.pumpAndSettle();
    expect(find.text('Apricot'), findsOneWidget);
    // Only the focused, open instance listens.
    expect(MyAutoComplete.debugKeyHandlerCount, 1);

    // Keyboard navigation still works through the scoped handler.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, ['Apple']);
    expect(MyAutoComplete.debugKeyHandlerCount, 0);

    // Moving focus to another field keeps it at most one.
    await tester.enterText(find.byType(EditableText).at(3), 'ap');
    await tester.pumpAndSettle();
    expect(MyAutoComplete.debugKeyHandlerCount, 1);
    await tester.tap(find.byType(EditableText).at(7));
    await tester.pumpAndSettle();
    expect(MyAutoComplete.debugKeyHandlerCount, 0);

    await disposeApp(tester);
    expect(MyAutoComplete.debugKeyHandlerCount, 0);
  });
}
