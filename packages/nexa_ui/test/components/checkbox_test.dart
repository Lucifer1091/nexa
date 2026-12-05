import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  group('MyCheckbox', () {
    testWidgets('tapping toggles and reports the new value', (tester) async {
      final changes = <bool?>[];
      await pumpApp(
        tester,
        MyCheckbox(
          title: 'Accept',
          subtitle: 'Terms and conditions',
          onChanged: changes.add,
        ),
      );
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Terms and conditions'), findsOneWidget);
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      expect(changes, [true]);
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
      await disposeApp(tester);
    });

    testWidgets('a disabled checkbox ignores taps', (tester) async {
      final changes = <bool?>[];
      await pumpApp(
        tester,
        MyCheckbox(
          title: 'Locked',
          enabled: false,
          checked: true,
          onChanged: changes.add,
        ),
      );
      await tester.tap(find.text('Locked'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('tristate cycles through null', (tester) async {
      final changes = <bool?>[];
      await pumpApp(
        tester,
        MyCheckbox(
          title: 'Tri',
          tristate: true,
          checked: false,
          onChanged: changes.add,
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Tri'));
        await tester.pumpAndSettle();
      }
      expect(changes, hasLength(3));
      expect(changes.toSet(), containsAll(<bool?>[true, false]));
      await disposeApp(tester);
    });

    testWidgets('renders every shape, size and direction', (tester) async {
      await pumpApp(
        tester,
        Column(
          children: [
            for (final shape in MyCheckboxShape.values)
              for (final size in MyCheckboxSize.values)
                MyCheckbox(
                  title: '$shape $size',
                  checked: true,
                  shape: shape,
                  size: size,
                  showDivider: false,
                ),
            const MyCheckbox(
              title: 'left',
              contentDirection: MyContentDirection.left,
            ),
            const MyCheckbox(
              title: 'card',
              subtitle: 'sub',
              cardMode: true,
              checked: true,
            ),
            MyCheckbox(
              title: 'custom',
              customIconBuilder: (context, checked) =>
                  Icon(checked ?? false ? Icons.star : Icons.star_border),
              customContentBuilder: (context, checked, content) =>
                  Text('content $content'),
            ),
          ],
        ),
        scrollable: true,
      );
      expect(find.byType(MyCheckbox), findsNWidgets(9));
      expect(find.byIcon(Icons.star_border), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyCheckboxGroupContainer', () {
    testWidgets('tracks checked ids and honours maxSelected', (tester) async {
      final groups = <List<String>>[];
      final controller = MyCheckboxGroupController();
      var overloads = 0;
      await pumpApp(
        tester,
        MyCheckboxGroupContainer(
          controller: controller,
          selectIds: const ['a'],
          maxSelected: 2,
          onOverloadChecked: () => overloads++,
          onCheckBoxGroupChange: groups.add,
          child: const Column(
            children: [
              MyCheckbox(id: 'a', title: 'A'),
              MyCheckbox(id: 'b', title: 'B'),
              MyCheckbox(id: 'c', title: 'C'),
            ],
          ),
        ),
      );
      expect(controller.checked('a'), isTrue);

      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(groups.last, unorderedEquals(['a', 'b']));
      expect(controller.allChecked(), unorderedEquals(['a', 'b']));

      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();
      expect(overloads, 1);
      expect(controller.checked('c'), isFalse);

      controller.toggle('a', false);
      await tester.pump();
      expect(controller.allChecked(), ['b']);
      expect(controller.hasUnchecked(3), isTrue);

      controller.reverseAll();
      await tester.pump();
      expect(controller.checked('b'), isFalse);

      controller.deselectWhere(['a', 'c']);
      controller.selectWhere(['c']);
      await tester.pump();
      expect(controller.checked('c'), isTrue);
      expect(controller.allUnChecked(), isNotEmpty);
      await disposeApp(tester);
    });

    testWidgets('directional checkboxes and toggleAll', (tester) async {
      final controller = MyCheckboxGroupController();
      await pumpApp(
        tester,
        Column(
          children: [
            MyCheckboxGroupContainer(
              controller: controller,
              direction: Axis.horizontal,
              directionalMyCheckboxes: const [
                MyCheckbox(id: '0', title: 'Zero', showDivider: false),
                MyCheckbox(id: '1', title: 'One', showDivider: false),
              ],
            ),
            MyCheckboxGroupContainer(
              direction: Axis.vertical,
              cardMode: true,
              selectIds: const ['x'],
              directionalMyCheckboxes: const [
                MyCheckbox(id: 'x', title: 'Card X', cardMode: true),
                MyCheckbox(id: 'y', title: 'Card Y', cardMode: true),
              ],
            ),
          ],
        ),
      );
      controller.toggleAll(true);
      await tester.pump();
      expect(controller.allChecked(), unorderedEquals(['0', '1']));
      await tester.tap(find.text('Card Y'));
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });
  });

  group('MyCheckboxFormField', () {
    testWidgets('validator requires the box to be checked', (tester) async {
      final formKey = GlobalKey<MyFormState>();
      final changes = <bool>[];
      await pumpApp(
        tester,
        MyForm(
          key: formKey,
          child: MyCheckboxFormField(
            id: 'terms',
            initialValue: false,
            title: 'I agree',
            subtitle: 'Required',
            onChanged: changes.add,
            validator: (v) => v ? null : 'You must agree',
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('You must agree'), findsOneWidget);

      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();
      expect(changes, [true]);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('You must agree'), findsNothing);
      expect(formKey.currentState!.value['terms'], isTrue);
      await disposeApp(tester);
    });
  });
}
