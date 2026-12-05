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
    expect(find.text('MyDividerType.solid MyTextAlignment.left'), findsOne);
    expect(find.text('hidden line'), findsOneWidget);
    await disposeApp(tester);
  });
}
