import 'package:flutter/semantics.dart';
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
              contentDirection: MyContentDirection.start,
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

  group('regressions', () {
    SemanticsProperties semanticsOf(WidgetTester tester, String title) {
      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.ancestor(
                of: find.text(title),
                matching: find.byWidgetPredicate(
                  (widget) => widget is MyCheckbox,
                ),
              ),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Semantics && widget.properties.checked != null,
              ),
            )
            .first,
      );
      return semantics.properties;
    }

    testWidgets('controller does nothing after the group is disposed', (
      tester,
    ) async {
      final controller = MyCheckboxGroupController();
      await pumpApp(
        tester,
        MyCheckboxGroup(
          controller: controller,
          child: const MyCheckbox(id: 'a', title: 'A'),
        ),
      );
      await disposeApp(tester);
      controller
        ..toggle('a', true)
        ..toggleAll(true)
        ..reverseAll();
      expect(tester.takeException(), isNull);
      expect(controller.allChecked(), isEmpty);
    });

    testWidgets('a swapped controller detaches from the group', (tester) async {
      final first = MyCheckboxGroupController();
      final second = MyCheckboxGroupController();
      Widget build(MyCheckboxGroupController controller) => MyCheckboxGroup(
        controller: controller,
        checkedIds: const ['a'],
        child: const MyCheckbox(id: 'a', title: 'A'),
      );
      await pumpApp(tester, build(first));
      await tester.pumpWidget(buildTestApp(build(second)));
      expect(first.allChecked(), isEmpty);
      expect(second.allChecked(), ['a']);
      await disposeApp(tester);
    });

    testWidgets('a check rejected by maxChecked is not reported', (
      tester,
    ) async {
      final changes = <bool?>[];
      final groups = <List<String>>[];
      var overloads = 0;
      await pumpApp(
        tester,
        MyCheckboxGroup(
          maxChecked: 1,
          checkedIds: const ['a'],
          onOverloadChecked: () => overloads++,
          onChangeGroup: groups.add,
          child: Column(
            children: [
              const MyCheckbox(id: 'a', title: 'A'),
              MyCheckbox(id: 'b', title: 'B', onChanged: changes.add),
            ],
          ),
        ),
      );
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(overloads, 1);
      expect(changes, isEmpty);
      expect(groups, isEmpty);
      expect(semanticsOf(tester, 'B').checked, isFalse);
      await disposeApp(tester);
    });

    testWidgets('toggleAll and reverseAll notify the group once', (
      tester,
    ) async {
      final controller = MyCheckboxGroupController();
      final groups = <List<String>>[];
      await pumpApp(
        tester,
        MyCheckboxGroup(
          controller: controller,
          onChangeGroup: groups.add,
          child: const Column(
            children: [
              MyCheckbox(id: 'a', title: 'A'),
              MyCheckbox(id: 'b', title: 'B'),
              MyCheckbox(id: 'c', title: 'C'),
            ],
          ),
        ),
      );
      controller.toggleAll(true);
      await tester.pump();
      expect(groups, hasLength(1));
      expect(groups.last, unorderedEquals(['a', 'b', 'c']));

      controller.toggle('a', false);
      await tester.pump();
      expect(groups, hasLength(2));

      controller.reverseAll();
      await tester.pump();
      expect(groups, hasLength(3));
      expect(groups.last, ['a']);
      await disposeApp(tester);
    });

    testWidgets('semantics report the effective checked value', (tester) async {
      await pumpApp(
        tester,
        Column(
          children: [
            const MyCheckboxGroup(
              checkedIds: ['a'],
              child: MyCheckbox(id: 'a', title: 'Grouped'),
            ),
            MyCheckbox(title: 'Loose', onChanged: (_) {}),
            const MyCheckbox(title: 'Tri', tristate: true),
            MyRadioGroup(
              selectId: 'r',
              child: const MyRadio(id: 'r', title: 'Radio'),
            ),
          ],
        ),
      );
      expect(semanticsOf(tester, 'Grouped').checked, isTrue);

      // An uncontrolled checkbox reads its own state after a tap.
      expect(semanticsOf(tester, 'Loose').checked, isFalse);
      await tester.tap(find.text('Loose'));
      await tester.pumpAndSettle();
      expect(semanticsOf(tester, 'Loose').checked, isTrue);

      final tri = semanticsOf(tester, 'Tri');
      expect(tri.checked, isFalse);
      expect(tri.mixed, isTrue);

      final radio = semanticsOf(tester, 'Radio');
      expect(radio.checked, isTrue);
      expect(radio.inMutuallyExclusiveGroup, isTrue);
      await disposeApp(tester);
    });
  });

  group('prop updates', () {
    testWidgets('a same-content checkedIds rebuild keeps the user state', (
      tester,
    ) async {
      final controller = MyCheckboxGroupController();
      // A fresh list on every build, as callers often write it.
      Widget build(String initial) => MyCheckboxGroup(
        controller: controller,
        checkedIds: [initial],
        child: const Column(
          children: [
            MyCheckbox(id: 'a', title: 'A'),
            MyCheckbox(id: 'b', title: 'B'),
          ],
        ),
      );
      await pumpApp(tester, build('a'));
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(controller.allChecked(), unorderedEquals(['a', 'b']));

      await tester.pumpWidget(buildTestApp(build('a')));
      await tester.pump();
      expect(controller.allChecked(), unorderedEquals(['a', 'b']));

      // A changed list still resets the group.
      await tester.pumpWidget(buildTestApp(build('b')));
      await tester.pump();
      expect(controller.allChecked(), ['b']);
      await disposeApp(tester);
    });

    testWidgets('an uncontrolled checkbox survives a same-prop rebuild', (
      tester,
    ) async {
      Widget build(bool checked) => Center(
        child: MyCheckbox(title: 'Terms', checked: checked),
      );
      MyCheckboxState state() =>
          tester.state<MyCheckboxState>(find.byType(MyCheckbox));
      await pumpApp(tester, build(false));
      await tester.tap(find.text('Terms'));
      await tester.pump();
      expect(state().checked, isTrue);

      await tester.pumpWidget(buildTestApp(build(false)));
      await tester.pump();
      expect(state().checked, isTrue);

      // A changed prop is still followed.
      await tester.pumpWidget(buildTestApp(build(true)));
      await tester.pump();
      await tester.pumpWidget(buildTestApp(build(false)));
      await tester.pump();
      expect(state().checked, isFalse);
      await disposeApp(tester);
    });

    testWidgets('removing and adding an external focus node', (tester) async {
      final external = FocusNode();
      addTearDown(external.dispose);
      Widget build(FocusNode? node) => Center(
        child: MyCheckbox(
          title: 'Focus',
          focus: MyFocusableParams(focusNode: node),
        ),
      );
      MyCheckboxState state() =>
          tester.state<MyCheckboxState>(find.byType(MyCheckbox));
      await pumpApp(tester, build(external));
      expect(state().focusNode, same(external));

      await tester.pumpWidget(buildTestApp(build(null)));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final internal = state().focusNode;
      expect(internal, isNot(same(external)));

      await tester.pumpWidget(buildTestApp(build(external)));
      await tester.pump();
      expect(state().focusNode, same(external));
      await disposeApp(tester);
      expect(tester.takeException(), isNull);
      // The external node was not disposed by the checkbox.
      expect(() => external.addListener(() {}), returnsNormally);
    });
  });
}
