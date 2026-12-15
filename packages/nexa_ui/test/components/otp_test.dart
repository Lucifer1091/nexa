import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Finder _slot(int index) => find.byType(EditableText).at(index);

void main() {
  testWidgets('MyOtp fills slots one by one and reports the code', (
    tester,
  ) async {
    final changes = <String>[];
    await pumpApp(
      tester,
      Center(
        child: MyOtp(
          maxLength: 4,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: changes.add,
          children: const [
            MyOtpGroup(
              children: [MyOtpSlot(), MyOtpSlot(), MyOtpSlot(), MyOtpSlot()],
            ),
          ],
        ),
      ),
    );
    expect(find.byType(MyOtpSlot), findsNWidgets(4));

    await tester.enterText(_slot(0), '1');
    await tester.pump();
    await tester.enterText(_slot(1), '2');
    await tester.pump();
    expect(changes.last, '12  ');

    // Letters are filtered out by the digits-only formatter.
    await tester.enterText(_slot(2), 'x');
    await tester.pump();
    expect(changes.last, '12  ');
    await disposeApp(tester);
  });

  testWidgets('pasting the whole code into the first slot spreads it', (
    tester,
  ) async {
    final changes = <String>[];
    await pumpApp(
      tester,
      Center(
        child: MyOtp(
          maxLength: 6,
          onChanged: changes.add,
          children: const [
            MyOtpGroup(children: [MyOtpSlot(), MyOtpSlot(), MyOtpSlot()]),
            Icon(Icons.remove),
            MyOtpGroup(children: [MyOtpSlot(), MyOtpSlot(), MyOtpSlot()]),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.enterText(_slot(0), 'abcdef');
    await tester.pump();
    expect(changes.last, 'abcdef');

    // Arrow keys move focus between slots.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();

    // Clearing a slot blanks its character.
    await tester.enterText(_slot(5), '');
    await tester.pump();
    expect(changes.last, 'abcde ');
    await disposeApp(tester);
  });

  testWidgets('initialValue prefills and disabled blocks input', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: MyOtp(
          maxLength: 3,
          initialValue: '42',
          enabled: false,
          children: [
            MyOtpGroup(children: [MyOtpSlot(), MyOtpSlot(), MyOtpSlot()]),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byType(MyOtpSlot).last, warnIfMissed: false);
    await tester.pump();
    expect(tester.testTextInput.hasAnyClients, isFalse);
    await disposeApp(tester);
  });

  testWidgets('MyOtpFormField validates an incomplete code', (tester) async {
    final formKey = GlobalKey<MyFormState>();
    await pumpApp(
      tester,
      MyForm(
        key: formKey,
        child: MyOtpFormField(
          id: 'otp',
          maxLength: 4,
          label: const Text('OTP'),
          description: const Text('Enter your OTP.'),
          validator: (v) => v.length < 4 ? 'Fill the whole OTP code' : null,
          children: const [
            MyOtpGroup(
              children: [MyOtpSlot(), MyOtpSlot(), MyOtpSlot(), MyOtpSlot()],
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Fill the whole OTP code'), findsOneWidget);

    await tester.enterText(_slot(0), '1234');
    await tester.pump();
    expect(formKey.currentState!.validate(), isTrue);
    await tester.pump();
    expect(formKey.currentState!.value['otp'], '1234');
    await disposeApp(tester);
  });

  testWidgets('pasting more characters than maxLength does not throw', (
    tester,
  ) async {
    final changes = <String>[];
    await pumpApp(
      tester,
      Center(
        child: MyOtp(
          maxLength: 4,
          onChanged: changes.add,
          children: const [
            MyOtpGroup(
              children: [MyOtpSlot(), MyOtpSlot(), MyOtpSlot(), MyOtpSlot()],
            ),
          ],
        ),
      ),
    );
    await tester.showKeyboard(_slot(0));
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: '​1234567890'),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(changes.last, '1234');

    // Writing a longer string directly is bounded by the slots as well.
    tester.state<MyOtpState>(find.byType(MyOtp)).setValues('abcdefgh');
    await tester.pump();
    expect(changes.last, 'abcd');
    await disposeApp(tester);
  });

  testWidgets('remounted slots take their position and unregister', (
    tester,
  ) async {
    final changes = <String>[];
    final external = MyTextEditController();
    addTearDown(external.dispose);

    Widget build({required Key lastKey, bool withExternal = true}) {
      return Center(
        child: MyOtp(
          maxLength: 3,
          onChanged: changes.add,
          children: [
            MyOtpGroup(
              children: [
                const MyOtpSlot(),
                if (withExternal) MyOtpSlot(controller: external),
                MyOtpSlot(key: lastKey),
              ],
            ),
          ],
        ),
      );
    }

    await pumpApp(tester, build(lastKey: const ValueKey(1)));
    await tester.pump();
    final state = tester.state<MyOtpState>(find.byType(MyOtp));
    expect(state.registeredOTPs, hasLength(3));

    // A new key remounts the last slot: it must replace the old one, not be
    // appended as a fourth slot.
    await tester.pumpWidget(buildTestApp(build(lastKey: const ValueKey(2))));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(state.registeredOTPs, hasLength(3));

    await tester.enterText(_slot(2), 'c');
    await tester.pump();
    expect(changes.last, '  c');

    // Removing the slot with the external controller stops listening to it.
    await tester.pumpWidget(
      buildTestApp(build(lastKey: const ValueKey(2), withExternal: false)),
    );
    await tester.pump();
    expect(state.registeredOTPs, hasLength(2));
    final count = changes.length;
    external.text = 'z';
    await tester.pump();
    expect(changes, hasLength(count));
    await disposeApp(tester);
  });

  testWidgets('changing maxLength resizes the value', (tester) async {
    final changes = <String>[];
    Widget build(int maxLength) {
      return Center(
        child: MyOtp(
          maxLength: maxLength,
          onChanged: changes.add,
          children: [
            MyOtpGroup(
              children: [for (var i = 0; i < maxLength; i++) const MyOtpSlot()],
            ),
          ],
        ),
      );
    }

    await pumpApp(tester, build(3));
    await tester.enterText(_slot(0), 'a');
    await tester.pump();
    expect(changes.last, 'a  ');

    await tester.pumpWidget(buildTestApp(build(5)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    final state = tester.state<MyOtpState>(find.byType(MyOtp));
    expect(state.values, hasLength(5));
    await tester.enterText(_slot(4), 'e');
    await tester.pump();
    expect(changes.last, 'a   e');
    await disposeApp(tester);
  });

  testWidgets('MyOtpFormField reset clears the slots', (tester) async {
    final formKey = GlobalKey<MyFormState>();
    String? validated;
    await pumpApp(
      tester,
      MyForm(
        key: formKey,
        child: MyOtpFormField(
          id: 'otp',
          maxLength: 4,
          validator: (v) {
            validated = v;
            return v.isEmpty ? 'Required' : null;
          },
          children: const [
            MyOtpGroup(
              children: [MyOtpSlot(), MyOtpSlot(), MyOtpSlot(), MyOtpSlot()],
            ),
          ],
        ),
      ),
    );
    // An empty code reaches the validator as an empty string.
    expect(formKey.currentState!.validate(), isFalse);
    expect(validated, '');
    await tester.pump();

    await tester.enterText(_slot(0), '12');
    await tester.pump();
    expect(formKey.currentState!.validate(), isTrue);
    expect(validated, '12');
    expect(find.text('1'), findsOneWidget);

    formKey.currentState!.reset();
    await tester.pump();
    await tester.pump();
    expect(find.text('1'), findsNothing);
    expect(find.text('2'), findsNothing);
    expect(formKey.currentState!.validate(), isFalse);
    await disposeApp(tester);
  });

  testWidgets('MyOtpFormField readOnly and autofill hints reach the slots', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MyForm(
        child: MyOtpFormField(
          maxLength: 2,
          readOnly: true,
          children: const [
            MyOtpGroup(children: [MyOtpSlot(), MyOtpSlot()]),
          ],
        ),
      ),
    );
    final fields = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .toList();
    expect(fields.every((field) => field.readOnly), isTrue);
    expect(fields.first.autofillHints, [AutofillHints.oneTimeCode]);
    await disposeApp(tester);
  });
}
