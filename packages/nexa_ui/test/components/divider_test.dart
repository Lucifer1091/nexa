import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyDivider renders every type, alignment and direction', (
    tester,
  ) async {
    final horizontal = <Widget>[
      for (final type in MyDividerType.values) ...[
        MyDivider(type: type),
        MyDivider(type: type, color: Colors.red, thickness: 2),
        for (final alignment in MyTextAlignment.values)
          MyDivider(type: type, text: '$type $alignment', alignment: alignment),
      ],
      const MyDivider(
        widget: Icon(Icons.star),
        gap: EdgeInsets.all(4),
        margin: EdgeInsets.all(4),
      ),
      const MyDivider(text: 'hidden line', hideLine: true, height: 200),
      const MyDivider(
        type: MyDividerType.dashed,
        dashLength: 4,
        dashSpace: 2,
        width: 200,
      ),
      const MyDivider(
        type: MyDividerType.wavy,
        waveLength: 10,
        waveHeight: 4,
        width: 200,
      ),
    ];
    final vertical = <Widget>[
      for (final type in MyDividerType.values) ...[
        SizedBox(
          height: 200,
          child: MyDivider(type: type, direction: Axis.vertical),
        ),
        for (final alignment in MyTextAlignment.values)
          SizedBox(
            height: 200,
            child: MyDivider(
              type: type,
              direction: Axis.vertical,
              text: 'v',
              alignment: alignment,
            ),
          ),
      ],
      const SizedBox(
        height: 200,
        child: MyDivider(direction: Axis.vertical, widget: Icon(Icons.star)),
      ),
      const SizedBox(
        height: 200,
        child: MyDivider(
          direction: Axis.vertical,
          text: 'hidden',
          hideLine: true,
          height: 100,
        ),
      ),
    ];
    await pumpApp(
      tester,
      Column(
        children: [
          ...horizontal,
          Row(children: vertical),
        ],
      ),
      size: const Size(1600, 4000),
      scrollable: true,
    );
    expect(find.text('MyDividerType.solid MyTextAlignment.start'), findsOne);
    expect(find.text('hidden line'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('a non-advancing dash or wave step is rejected, not looped', (
    tester,
  ) async {
    for (final divider in const [
      MyDivider(
        type: MyDividerType.dashed,
        dashLength: 0,
        dashSpace: 0,
        width: 100,
      ),
      MyDivider(type: MyDividerType.wavy, waveLength: 0, width: 100),
    ]) {
      await pumpApp(tester, divider);
      expect(tester.takeException(), isA<AssertionError>());
    }
    await disposeApp(tester);
  });

  testWidgets('wavy divider repaints on change and honours waveHeight', (
    tester,
  ) async {
    Widget wavy(Color color, double waveHeight) => Center(
      child: MyDivider(
        type: MyDividerType.wavy,
        color: color,
        width: 200,
        thickness: 2,
        waveLength: 20,
        waveHeight: waveHeight,
      ),
    );
    RenderCustomPaint render() => tester.renderObject<RenderCustomPaint>(
      find
          .descendant(
            of: find.byType(MyDivider),
            matching: find.byType(CustomPaint),
          )
          .first,
    );

    await pumpApp(tester, wavy(Colors.red, 20));
    final before = render().painter!;
    // A 20px wave rises 10px above the 2px line at a quarter wave length.
    expect(
      render(),
      paints..path(color: Colors.red, includes: const [Offset(5, -4)]),
    );

    await tester.pumpWidget(buildTestApp(wavy(Colors.blue, 20)));
    expect(render().painter!.shouldRepaint(before), isTrue);

    await tester.pumpWidget(buildTestApp(wavy(Colors.blue, 6)));
    expect(
      render(),
      paints..path(color: Colors.blue, excludes: const [Offset(5, -4)]),
    );
    await disposeApp(tester);
  });
}
