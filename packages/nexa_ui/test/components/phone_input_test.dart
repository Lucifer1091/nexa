import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  test('MyPhoneNumber value and equality', () {
    final us = Country.fromCountryCode('US')!;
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
    expect(Country.fromCountryCode('usa'), us);
    expect(Country.fromCountryCode(''), isNull);
    expect(Country.fromCountryCode(null), isNull);
    expect(CountryData.all, isNotEmpty);
  });

  testWidgets('typing keeps digits and reports the number', (tester) async {
    final changes = <MyPhoneNumber?>[];
    await pumpApp(
      tester,
      Center(
        child: SizedBox(
          width: 320,
          child: MyPhoneInput(
            initialCountry: Country.fromCountryCode('ID'),
            placeholder: 'Phone',
            onChanged: changes.add,
          ),
        ),
      ),
    );
    final id = Country.fromCountryCode('ID')!;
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
              country: Country.fromCountryCode('US'),
              nationalNumber: '555',
            ),
            countries: [
              Country.fromCountryCode('US')!,
              Country.fromCountryCode('FR')!,
              Country.fromCountryCode('DE')!,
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
    final fr = Country.fromCountryCode('FR')!;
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
    expect(find.byType(MyOption<Country>), findsNothing);
    await disposeApp(tester);
  });
}
