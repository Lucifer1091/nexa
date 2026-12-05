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
          validator: (v) => v.contains(' ') ? 'Fill the whole OTP code' : null,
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
}
