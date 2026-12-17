import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

// Visual states that used to be hard to tell apart: an input's error
// border, a select's placeholder, and disabled selects and cells.

MyColorScheme _scheme(WidgetTester tester, Type type) =>
    MyTheme.of(tester.element(find.byType(type))).colorScheme;

/// Whether any decorated box under [type] paints with [color].
bool _paints(WidgetTester tester, Type type, Color color) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(type),
        matching: find.byType(DecoratedBox),
      ),
    )
    .any((box) => box.decoration.toString().contains(color.toString()));

Widget _top(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

void main() {
  testWidgets('an input with an error draws a destructive border', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _top(const MyInput(decoration: MyDecoration(hasError: true))),
    );
    final scheme = _scheme(tester, MyInput);
    expect(_paints(tester, MyInput, scheme.destructive), isTrue);
    await disposeApp(tester);
  });

  testWidgets('an input without an error keeps the neutral border', (
    tester,
  ) async {
    await pumpApp(tester, _top(const MyInput()));
    final scheme = _scheme(tester, MyInput);
    expect(_paints(tester, MyInput, scheme.destructive), isFalse);
    expect(_paints(tester, MyInput, scheme.border), isTrue);
    await disposeApp(tester);
  });

  testWidgets('a select placeholder is muted', (tester) async {
    await pumpApp(
      tester,
      _top(
        MySelect<String>(
          minWidth: 200,
          placeholder: const Text('Select a fruit'),
          options: const [MyOption(value: 'Apple', child: Text('Apple'))],
        ),
      ),
    );
    final scheme = _scheme(tester, MySelect<String>);
    final style = DefaultTextStyle.of(
      tester.element(find.text('Select a fruit')),
    ).style;
    expect(style.color, scheme.mutedForeground);
    await disposeApp(tester);
  });

  testWidgets('a disabled select is faded', (tester) async {
    await pumpApp(
      tester,
      _top(
        MySelect<String>(
          minWidth: 200,
          enabled: false,
          placeholder: const Text('Disabled'),
          options: const [MyOption(value: 'Apple', child: Text('Apple'))],
        ),
      ),
    );
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('Disabled'), matching: find.byType(Opacity)),
    );
    expect(opacity.opacity, 0.5);
    await disposeApp(tester);
  });

  testWidgets('a disabled cell fades its content', (tester) async {
    await pumpApp(
      tester,
      _top(const MyCell(title: 'Disabled', enabled: false, arrow: true)),
    );
    expect(
      find.ancestor(of: find.text('Disabled'), matching: find.byType(Opacity)),
      findsOneWidget,
    );
    await disposeApp(tester);
  });

  testWidgets('an enabled cell is not faded', (tester) async {
    await pumpApp(tester, _top(const MyCell(title: 'Enabled')));
    expect(
      find.ancestor(of: find.text('Enabled'), matching: find.byType(Opacity)),
      findsNothing,
    );
    await disposeApp(tester);
  });

  testWidgets('result and progress status icons come from Material Icons, '
      'so apps need no cupertino_icons dependency', (tester) async {
    await pumpApp(
      tester,
      const Column(
        children: [
          MyResult(theme: MyResultTheme.success, title: 'Done'),
          MyResult(theme: MyResultTheme.error, title: 'Failed'),
          MyResult(theme: MyResultTheme.warning, title: 'Careful'),
        ],
      ),
    );
    final families = tester
        .widgetList<Icon>(find.byType(Icon))
        .map((icon) => icon.icon?.fontFamily)
        .toSet();
    expect(families, {'MaterialIcons'});
    await disposeApp(tester);
  });
}
