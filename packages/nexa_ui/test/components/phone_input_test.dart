import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  test('MyPhoneNumber value and equality', () {
    final us = MyCountry.fromCountryCode('US')!;
    final number = MyPhoneNumber(country: us, nationalNumber: '5551234');
    expect(number.value, '${us.dialCode}5551234');
    expect(number.toString(), number.value);
    expect(number, MyPhoneNumber(country: us, nationalNumber: '5551234'));
    expect(number.hashCode, isNot(0));
    expect(number.copyWith(nationalNumber: '').value, isNull);
    expect(
      const MyPhoneNumber(
        country: null,
        nationalNumber: '1',
      ).internationalNumber,
      '1',
    );
    expect(MyCountry.fromCountryCode('usa'), us);
    expect(MyCountry.fromCountryCode(''), isNull);
    expect(MyCountry.fromCountryCode(null), isNull);
    expect(MyCountryData.all, isNotEmpty);
  });

  testWidgets('typing keeps digits and reports the number', (tester) async {
    final changes = <MyPhoneNumber?>[];
    await pumpApp(
      tester,
      Center(
        child: SizedBox(
          width: 320,
          child: MyPhoneInput(
            initialCountry: MyCountry.fromCountryCode('ID'),
            placeholder: 'Phone',
            onChanged: changes.add,
          ),
        ),
      ),
    );
    final id = MyCountry.fromCountryCode('ID')!;
    expect(find.text(id.dialCode), findsOneWidget);

    await tester.enterText(find.byType(EditableText), '81a2-3');
    await tester.pump();
    expect(changes.last!.nationalNumber, '8123');
    expect(changes.last!.value, '${id.dialCode}8123');
    await disposeApp(tester);
  });

  testWidgets('pasting an international number switches country', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <MyPhoneNumber?>[];
    await pumpApp(
      tester,
      Center(
        child: SizedBox(
          width: 320,
          child: MyPhoneInput(controller: controller, onChanged: changes.add),
        ),
      ),
    );
    controller.text = '+447700900123';
    await tester.pump();
    expect(changes.last!.country!.iso2, 'GB');
    expect(controller.text, '7700900123');
    await disposeApp(tester);
  });

  testWidgets('picking a country from the selector', (tester) async {
    final changes = <MyPhoneNumber?>[];
    await pumpApp(
      tester,
      Center(
        child: SizedBox(
          width: 320,
          child: MyPhoneInput(
            initialValue: MyPhoneNumber(
              country: MyCountry.fromCountryCode('US'),
              nationalNumber: '555',
            ),
            countries: [
              MyCountry.fromCountryCode('US')!,
              MyCountry.fromCountryCode('FR')!,
              MyCountry.fromCountryCode('DE')!,
            ],
            searchPlaceholder: 'Search country',
            onChanged: changes.add,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('my-phone-input-country-selector')));
    await tester.pumpAndSettle();
    expect(find.text('Search country'), findsOneWidget);
    final fr = MyCountry.fromCountryCode('FR')!;
    await tester.enterText(find.byType(EditableText).last, 'fra');
    await tester.pumpAndSettle();
    expect(find.text('Germany'), findsNothing);
    await tester.tap(find.text(fr.name));
    await tester.pumpAndSettle();
    expect(changes.last!.country, fr);
    expect(changes.last!.nationalNumber, '555');
    await disposeApp(tester);
  });

  testWidgets('disabled phone input does not open the selector', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: SizedBox(width: 320, child: MyPhoneInput(enabled: false)),
      ),
    );
    await tester.tap(
      find.byKey(const Key('my-phone-input-country-selector')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.byType(MyOption<MyCountry>), findsNothing);
    await disposeApp(tester);
  });

  group('shared dial codes', () {
    test('Dominican Republic and Puerto Rico use +1 with area codes', () {
      final dominican = MyCountry.fromCountryCode('DO')!;
      final puertoRico = MyCountry.fromCountryCode('PR')!;
      expect(dominican.dialCode, '+1');
      expect(dominican.areaCodes, ['809', '829', '849']);
      expect(puertoRico.dialCode, '+1');
      expect(puertoRico.areaCodes, ['787', '939']);
      expect(
        MyPhoneNumber(country: dominican, nationalNumber: '8295551234').value,
        '+18295551234',
      );
    });

    Future<String?> detect(WidgetTester tester, String pasted) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final changes = <MyPhoneNumber?>[];
      await pumpApp(
        tester,
        Center(
          child: SizedBox(
            width: 320,
            child: MyPhoneInput(
              // Start on a country that is not a candidate for the pasted
              // number, so detection must switch to the right one.
              initialCountry: MyCountry.fromCountryCode('FR'),
              controller: controller,
              onChanged: changes.add,
            ),
          ),
        ),
      );
      controller.text = pasted;
      await tester.pump();
      final iso2 = changes.last?.country?.iso2;
      await disposeApp(tester);
      return iso2;
    }

    testWidgets('pasting detects the country by area code', (tester) async {
      expect(await detect(tester, '+18295551234'), 'DO');
      expect(await detect(tester, '+18495551234'), 'DO');
      expect(await detect(tester, '+19395551234'), 'PR');
      expect(await detect(tester, '+18765551234'), 'JM');
      expect(await detect(tester, '+77011234567'), 'KZ');
    });

    testWidgets('pasting a shared code picks the main country', (tester) async {
      expect(await detect(tester, '+14155550123'), 'US');
      expect(await detect(tester, '+74951234567'), 'RU');
    });

    testWidgets('pasting keeps the area code in the national number', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        Center(
          child: SizedBox(
            width: 320,
            child: MyPhoneInput(controller: controller),
          ),
        ),
      );
      controller.text = '+17875551234';
      await tester.pump();
      expect(controller.text, '7875551234');
      await disposeApp(tester);
    });
  });

  testWidgets('onChanged ignores selection-only changes', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <MyPhoneNumber?>[];
    await pumpApp(
      tester,
      Center(
        child: SizedBox(
          width: 320,
          child: MyPhoneInput(controller: controller, onChanged: changes.add),
        ),
      ),
    );
    controller.text = '5551234';
    await tester.pump();
    expect(changes, hasLength(1));

    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    controller.selection = const TextSelection(baseOffset: 0, extentOffset: 4);
    await tester.pump();
    expect(changes, hasLength(1));

    controller.text = '55512345';
    await tester.pump();
    expect(changes, hasLength(2));
    await disposeApp(tester);
  });

  testWidgets('stripping characters keeps the cursor in place', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      Center(
        child: SizedBox(
          width: 320,
          child: MyPhoneInput(controller: controller),
        ),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    // Typing "-" in the middle of "5551234" after "555".
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '555-1234',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    await tester.pump();
    expect(controller.text, '5551234');
    expect(controller.selection, const TextSelection.collapsed(offset: 3));

    // Text set from code with a non-digit keeps the cursor too.
    controller.value = const TextEditingValue(
      text: '55a51234',
      selection: TextSelection.collapsed(offset: 4),
    );
    await tester.pump();
    expect(controller.text, '5551234');
    expect(controller.selection, const TextSelection.collapsed(offset: 3));
    await disposeApp(tester);
  });
}
