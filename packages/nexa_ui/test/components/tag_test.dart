import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyTag close icon calls onCloseTap', (tester) async {
    var closed = 0;
    await pumpApp(
      tester,
      Center(
        child: MyTag(
          'Closable',
          icon: Icons.star,
          needCloseIcon: true,
          onCloseTap: () => closed++,
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(closed, 1);
    await disposeApp(tester);
  });

  testWidgets('MyTag renders every theme, size, shape and variant', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Wrap(
        children: [
          for (final theme in [null, ...MyTagTheme.values])
            for (final shape in MyTagShape.values)
              for (final outline in [false, true])
                MyTag('tag', theme: theme, shape: shape, isOutline: outline),
          for (final size in MyTagSize.values)
            MyTag('size $size', size: size, iconWidget: const Icon(Icons.abc)),
          const MyTag('disabled', enable: false),
          const MyTag('disabled outline', enable: false, isOutline: true),
          Builder(
            builder: (context) => MyTag(
              'custom',
              style: MyTagStyle(
                context: context,
                textColor: Colors.white,
                backgroundColor: Colors.black,
                border: 1,
                borderColor: Colors.red,
                borderRadius: BorderRadius.circular(2),
              ),
              fixedWidth: 80,
              padding: const EdgeInsets.all(2),
              textColor: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      size: const Size(1200, 1600),
    );
    expect(find.text('custom'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MySelectTag toggles and reports selection', (tester) async {
    final values = <bool>[];
    await pumpApp(
      tester,
      Column(
        children: [
          MySelectTag(
            'Pick',
            theme: MyTagTheme.primary,
            onSelectChanged: values.add,
          ),
          MySelectTag(
            'Outline',
            isOutline: true,
            isSelected: true,
            onSelectChanged: values.add,
          ),
          MySelectTag('Disabled', enable: false, onSelectChanged: values.add),
          MySelectTag(
            'Disabled outline',
            enable: false,
            isOutline: true,
            onSelectChanged: values.add,
          ),
        ],
      ),
    );
    await tester.tap(find.text('Pick'));
    await tester.pump();
    await tester.tap(find.text('Pick'));
    await tester.pump();
    await tester.tap(find.text('Outline'));
    await tester.pump();
    await tester.tap(find.text('Disabled'));
    await tester.pump();
    expect(values, [true, false, false]);
    await disposeApp(tester);
  });

  testWidgets('an uncontrolled MySelectTag survives a same-prop rebuild', (
    tester,
  ) async {
    final changes = <bool>[];
    Widget build(bool selected) => Center(
      child: MySelectTag(
        'Pick',
        isSelected: selected,
        onSelectChanged: changes.add,
      ),
    );
    await pumpApp(tester, build(false));
    await tester.tap(find.text('Pick'));
    await tester.pump();
    expect(changes, [true]);

    await tester.pumpWidget(buildTestApp(build(false)));
    await tester.pump();
    // Still selected, so the next tap deselects.
    await tester.tap(find.text('Pick'));
    await tester.pump();
    expect(changes, [true, false]);

    // A changed prop is still followed.
    await tester.pumpWidget(buildTestApp(build(true)));
    await tester.pump();
    await tester.tap(find.text('Pick'));
    await tester.pump();
    expect(changes, [true, false, false]);
    await disposeApp(tester);
  });
}
