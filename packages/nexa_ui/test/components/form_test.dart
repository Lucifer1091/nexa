import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyForm collects, transforms, saves and resets', (tester) async {
    final formKey = GlobalKey<MyFormState>();
    final saved = <String?>[];
    var formChanges = 0;
    await pumpApp(
      tester,
      MyForm(
        key: formKey,
        initialValue: const {'age': '3'},
        onChanged: () => formChanges++,
        child: Column(
          children: [
            MyInputFormField(id: 'name', onSaved: saved.add),
            MyInputFormField(
              id: 'age',
              valueTransformer: (v) => int.tryParse(v ?? ''),
            ),
          ],
        ),
      ),
    );
    final form = formKey.currentState!;
    expect(form.fields.keys, containsAll(<Object>['name', 'age']));
    expect(form.initialValue, {'age': '3'});
    expect(form.enabled, isTrue);

    await tester.enterText(find.byType(EditableText).first, 'Ada');
    await tester.pump();
    expect(formChanges, greaterThan(0));
    expect(form.value, {'name': 'Ada', 'age': 3});

    expect(form.saveAndValidate(), isTrue);
    expect(saved, ['Ada']);

    form.reset();
    await tester.pump();
    expect(find.text('Ada'), findsNothing);
    expect(form.value['name'], isEmpty);
    expect(
      MyForm.maybeOf(tester.element(find.byType(EditableText).first)),
      same(form),
    );
    await disposeApp(tester);
  });

  testWidgets('a replaced field with the same id stays registered', (
    tester,
  ) async {
    final formKey = GlobalKey<MyFormState>();
    Widget build(String which) => MyForm(
      key: formKey,
      clearValueOnUnregister: true,
      child: MyInputFormField(
        key: ValueKey(which),
        id: 'name',
        initialValue: which,
      ),
    );
    await pumpApp(tester, build('A'));
    await tester.pumpWidget(buildTestApp(build('B')));
    await tester.pump();
    final form = formKey.currentState!;
    expect(form.fields.containsKey('name'), isTrue);
    expect(form.value['name'], 'B');
    await disposeApp(tester);
  });

  testWidgets('a field error can be set from outside', (tester) async {
    final formKey = GlobalKey<MyFormState>();
    await pumpApp(
      tester,
      MyForm(
        key: formKey,
        autovalidateMode: MyAutovalidateMode.onUserInteraction,
        child: MyInputFormField(id: 'email', error: (e) => Text('custom: $e')),
      ),
    );
    formKey.currentState!.setInternalFieldError('email', 'Taken');
    await tester.pump();
    expect(find.text('custom: Taken'), findsOneWidget);
    formKey.currentState!.setInternalFieldError('email', null);
    await tester.pump();
    expect(find.text('custom: Taken'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('a disabled form disables its fields', (tester) async {
    final formKey = GlobalKey<MyFormState>();
    await pumpApp(
      tester,
      MyForm(
        key: formKey,
        enabled: false,
        autovalidateMode: MyAutovalidateMode.always,
        child: MyInputFormField(id: 'x', validator: (v) => 'never shown'),
      ),
    );
    await tester.tap(find.byType(EditableText), warnIfMissed: false);
    await tester.pump();
    expect(tester.testTextInput.hasAnyClients, isFalse);
    await disposeApp(tester);
  });

  testWidgets('MyFormBuilderField forceErrorText and focus', (tester) async {
    final fieldKey = GlobalKey<FormFieldState<String>>();
    await pumpApp(
      tester,
      MyInputFormField(
        key: fieldKey,
        forceErrorText: 'Server says no',
        label: const Text('Name'),
      ),
    );
    expect(find.text('Server says no'), findsOneWidget);
    final state =
        fieldKey.currentState!
            as MyFormBuilderFieldState<MyFormBuilderField<String>, String>;
    state.focus();
    await tester.pump();
    expect(tester.testTextInput.hasAnyClients, isTrue);
    await disposeApp(tester);
  });

  testWidgets('MyFocusable reports focus changes', (tester) async {
    final focus = <bool>[];
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpApp(
      tester,
      MyFocusable(
        params: MyFocusableParams(focusNode: node, onFocusChange: focus.add),
        builder: (context, focused, child) =>
            Text(focused ? 'focused' : 'blurred'),
      ),
    );
    expect(find.text('blurred'), findsOneWidget);
    node.requestFocus();
    await tester.pump();
    expect(find.text('focused'), findsOneWidget);
    expect(focus, [true]);
    node.unfocus();
    await tester.pump();
    expect(focus, [true, false]);
    final params = const MyFocusableParams().copyWith(autofocus: true);
    expect(params.autofocus, isTrue);
    await disposeApp(tester);
  });

  testWidgets('MyInputDecorator lays out label, child and error', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const MyInputDecorator(
        label: Text('Label'),
        description: Text('Help'),
        error: Text('Wrong'),
        decoration: MyDecoration(hasError: true),
        child: Text('Child'),
      ),
    );
    for (final text in ['Label', 'Help', 'Wrong', 'Child']) {
      expect(find.text(text), findsOneWidget);
    }
    await disposeApp(tester);
  });

  testWidgets('keyboard toolbar shows above the keyboard on mobile', (
    tester,
  ) async {
    await pumpApp(tester, const MyInput(keyboardToolbarBuilder: _toolbar));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    await tester.pump();
    expect(find.text('Done'), findsOneWidget);
    tester.view.resetViewInsets();
    await tester.pump();
    await tester.pump();
    expect(find.text('Done'), findsNothing);
    await disposeApp(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('MyFocusable handles swapping the external focus node', (
    tester,
  ) async {
    final first = FocusNode(debugLabel: 'first');
    final second = FocusNode(debugLabel: 'second');
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final node = ValueNotifier<FocusNode?>(first);
    addTearDown(node.dispose);
    await pumpApp(
      tester,
      ValueListenableBuilder<FocusNode?>(
        valueListenable: node,
        builder: (context, value, _) => MyFocusable(
          params: MyFocusableParams(focusNode: value),
          builder: (context, focused, child) =>
              Text(focused ? 'focused' : 'blurred'),
        ),
      ),
    );
    first.requestFocus();
    await tester.pump();
    expect(find.text('focused'), findsOneWidget);

    // External -> internal.
    node.value = null;
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('blurred'), findsOneWidget);

    // Internal -> external.
    node.value = second;
    await tester.pump();
    expect(tester.takeException(), isNull);
    second.requestFocus();
    // Let the focus change settle.
    await tester.pump();
    await tester.pump();
    expect(find.text('focused'), findsOneWidget);

    // Focused external -> another, unfocused external: the state resyncs.
    node.value = first;
    await tester.pump();
    expect(find.text('blurred'), findsOneWidget);
    first.requestFocus();
    await tester.pump();
    expect(find.text('focused'), findsOneWidget);
    await disposeApp(tester);
  });
}

Widget _toolbar(BuildContext context) => const Text('Done');
