import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyTextarea takes multi-line input', (tester) async {
    final changes = <String>[];
    await pumpApp(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: MyTextarea(
          placeholder: 'Type your message here',
          onChanged: changes.add,
        ),
      ),
    );
    expect(find.text('Type your message here'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'line 1\nline 2');
    await tester.pump();
    expect(changes.last, 'line 1\nline 2');
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).keyboardType,
      TextInputType.multiline,
    );
    await disposeApp(tester);
  });

  testWidgets('dragging the grip resizes within min and max', (tester) async {
    final heights = <double>[];
    await pumpApp(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 300,
          child: MyTextarea(
            minHeight: 80,
            maxHeight: 200,
            onHeightChanged: heights.add,
          ),
        ),
      ),
    );
    final grip = find.byType(MyDefaultResizeGrip);
    expect(grip, findsOneWidget);
    await tester.drag(grip, const Offset(0, 50));
    await tester.pump();
    expect(heights.last, greaterThan(80));
    await tester.drag(grip, const Offset(0, 500));
    await tester.pump();
    expect(heights.last, 200);
    await tester.drag(grip, const Offset(0, -1000));
    await tester.pump();
    expect(heights.last, 80);
    await disposeApp(tester);
  });

  testWidgets('custom grip, non-resizable, read-only and disabled', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'fixed');
    addTearDown(controller.dispose);
    await pumpApp(
      tester,
      Column(
        children: [
          MyTextarea(
            initialValue: 'custom',
            resizeHandleBuilder: (context) => const Icon(Icons.drag_handle),
            leading: const Icon(Icons.edit),
            trailing: const Icon(Icons.clear),
          ),
          MyTextarea(controller: controller, resizable: false, readOnly: true),
          const MyTextarea(initialValue: 'off', enabled: false),
        ],
      ),
    );
    expect(find.byIcon(Icons.drag_handle), findsOneWidget);
    expect(find.byType(MyDefaultResizeGrip), findsOneWidget);
    expect(find.text('fixed'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyTextareaFormField validates length', (tester) async {
    final formKey = GlobalKey<MyFormState>();
    final changes = <String>[];
    await pumpApp(
      tester,
      MyForm(
        key: formKey,
        child: MyTextareaFormField(
          id: 'bio',
          label: const Text('Bio'),
          placeholder: 'Tell us about yourself',
          description: const Text('Shown on your profile.'),
          onChanged: changes.add,
          validator: (v) => v.length < 10 ? 'Bio is too short.' : null,
        ),
      ),
    );
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Bio is too short.'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'I write Flutter apps.');
    await tester.pump();
    expect(changes.last, 'I write Flutter apps.');
    expect(formKey.currentState!.validate(), isTrue);
    await tester.pump();
    expect(find.text('Bio is too short.'), findsNothing);
    expect(formKey.currentState!.value['bio'], 'I write Flutter apps.');
    await disposeApp(tester);
  });

  group('prop updates', () {
    testWidgets('MyTextarea survives losing its external focus node', (
      tester,
    ) async {
      final external = FocusNode();
      addTearDown(external.dispose);
      await pumpApp(tester, Center(child: MyTextarea(focusNode: external)));
      await tester.pumpWidget(buildTestApp(const Center(child: MyTextarea())));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final node = tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode;
      expect(node, isNot(same(external)));

      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(node.hasFocus, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyTextareaFormField follows a swapped controller', (
      tester,
    ) async {
      final formKey = GlobalKey<MyFormState>();
      final changes = <String>[];
      final external = TextEditingController(text: 'ext');
      addTearDown(external.dispose);
      Widget build(TextEditingController? controller) => MyForm(
        key: formKey,
        initialValue: const {'bio': 'hi'},
        child: MyTextareaFormField(
          id: 'bio',
          controller: controller,
          onChanged: changes.add,
        ),
      );
      await pumpApp(tester, build(null));
      // Internal -> external: the internal controller is disposed once.
      await tester.pumpWidget(buildTestApp(build(external)));
      await tester.pump();
      expect(formKey.currentState!.value['bio'], 'ext');

      await tester.enterText(find.byType(EditableText), 'typed');
      await tester.pump();
      expect(formKey.currentState!.value['bio'], 'typed');

      // reset() reports the initial value once.
      changes.clear();
      formKey.currentState!.reset();
      await tester.pump();
      expect(changes, hasLength(1));
      await disposeApp(tester);
      expect(tester.takeException(), isNull);
    });
  });
}
