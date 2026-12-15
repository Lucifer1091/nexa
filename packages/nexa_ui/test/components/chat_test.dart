import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

List<MyChatBubbleType> _types() => [
  MyChatBubbleType.plain,
  const MyPlainChatBubbleType(
    border: BorderSide(color: Colors.black),
    borderRadius: BorderRadius.all(Radius.circular(4)),
    padding: EdgeInsets.all(4),
  ),
  for (final corner in MyChatBubbleCornerDirectional.values)
    MyChatBubbleType.sharpCorner.copyWith(corner: () => corner),
  for (final behavior in [
    MyTailBehavior.first,
    MyTailBehavior.middle,
    MyTailBehavior.last,
  ])
    MyChatBubbleType.sharpCorner.copyWith(
      tailBehavior: () => behavior,
      padding: () => const EdgeInsets.all(6),
      borderRadius: () => BorderRadius.circular(6),
    ),
  for (final position in MyAxisDirectional.values)
    for (final tail in const [
      MyAxisAlignmentDirectional.start,
      MyAxisAlignmentDirectional.center,
      MyAxisAlignmentDirectional.end,
    ])
      MyChatBubbleType.tail.copyWith(
        position: () => position,
        tailAlignment: () => tail,
        size: () => const Size(10, 8),
        tailRadius: () => 2,
        tailBehavior: () => MyTailBehavior.first,
      ),
];

Widget _conversation() {
  return SingleChildScrollView(
    child: Column(
      children: [
        for (final type in _types())
          for (final alignment in const [
            MyAxisAlignmentDirectional.start,
            MyAxisAlignmentDirectional.end,
          ])
            MyChatGroup(
              color: Colors.blue,
              type: type,
              alignment: alignment,
              spacing: 4,
              avatarSpacing: 8,
              avatarAlignment: MyAxisAlignmentDirectional.end,
              border: const BorderSide(color: Colors.black),
              padding: const EdgeInsets.all(8),
              textStyle: const TextStyle(color: Colors.white),
              avatarPrefix: alignment == MyAxisAlignmentDirectional.start
                  ? const MyAvatar(
                      type: MyAvatarType.initials,
                      initials: 'JO',
                      size: MyAvatarSize.small,
                    )
                  : null,
              avatarSuffix: alignment == MyAxisAlignmentDirectional.end
                  ? const SizedBox(width: 20, height: 20)
                  : null,
              children: const [
                MyChatBubble(child: Text('first message')),
                MyChatBubble(child: Text('middle')),
                MyChatBubble(widthFactor: 0.5, child: Text('last')),
              ],
            ),
        MyChatReaction(
          reaction: const MyChatReactionContainer(child: Text('👍')),
          child: MyChatBubble(
            color: Colors.green,
            type: MyChatBubbleType.tail,
            child: const Text('reacted'),
          ),
        ),
        for (final corner in MyChatBubbleCornerDirectional.values)
          MyChatReaction(
            corner: corner,
            extraWidth: 8,
            alignment: MyAxisAlignmentDirectional.start,
            reaction: const MyChatReactionContainer(child: Text('?')),
            child: const MyChatBubble(child: Text('corner')),
          ),
        const MyChatCollapsible(collapsed: true, child: Text('collapsible')),
      ],
    ),
  );
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('renders every bubble type and reaction ($direction)', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Directionality(textDirection: direction, child: _conversation()),
        size: const Size(800, 3000),
      );
      expect(find.text('reacted'), findsOneWidget);
      expect(find.text('👍'), findsOneWidget);
      expect(find.text('collapsible'), findsOneWidget);
      expect(find.text('first message'), findsWidgets);
      // Bubbles aligned to the end sit on the trailing side of the lane.
      final reacted = tester.getRect(find.text('reacted'));
      if (direction == TextDirection.ltr) {
        expect(reacted.right, greaterThan(400));
      } else {
        expect(reacted.left, lessThan(400));
      }
      await disposeApp(tester);
    });
  }

  testWidgets('a lone bubble without a group renders with defaults', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Column(
        children: [
          MyChatBubble(
            alignment: MyAxisAlignmentDirectional.start,
            borderRadius: BorderRadius.circular(2),
            padding: const EdgeInsets.all(2),
            border: const BorderSide(),
            child: const Text('alone'),
          ),
          const MyChatBubble(child: Text('default')),
        ],
      ),
    );
    expect(tester.getRect(find.text('alone')).left, lessThan(100));
    expect(tester.getRect(find.text('default')).right, greaterThan(700));
    await disposeApp(tester);
  });

  testWidgets('the default tail is drawn on the side its padding reserves', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(
        child: MyChatBubble(
          color: Colors.blue,
          type: MyChatBubbleType.tail,
          child: SizedBox(width: 100, height: 40),
        ),
      ),
    );
    final tailFinder = find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          widget.painter.runtimeType.toString() == '_TailPainter',
    );
    expect(tailFinder, findsOneWidget);
    // The 8px tail sits after the bubble's end edge, inside the right
    // padding (LTR), at the bottom: not below the bubble.
    final padding = tester.widget<Padding>(
      find.ancestor(of: tailFinder, matching: find.byType(Padding)).first,
    );
    expect(padding.padding, const EdgeInsets.only(right: 8));
    final bubble = tester.getSize(tailFinder);
    expect(
      tester.renderObject(tailFinder),
      paints..path(
        includes: [Offset(bubble.width + 2, bubble.height - 1)],
        excludes: [Offset(bubble.width - 4, bubble.height + 4)],
      ),
    );
    await disposeApp(tester);
  });

  test('MyTailChatBubbleType.copyWith keeps and replaces padding', () {
    const type = MyTailChatBubbleType(padding: EdgeInsets.all(3));
    expect(type.copyWith(size: () => const Size(4, 4)).padding, type.padding);
    expect(
      type.copyWith(padding: () => const EdgeInsets.all(9)).padding,
      const EdgeInsets.all(9),
    );
  });

  test('axis helpers resolve directions', () {
    expect(
      MyAxisDirectional.start.resolve(TextDirection.ltr),
      AxisDirection.left,
    );
    expect(
      MyAxisDirectional.start.resolve(TextDirection.rtl),
      AxisDirection.right,
    );
    expect(
      MyAxisDirectional.end.resolve(TextDirection.ltr),
      AxisDirection.right,
    );
    expect(
      MyAxisDirectional.end.resolve(TextDirection.rtl),
      AxisDirection.left,
    );
    expect(MyAxisDirectional.up.resolve(TextDirection.rtl), AxisDirection.up);
    expect(
      MyAxisDirectional.down.resolve(TextDirection.ltr),
      AxisDirection.down,
    );
    for (final d in MyAxisDirectional.values) {
      expect(d.reversed.reversed, d);
    }

    final insets = const MyAxisInsetsDirectional(start: 1, end: 2);
    expect(insets.resolve(TextDirection.rtl).resolveValue(Axis.horizontal), (
      start: 2.0,
      end: 1.0,
    ));
    expect(insets.resolve(TextDirection.ltr).resolveValue(Axis.horizontal), (
      start: 1.0,
      end: 2.0,
    ));
    expect(
      const MyAxisInsets(
        start: 3,
        end: 4,
      ).resolve(TextDirection.rtl).resolveValue(Axis.vertical),
      (start: 3.0, end: 4.0),
    );

    final end = MyAxisAlignmentDirectional.end.resolve(TextDirection.rtl);
    expect(end.resolveValue(Axis.horizontal), -1);
    expect(end.resolveValue(Axis.vertical), 1);
    expect(end.alongValue(Axis.horizontal, 100), 0);
    expect(
      MyAxisAlignment.right
          .resolve(TextDirection.ltr)
          .asHorizontalAlignment(MyAxisAlignment.center),
      Alignment.centerRight,
    );
    expect(
      MyAxisAlignment.left.asVerticalAlignment(MyAxisAlignment.right),
      const Alignment(1, -1),
    );

    for (final corner in MyChatBubbleCornerDirectional.values) {
      expect(
        corner.resolve(TextDirection.ltr),
        isNot(corner.resolve(TextDirection.rtl)),
      );
    }
  });
}
