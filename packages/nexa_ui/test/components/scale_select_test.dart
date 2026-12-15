import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Widget _top(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

final _values = [for (var i = 0; i < 5000; i++) 'Item $i'];

void main() {
  group('MySelect lazy items', () {
    testWidgets('a search keystroke builds only the visible options', (
      tester,
    ) async {
      var built = 0;
      await pumpApp(
        tester,
        _top(
          MySelect<String>.withSearch(
            minWidth: 300,
            placeholder: const Text('Pick'),
            itemsBuilder: (context, query) {
              final matches = _values
                  .where((v) => v.contains(query ?? ''))
                  .toList(growable: false);
              return MySelectItemBuilder(
                itemCount: matches.length,
                shrinkWrap: true,
                builder: (context, i) {
                  built++;
                  return MyOption(value: matches[i], child: Text(matches[i]));
                },
              );
            },
          ),
        ),
        size: const Size(400, 800),
      );
      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();
      expect(built, lessThan(60));

      built = 0;
      await tester.enterText(find.byType(EditableText), '1');
      await tester.pumpAndSettle();
      // Thousands of items match '1', yet only a screenful is built.
      expect(built, greaterThan(0));
      expect(built, lessThan(60));
      await disposeApp(tester);
    });

    testWidgets('an unbuilt selected option is scrolled into view on open', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _top(
          MySelect<String>(
            minWidth: 300,
            initialValue: 'Item 4321',
            placeholder: const Text('Pick'),
            selectedOptionBuilder: (context, value) => Text('Got $value'),
            items: MySelectItemBuilder(
              itemCount: _values.length,
              itemExtent: 32,
              indexOfValue: (value) => _values.indexOf(value! as String),
              builder: (context, i) =>
                  MyOption(value: _values[i], child: Text(_values[i])),
            ),
          ),
        ),
        size: const Size(400, 800),
      );
      await tester.tap(find.text('Got Item 4321'));
      await tester.pumpAndSettle();
      expect(find.text('Item 4321'), findsOneWidget);
      expect(find.text('Item 0'), findsNothing);
      await disposeApp(tester);
    });
  });

  group('MyPhoneInput country list', () {
    testWidgets('opens scrolled to a selected country deep in the list', (
      tester,
    ) async {
      final countries = MyCountryData.all;
      final last = MyCountry.fromCountryCode('ZW')!;
      expect(countries.indexOf(last), greaterThan(200));
      await pumpApp(
        tester,
        Center(
          child: SizedBox(
            width: 320,
            child: MyPhoneInput(
              initialValue: MyPhoneNumber(country: last, nationalNumber: '1'),
            ),
          ),
        ),
        size: const Size(600, 800),
      );
      await tester.tap(
        find.byKey(const Key('my-phone-input-country-selector')),
      );
      await tester.pumpAndSettle();
      expect(find.text(last.name), findsOneWidget);
      expect(find.text(countries.first.name), findsNothing);
      // Only the visible options are built, not one per country.
      expect(
        find.byType(MyOption<MyCountry>, skipOffstage: false).evaluate().length,
        lessThan(40),
      );
      await disposeApp(tester);
    });
  });
}
