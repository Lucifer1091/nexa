import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

const _fruits = ['Apple', 'Banana', 'Cherry', 'Grape', 'Pineapple'];

void main() {
  group('MyInput', () {
    testWidgets('typing updates the text and calls onChanged', (tester) async {
      final changes = <String>[];
      String? submitted;
      await pumpApp(
        tester,
        Padding(
          padding: const EdgeInsets.all(16),
          child: MyInput(
            placeholder: 'Email',
            leading: const Icon(Icons.mail),
            trailing: const Icon(Icons.close),
            onChanged: changes.add,
            onSubmitted: (value) => submitted = value,
          ),
        ),
      );
      expect(find.text('Email'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'nexa');
      await tester.pump();
      expect(changes.last, 'nexa');
      expect(find.text('nexa'), findsOneWidget);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, 'nexa');
      await disposeApp(tester);
    });

    testWidgets('initialValue, controller and tap callback', (tester) async {
      final controller = TextEditingController(text: 'abc');
      addTearDown(controller.dispose);
      var taps = 0;
      await pumpApp(
        tester,
        Column(
          children: [
            const MyInput(initialValue: 'start'),
            MyInput(controller: controller, onTap: () => taps++),
          ],
        ),
      );
      expect(find.text('start'), findsOneWidget);
      expect(find.text('abc'), findsOneWidget);

      await tester.tap(find.text('abc'));
      await tester.pump();
      expect(taps, 1);

      controller.text = 'changed';
      await tester.pump();
      expect(find.text('changed'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('a disabled input ignores typing', (tester) async {
      final changes = <String>[];
      await pumpApp(
        tester,
        MyInput(enabled: false, placeholder: 'off', onChanged: changes.add),
      );
      await tester.tap(find.byType(MyInput));
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, isFalse);
      expect(changes, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('inputFormatters and maxLength filter what is typed', (
      tester,
    ) async {
      final changes = <String>[];
      await pumpApp(
        tester,
        MyInput(
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: changes.add,
        ),
      );
      await tester.enterText(find.byType(EditableText), 'a1b2c3d4e5');
      await tester.pump();
      expect(changes.last, '1234');
      await disposeApp(tester);
    });

    testWidgets('obscured and multi-line variants render', (tester) async {
      await pumpApp(
        tester,
        const Column(
          children: [
            MyInput(obscureText: true, initialValue: 'secret'),
            MyInput(maxLines: 3, minLines: 2, initialValue: 'a\nb'),
            MyInput(readOnly: true, initialValue: 'read only'),
          ],
        ),
      );
      final editables = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .toList();
      expect(editables.first.obscureText, isTrue);
      expect(editables[1].maxLines, 3);
      expect(editables[2].readOnly, isTrue);
      await disposeApp(tester);
    });
  });

  group('MyInputFormField', () {
    testWidgets('validator shows its error on validate and clears it', (
      tester,
    ) async {
      final formKey = GlobalKey<MyFormState>();
      await pumpApp(
        tester,
        MyForm(
          key: formKey,
          child: Column(
            children: [
              MyInputFormField(
                id: 'username',
                label: const Text('Username'),
                placeholder: 'Enter your username',
                description: const Text('Public name'),
                validator: (v) => v.length < 2 ? 'Too short' : null,
              ),
            ],
          ),
        ),
      );
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Public name'), findsOneWidget);

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Too short'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'nexa');
      await tester.pump();
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Too short'), findsNothing);
      expect(formKey.currentState!.value['username'], 'nexa');
      await disposeApp(tester);
    });

    testWidgets('initialValue from MyForm and reset', (tester) async {
      final formKey = GlobalKey<MyFormState>();
      final changes = <String>[];
      await pumpApp(
        tester,
        MyForm(
          key: formKey,
          initialValue: const {'name': 'Ada'},
          child: MyInputFormField(id: 'name', onChanged: changes.add),
        ),
      );
      expect(find.text('Ada'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Grace');
      await tester.pump();
      expect(changes.last, 'Grace');
      expect(formKey.currentState!.value['name'], 'Grace');

      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('Ada'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyAutoComplete', () {
    testWidgets('filtered shows matching options and inserts a pick', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final selected = <String>[];
      await pumpApp(
        tester,
        Padding(
          padding: const EdgeInsets.all(16),
          child: MyAutoComplete.filtered(
            controller: controller,
            options: _fruits,
            onSelected: selected.add,
            child: MyInput(controller: controller, placeholder: 'Fruit'),
          ),
        ),
        size: const Size(800, 800),
      );

      await tester.tap(find.byType(MyInput));
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'ap');
      await tester.pumpAndSettle();
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Grape'), findsOneWidget);
      expect(find.text('Pineapple'), findsOneWidget);
      expect(find.text('Banana'), findsNothing);

      // Keyboard navigation highlights and Enter picks.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, hasLength(1));
      expect(controller.text, selected.single);

      // A tap on an option replaces the current word.
      controller.value = const TextEditingValue(
        text: 'ch',
        selection: TextSelection.collapsed(offset: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cherry'), findsOneWidget);
      await tester.tap(find.text('Cherry'));
      await tester.pumpAndSettle();
      expect(selected.last, 'Cherry');
      expect(controller.text, 'Cherry');

      // Escape closes the popover.
      controller.value = const TextEditingValue(
        text: 'Ba',
        selection: TextSelection.collapsed(offset: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('append mode and custom item builder', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        MyAutoComplete.filtered(
          controller: controller,
          options: _fruits,
          mode: MyAutoCompleteMode.append,
          completer: (s) => s.toUpperCase(),
          suggestionFilter: (option, query) =>
              option.toLowerCase().startsWith(query.toLowerCase()),
          itemBuilder: (context, suggestion, highlighted) =>
              Text('item $suggestion'),
          child: MyInput(controller: controller),
        ),
        size: const Size(800, 800),
      );
      await tester.tap(find.byType(MyInput));
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'gr');
      await tester.pumpAndSettle();
      expect(find.text('item Grape'), findsOneWidget);
      expect(find.text('item Pineapple'), findsNothing);
      await tester.tap(find.text('item Grape'));
      await tester.pumpAndSettle();
      expect(controller.text, contains('GRAPE'));
      await disposeApp(tester);
    });

    testWidgets('external suggestions with replaceAll', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            final word = controller.currentWord ?? '';
            return MyAutoComplete(
              controller: controller,
              mode: MyAutoCompleteMode.replaceAll,
              suggestions: word.isEmpty
                  ? const []
                  : _fruits
                        .where((f) => f.toLowerCase().contains(word))
                        .toList(),
              child: MyInput(
                controller: controller,
                onChanged: (_) => setState(() {}),
              ),
            );
          },
        ),
        size: const Size(800, 800),
      );
      await tester.tap(find.byType(MyInput));
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'x ban');
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsOneWidget);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(controller.text, 'Banana');
      await disposeApp(tester);
    });

    test('currentWordRange finds the word at the caret', () {
      const value = TextEditingValue(
        text: 'hello world',
        selection: TextSelection.collapsed(offset: 8),
      );
      final range = currentWordRange(value)!;
      expect(value.text.substring(range.start, range.end), 'world');
      final selected = currentWordRange(
        const TextEditingValue(
          text: 'hello world',
          selection: TextSelection(baseOffset: 0, extentOffset: 3),
        ),
      )!;
      expect(selected, const TextRange(start: 0, end: 3));
      expect(currentWordRange(const TextEditingValue(text: 'x')), isNull);
    });
  });

  group('MyChipInput', () {
    testWidgets('Enter turns the typed token into a chip', (tester) async {
      final chips = <List<String>>[];
      final controller = MyChipEditingController<String>();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        MyChipInput<String>(
          controller: controller,
          placeholder: 'Type and press Enter',
          onChipSubmitted: (value) => value.trim().isEmpty ? null : value,
          onChipsChanged: chips.add,
          chipBuilder: (context, chip) => Text('#$chip'),
        ),
        size: const Size(800, 600),
      );
      await tester.tap(find.byType(MyChipInput<String>));
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'kiwi');
      await tester.pump();
      expect(controller.textAtCursor, 'kiwi');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(controller.chips, ['kiwi']);
      expect(chips.last, ['kiwi']);
      expect(find.text('#kiwi'), findsOneWidget);

      controller.appendChip('lime');
      await tester.pump();
      expect(find.text('#lime'), findsOneWidget);

      // The default chip wrapper has a remove button.
      await tester.tap(find.byType(MyButton).first);
      await tester.pump();
      expect(controller.chips, ['lime']);
      await disposeApp(tester);
    });

    testWidgets('owns a controller seeded from initial chips', (tester) async {
      final plain = <String>[];
      await pumpApp(
        tester,
        MyChipInput<String>(
          initialChips: const ['a', 'b'],
          initialValue: 'x',
          useChips: false,
          onChanged: plain.add,
          onChipSubmitted: (v) => v,
          chipBuilder: (context, chip) => Text('chip-$chip'),
        ),
      );
      expect(find.text('chip-a'), findsOneWidget);
      expect(find.text('chip-b'), findsOneWidget);
      await disposeApp(tester);
    });

    test('controller chip editing API', () {
      final controller = MyChipEditingController<String>(
        text: 'tail',
        initialChips: const ['one'],
      );
      addTearDown(controller.dispose);
      expect(controller.chips, ['one']);
      expect(controller.plainText, 'tail');

      controller.insertChip('zero');
      controller.appendChip('two');
      expect(controller.chips, ['zero', 'one', 'two']);

      expect(controller.removeChip('one'), isTrue);
      expect(controller.removeChip('missing'), isFalse);
      expect(controller.removeChipAt(5), isFalse);
      expect(controller.removeChipAt(0), isTrue);
      expect(controller.chips, ['two']);

      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
      controller.appendChipAtCursor('three');
      expect(controller.chips, ['two', 'three']);

      controller.chips = const ['x', 'y'];
      expect(controller.chips, ['x', 'y']);
      expect(controller.plainText, 'tail');

      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
      expect(controller.insertChipAtCursor((t) => t.toUpperCase()), isTrue);
      expect(controller.chips.last, 'TAIL');

      controller.removeAllChips();
      expect(controller.chips, isEmpty);

      controller.text = 'abc';
      controller.selection = const TextSelection.collapsed(offset: 3);
      controller.clearTextAtCursor();
      expect(controller.plainText, isEmpty);

      expect(MyChipInput.isChipUnicode(0xE000), isTrue);
      expect(MyChipInput.isChipCharacter('a'), isFalse);
    });

    test('clipboard handlers serialize and parse chips', () {
      const plain = MyDefaultChipClipboardHandler<String>(chipSeparator: ',');
      final spans = <InlineSpan>[
        const TextSpan(text: 'hi '),
        const MyChipSpan<String>(value: 'a', child: SizedBox()),
        const MyChipSpan<String>(value: 'b', child: SizedBox()),
      ];
      expect(plain.serializeClipboard(spans), 'hi a,b');
      expect(plain.deserializeClipboard('x'), hasLength(1));

      final decorated = MyDecoratedChipClipboardHandler<String>(
        prefix: '@',
        suffix: '!',
        delimiter: ';',
        escapeNonChip: true,
        chipDeserializer: (s) => s,
      );
      final text = decorated.serializeClipboard(spans);
      expect(text, 'hi @a!;@b!');
      final parsed = decorated.deserializeClipboard(text);
      final chips = parsed
          .whereType<MyChipSpan<String>>()
          .map((s) => s.value)
          .toList();
      expect(chips, ['a', 'b']);

      final escaped = decorated.serializeClipboard(const [
        MyChipSpan<String>(value: 'a@b', child: SizedBox()),
      ]);
      expect(escaped, r'@a\@b!');
      expect(
        decorated
            .deserializeClipboard(escaped)
            .whereType<MyChipSpan<String>>()
            .single
            .value,
        'a@b',
      );

      const noSuffix = MyDecoratedChipClipboardHandler<String>(prefix: '#');
      expect(noSuffix.deserializeClipboard('#a'), hasLength(1));
    });
  });

  group('edit controllers', () {
    test('MyNumEditController parses and formats numbers', () {
      final decimal = MyNumEditController<double>(value: 1.5, dp: 2);
      addTearDown(decimal.dispose);
      expect(decimal.text, '1.50');
      expect(decimal.number, 1.5);
      decimal.text = '3';
      expect(decimal.number, 3.0);
      decimal.value = const TextEditingValue(text: 'abc');
      expect(decimal.number, isNull);
      decimal.setValue(2.25);
      expect(decimal.text, '2.25');
      expect(decimal.previous, isNull);
      decimal.setValue(2.25);
      decimal.setValue(null);
      expect(decimal.text, isEmpty);
      expect(decimal.previous, 2.25);
      decimal.number = 7.0;
      expect(decimal.text, '7.00');
      decimal.selectAll();
      expect(decimal.selection.extentOffset, 4);

      final integer = MyNumEditController<int>.int(value: 3);
      addTearDown(integer.dispose);
      expect(integer.text, '3');
      integer.text = '12';
      expect(integer.number, 12);
      final widened = MyNumEditController<int>(value: 4);
      addTearDown(widened.dispose);
      expect(widened.number, 4);
    });

    test('MyTextEditController remembers the previous value', () {
      final controller = MyTextEditController(text: 'a');
      addTearDown(controller.dispose);
      expect(controller.isNotEmpty, isTrue);
      controller.append('b');
      expect(controller.text, 'ab');
      expect(controller.previous!.text, 'a');
      controller.appendNewLine('c');
      expect(controller.text, 'ab\nc');
      expect(controller.length, 4);
      controller.selectAll();
      expect(controller.selection.extentOffset, 4);
      controller.clear();
      expect(controller.isEmpty, isTrue);
      final fromValue = MyTextEditController.fromValue(
        const TextEditingValue(text: 'x'),
      );
      addTearDown(fromValue.dispose);
      expect(fromValue.text, 'x');
    });
  });

  group('MyInputFormField prop updates', () {
    testWidgets('typing in a swapped controller reaches the form value', (
      tester,
    ) async {
      final formKey = GlobalKey<MyFormState>();
      final first = TextEditingController(text: 'one');
      final second = TextEditingController(text: 'two');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      Widget build(TextEditingController? controller) => MyForm(
        key: formKey,
        child: MyInputFormField(id: 'name', controller: controller),
      );
      await pumpApp(tester, build(first));
      await tester.pumpWidget(buildTestApp(build(second)));
      await tester.pump();
      expect(formKey.currentState!.value['name'], 'two');

      await tester.enterText(find.byType(EditableText), 'typed');
      await tester.pump();
      expect(second.text, 'typed');
      expect(formKey.currentState!.value['name'], 'typed');

      // The old controller no longer drives the field.
      first.text = 'stale';
      await tester.pump();
      expect(formKey.currentState!.value['name'], 'typed');

      // Back to an internal controller, which keeps the value.
      await tester.pumpWidget(buildTestApp(build(null)));
      await tester.pump();
      expect(find.text('typed'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'inner');
      await tester.pump();
      expect(formKey.currentState!.value['name'], 'inner');
      await disposeApp(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('internal to external controller does not double-dispose', (
      tester,
    ) async {
      final external = TextEditingController(text: 'ext');
      addTearDown(external.dispose);
      await pumpApp(tester, MyInputFormField());
      await tester.pumpWidget(
        buildTestApp(MyInputFormField(controller: external)),
      );
      await tester.pump();
      expect(find.text('ext'), findsOneWidget);
      await disposeApp(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reset calls onChanged once', (tester) async {
      final formKey = GlobalKey<MyFormState>();
      final changes = <String>[];
      await pumpApp(
        tester,
        MyForm(
          key: formKey,
          initialValue: const {'name': 'Ada'},
          child: MyInputFormField(id: 'name', onChanged: changes.add),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Grace');
      await tester.pump();
      changes.clear();
      formKey.currentState!.reset();
      await tester.pump();
      expect(changes, ['Ada']);
      await disposeApp(tester);
    });
  });

  testWidgets('MyInput listens to its internal node after losing an '
      'external focus node', (tester) async {
    final external = FocusNode();
    addTearDown(external.dispose);
    const focused = Color(0xFFFF0000);
    const idle = Color(0xFF0000FF);
    final style = WidgetStateTextStyle.resolveWith(
      (states) => TextStyle(
        color: states.contains(WidgetState.focused) ? focused : idle,
      ),
    );
    Widget build(FocusNode? node) => Center(
      child: MyInput(focusNode: node, style: style),
    );
    Color? color() =>
        tester.widget<EditableText>(find.byType(EditableText)).style.color;
    await pumpApp(tester, build(external));
    await tester.pumpWidget(buildTestApp(build(null)));
    await tester.pump();
    expect(color(), idle);

    await tester.tap(find.byType(EditableText));
    await tester.pump();
    expect(color(), focused);
    await disposeApp(tester);
  });
}
