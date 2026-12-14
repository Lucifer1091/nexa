import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _fruits = ['Apple', 'Banana', 'Cherry', 'Grape', 'Mango'];

List<Widget> _options() => [
  const Padding(padding: EdgeInsets.all(6), child: Text('Fruits')),
  for (final f in _fruits) MyOption(value: f, child: Text(f)),
];

Widget _top(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

void main() {
  group('MySelect', () {
    testWidgets('opens, picks an option and reports it', (tester) async {
      final changes = <String?>[];
      await pumpApp(
        tester,
        _top(
          MySelect<String>(
            minWidth: 200,
            placeholder: const Text('Select a fruit'),
            options: _options(),
            selectedOptionBuilder: (context, value) => Text('Picked $value'),
            onChanged: changes.add,
          ),
        ),
      );
      expect(find.text('Select a fruit'), findsOneWidget);
      expect(find.text('Banana'), findsNothing);

      await tester.tap(find.text('Select a fruit'));
      await tester.pumpAndSettle();
      expect(find.text('Fruits'), findsOneWidget);
      expect(find.text('Banana'), findsOneWidget);

      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(changes, ['Banana']);
      expect(find.text('Picked Banana'), findsOneWidget);
      // closeOnSelect defaults to true.
      expect(find.text('Cherry'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('a disabled select does not open', (tester) async {
      await pumpApp(
        tester,
        _top(
          MySelect<String>(
            enabled: false,
            minWidth: 200,
            placeholder: const Text('Disabled'),
            options: _options(),
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ),
      );
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('initialValue is shown and deselection works', (tester) async {
      final changes = <String?>[];
      await pumpApp(
        tester,
        _top(
          MySelect<String>(
            minWidth: 200,
            initialValue: 'Cherry',
            allowDeselection: true,
            placeholder: const Text('None'),
            options: _options(),
            selectedOptionBuilder: (context, value) => Text('Now $value'),
            onChanged: changes.add,
          ),
        ),
      );
      expect(find.text('Now Cherry'), findsOneWidget);
      await tester.tap(find.text('Now Cherry'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cherry').last);
      await tester.pumpAndSettle();
      expect(changes, [null]);
      expect(find.text('None'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('multiple keeps the popover open and collects values', (
      tester,
    ) async {
      final changes = <Set<String>>[];
      await pumpApp(
        tester,
        _top(
          MySelect<String>.multiple(
            minWidth: 300,
            allowDeselection: true,
            closeOnSelect: false,
            placeholder: const Text('Select multiple'),
            options: _options(),
            onChanged: changes.add,
          ),
        ),
      );
      await tester.tap(find.text('Select multiple'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mango').last);
      await tester.pumpAndSettle();
      expect(changes.last, unorderedEquals(['Apple', 'Mango']));

      // Tapping a selected value again deselects it.
      await tester.tap(find.text('Apple').last);
      await tester.pumpAndSettle();
      expect(changes.last, {'Mango'});
      await disposeApp(tester);
    });

    testWidgets('withSearch reports search text', (tester) async {
      final searches = <String>[];
      final changes = <String?>[];
      await pumpApp(
        tester,
        _top(
          StatefulBuilder(
            builder: (context, setState) {
              final query = searches.isEmpty ? '' : searches.last;
              return MySelect<String>.withSearch(
                minWidth: 200,
                maxWidth: 300,
                placeholder: const Text('Framework'),
                searchPlaceholder: 'Search framework',
                onSearchChanged: (v) => setState(() => searches.add(v)),
                options: [
                  for (final f in _fruits)
                    if (f.toLowerCase().contains(query.toLowerCase()))
                      MyOption(value: f, child: Text(f)),
                ],
                selectedOptionBuilder: (context, value) => Text('Got $value'),
                onChanged: changes.add,
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Framework'));
      await tester.pumpAndSettle();
      expect(find.text('Search framework'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'an');
      await tester.pumpAndSettle();
      expect(searches.last, 'an');
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text('Apple'), findsNothing);
      await tester.tap(find.text('Mango'));
      await tester.pumpAndSettle();
      expect(changes, ['Mango']);
      expect(find.text('Got Mango'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('async itemsBuilder shows loading, items and errors', (
      tester,
    ) async {
      final changes = <Set<String>>[];
      await pumpApp(
        tester,
        _top(
          Column(
            children: [
              MySelect<String>.multipleWithSearch(
                minWidth: 300,
                placeholder: const Text('Async'),
                searchPlaceholder: 'Search fruits',
                onChanged: changes.add,
                itemsBuilder: (context, query) async {
                  await Future<void>.delayed(const Duration(milliseconds: 50));
                  final q = query?.toLowerCase() ?? '';
                  final hits = _fruits
                      .where((f) => f.toLowerCase().contains(q))
                      .toList();
                  if (hits.isEmpty) return MySelectItemDelegate.empty;
                  return MySelectItemList([
                    for (final f in hits) MyOption(value: f, child: Text(f)),
                  ]);
                },
                emptyBuilder: (context) => const Text('No fruits found'),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Async'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Cherry'), findsOneWidget);
      await tester.tap(find.text('Cherry'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(changes.last, {'Cherry'});

      // closeOnSelect closed the popover; open it again to search.
      if (find.byType(EditableText).evaluate().isEmpty) {
        await tester.tap(find.text('Cherry'));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(EditableText), 'zzz');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('No fruits found'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('async error uses errorBuilder', (tester) async {
      await pumpApp(
        tester,
        _top(
          MySelect<String>.withSearch(
            minWidth: 300,
            placeholder: const Text('Broken'),
            itemsBuilder: (context, query) async {
              await Future<void>.delayed(const Duration(milliseconds: 50));
              throw StateError('boom');
            },
            errorBuilder: (context, error, stackTrace) =>
                Text('Could not load: $error'),
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        ),
      );
      await tester.tap(find.text('Broken'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not load'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('optionsBuilder, header, footer and a controller', (
      tester,
    ) async {
      final controller = MySelectController<String>(initialValue: {'Grape'});
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        _top(
          MySelect<String>(
            controller: controller,
            minWidth: 220,
            itemCount: _fruits.length,
            header: const Text('Header'),
            footer: const Text('Footer'),
            optionsBuilder: (context, index) =>
                MyOption(value: _fruits[index], child: Text(_fruits[index])),
            selectedOptionBuilder: (context, value) => Text('Sel $value'),
          ),
        ),
      );
      expect(find.text('Sel Grape'), findsOneWidget);
      await tester.tap(find.text('Sel Grape'));
      await tester.pumpAndSettle();
      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(controller.value, {'Apple'});

      controller.value = {'Mango'};
      await tester.pump();
      expect(find.text('Sel Mango'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MySelectFormField', () {
    testWidgets('validator reports a missing value', (tester) async {
      final formKey = GlobalKey<MyFormState>();
      await pumpApp(
        tester,
        _top(
          MyForm(
            key: formKey,
            child: MySelectFormField<String>(
              id: 'email',
              minWidth: 300,
              label: const Text('Email'),
              placeholder: const Text('Select an email'),
              options: [
                for (final e in ['a@x.com', 'b@x.com'])
                  MyOption(value: e, child: Text(e)),
              ],
              selectedOptionBuilder: (context, value) => Text(value),
              validator: (v) => v == null ? 'Please select an email' : null,
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Please select an email'), findsOneWidget);

      await tester.tap(find.text('Select an email'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('b@x.com'));
      await tester.pumpAndSettle();
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Please select an email'), findsNothing);
      expect(formKey.currentState!.value['email'], 'b@x.com');
      await disposeApp(tester);
    });

    testWidgets('multiple form field collects a set', (tester) async {
      final formKey = GlobalKey<MyFormState>();
      await pumpApp(
        tester,
        _top(
          MyForm(
            key: formKey,
            child: MySelectMultipleFormField<String>(
              id: 'fruits',
              minWidth: 300,
              closeOnSelect: false,
              placeholder: const Text('Pick fruits'),
              options: _options(),
              selectedOptionsBuilder: (context, values) =>
                  Text(values.join(', ')),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Pick at least one' : null,
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Pick at least one'), findsOneWidget);

      await tester.tap(find.text('Pick fruits'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Grape'));
      await tester.pumpAndSettle();
      expect(formKey.currentState!.validate(), isTrue);
      expect(
        formKey.currentState!.value['fruits'],
        unorderedEquals(<String>{'Apple', 'Grape'}),
      );
      await disposeApp(tester);
    });
  });

  group('MySelect search regressions', () {
    testWidgets('itemsBuilder only reruns when the search text changes', (
      tester,
    ) async {
      final searchController = TextEditingController();
      addTearDown(searchController.dispose);
      final queries = <String?>[];
      final searches = <String>[];
      await pumpApp(
        tester,
        _top(
          MySelect<String>.withSearch(
            minWidth: 300,
            placeholder: const Text('Async'),
            searchController: searchController,
            onSearchChanged: searches.add,
            itemsBuilder: (context, query) async {
              queries.add(query);
              await Future<void>.delayed(const Duration(milliseconds: 10));
              return MySelectItemList([
                for (final f in _fruits)
                  if (f.toLowerCase().contains(query?.toLowerCase() ?? ''))
                    MyOption(value: f, child: Text(f)),
              ]);
            },
          ),
        ),
      );
      await tester.tap(find.text('Async'));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Cherry'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'an');
      await tester.pumpAndSettle();
      final calls = queries.length;
      expect(queries.last, 'an');
      expect(searches, ['an']);

      // Moving the cursor or selecting text does not refetch the items.
      searchController.selection = const TextSelection.collapsed(offset: 1);
      await tester.pump();
      searchController.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 2,
      );
      await tester.pumpAndSettle();
      expect(queries, hasLength(calls));
      expect(searches, ['an']);
      expect(find.text('Banana'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'ang');
      await tester.pumpAndSettle();
      expect(queries, hasLength(calls + 1));
      expect(queries.last, 'ang');
      await disposeApp(tester);
    });

    testWidgets('the selected option does not steal focus from the search', (
      tester,
    ) async {
      final searchFocusNode = FocusNode();
      addTearDown(searchFocusNode.dispose);
      await pumpApp(
        tester,
        _top(
          MySelect<String>.withSearch(
            minWidth: 300,
            initialValue: 'Banana',
            placeholder: const Text('Fruit'),
            searchFocusNode: searchFocusNode,
            selectedOptionBuilder: (context, value) => Text('Got $value'),
            itemsBuilder: (context, query) => MySelectItemList([
              for (final f in _fruits)
                if (f.toLowerCase().contains(query?.toLowerCase() ?? ''))
                  MyOption(value: f, child: Text(f)),
            ]),
          ),
        ),
      );
      await tester.tap(find.text('Got Banana'));
      await tester.pumpAndSettle();
      expect(searchFocusNode.hasFocus, isTrue);

      // Each keystroke rebuilds the options, including the selected one.
      for (final query in ['a', 'an', 'ana']) {
        await tester.enterText(find.byType(EditableText), query);
        await tester.pumpAndSettle();
        expect(find.text('Banana'), findsOneWidget);
        expect(searchFocusNode.hasFocus, isTrue, reason: query);
      }
      await disposeApp(tester);
    });
  });
}
