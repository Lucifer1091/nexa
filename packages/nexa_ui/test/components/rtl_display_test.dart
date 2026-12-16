import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import 'package:nexa_ui/src/widgets/components/skeleton/my_skeleton_shimmer.dart';

import '../support/pump.dart';

/// Pumps [child] under an explicit [direction].
Future<void> _pumpDirectional(
  WidgetTester tester,
  TextDirection direction,
  Widget child, {
  Size size = const Size(800, 800),
}) {
  return pumpApp(
    tester,
    Directionality(
      textDirection: direction,
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
    size: size,
  );
}

double _cx(WidgetTester tester, Finder finder) => tester.getCenter(finder).dx;

const _hebrew =
    'שלום עולם זהו טקסט ארוך מאוד שנועד לבדוק את חיתוך השורות בכיוון '
    'מימין לשמאל כאשר יש הרבה מילים בפסקה אחת ארוכה ';

void main() {
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;

    testWidgets('MyAvatar display stack starts at the reading start '
        '($direction)', (tester) async {
      await _pumpDirectional(
        tester,
        direction,
        const MyAvatar(
          type: MyAvatarType.display,
          avatars: [Icons.person, Icons.star],
          infoText: '+5',
        ),
      );
      final first = _cx(tester, find.byIcon(Icons.person));
      final info = _cx(tester, find.text('+5'));
      expect(rtl ? first > info : first < info, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyBadgeWrapper end offset follows direction ($direction)', (
      tester,
    ) async {
      const host = Key('host');
      await _pumpDirectional(
        tester,
        direction,
        const MyBadgeWrapper(
          badge: MyBadge(MyBadgeType.message, count: 4),
          top: 0,
          end: 0,
          child: SizedBox(key: host, width: 100, height: 40),
        ),
      );
      final badge = tester.getRect(find.byType(MyBadge));
      final child = tester.getRect(find.byKey(host));
      if (rtl) {
        expect(badge.left, child.left);
      } else {
        expect(badge.right, child.right);
      }
      await disposeApp(tester);
    });

    testWidgets('MyBadge subscript and bubble mirror ($direction)', (
      tester,
    ) async {
      await _pumpDirectional(
        tester,
        direction,
        const Column(
          children: [
            MyBadge(MyBadgeType.subscript, message: 'N'),
            MyBadge(MyBadgeType.bubble, message: 'hot'),
          ],
        ),
      );
      final transform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(MyBadge).first,
              matching: find.byType(Transform),
            )
            .first,
      );
      // storage[1] is sin(angle): the ribbon text tilts the other way in RTL.
      expect(transform.transform.storage[1] < 0, rtl);

      final bubble = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(MyBadge).last,
              matching: find.byType(Container),
            )
            .first,
      );
      final radius = (bubble.decoration! as BoxDecoration).borderRadius!
          .resolve(direction);
      // The sharp corner is the bottom-start one.
      expect(
        rtl ? radius.bottomRight : radius.bottomLeft,
        const Radius.circular(1),
      );
      await disposeApp(tester);
    });

    testWidgets('MyBanner topStart sits on the reading start ($direction)', (
      tester,
    ) async {
      const host = Key('host');
      await _pumpDirectional(
        tester,
        direction,
        const MyBanner(
          label: 'Hi',
          child: SizedBox(key: host, width: 200, height: 100),
        ),
      );
      final label = _cx(tester, find.text('Hi'));
      final child = _cx(tester, find.byKey(host));
      expect(rtl ? label > child : label < child, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyTag icon leads and close icon trails ($direction)', (
      tester,
    ) async {
      await _pumpDirectional(
        tester,
        direction,
        const Column(
          children: [
            MyTag('Tag', iconWidget: Icon(Icons.star), needCloseIcon: true),
            MyTag('Mark', shape: MyTagShape.mark),
          ],
        ),
      );
      final icon = _cx(tester, find.byIcon(Icons.star));
      final text = _cx(tester, find.text('Tag'));
      final close = _cx(tester, find.byIcon(Icons.close_rounded));
      if (rtl) {
        expect(icon > text && text > close, isTrue);
      } else {
        expect(icon < text && text < close, isTrue);
      }

      final mark = tester.widget<Container>(
        find
            .ancestor(of: find.text('Mark'), matching: find.byType(Container))
            .last,
      );
      final radius = (mark.decoration! as BoxDecoration).borderRadius!.resolve(
        direction,
      );
      // Only the reading-end corners are rounded.
      expect(rtl ? radius.topLeft : radius.topRight, isNot(Radius.zero));
      expect(rtl ? radius.topRight : radius.topLeft, Radius.zero);
      await disposeApp(tester);
    });

    for (final style in MyThumbnailStyle.values) {
      testWidgets('MyImageViewer start thumbnails follow direction '
          '(${style.name}, $direction)', (tester) async {
        await _pumpDirectional(
          tester,
          direction,
          SizedBox(
            width: 400,
            child: MyImageViewer(
              images: const [Icons.looks_one, Icons.looks_two],
              thumbnailAlignment: MyThumbnailAlignment.start,
              style: style,
            ),
          ),
        );
        final strip = _cx(tester, find.byType(ListView));
        final slider = _cx(tester, find.byType(PageView));
        expect(rtl ? strip > slider : strip < slider, isTrue);
        await disposeApp(tester);
      });
    }

    testWidgets('MyDivider start text sits at the reading start '
        '($direction)', (tester) async {
      await _pumpDirectional(
        tester,
        direction,
        const SizedBox(
          width: 400,
          child: Column(
            children: [
              MyDivider(text: 'Start', alignment: MyTextAlignment.start),
              MyDivider(text: 'End', alignment: MyTextAlignment.end),
            ],
          ),
        ),
      );
      final start = _cx(tester, find.text('Start'));
      final end = _cx(tester, find.text('End'));
      expect(rtl ? start > 200 && end < 200 : start < 200 && end > 200, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyFooter link separators trail each link ($direction)', (
      tester,
    ) async {
      await _pumpDirectional(
        tester,
        direction,
        const SizedBox(
          width: 400,
          child: MyFooter(
            MyFooterType.link,
            links: [
              MyLink(text: 'A'),
              MyLink(text: 'B'),
            ],
          ),
        ),
      );
      final a = _cx(tester, find.text('A'));
      final b = _cx(tester, find.text('B'));
      expect(rtl ? a > b : a < b, isTrue);
      final container = tester.widget<Container>(
        find
            .ancestor(of: find.text('A'), matching: find.byType(Container))
            .first,
      );
      final border = (container.decoration! as BoxDecoration).border!;
      final resolved = border as BorderDirectional;
      expect(resolved.end, isNot(BorderSide.none));
      expect(resolved.start, BorderSide.none);
      await disposeApp(tester);
    });

    testWidgets('MyDropCapText uses the ambient direction ($direction)', (
      tester,
    ) async {
      await _pumpDirectional(
        tester,
        direction,
        const SizedBox(
          width: 300,
          child: MyDropCapText(
            'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do '
            'eiusmod tempor incididunt ut labore et dolore magna aliqua.',
          ),
        ),
      );
      final texts = find.descendant(
        of: find.byType(MyDropCapText),
        matching: find.byType(RichText),
      );
      final cap = tester.widget<RichText>(texts.at(0));
      expect(cap.textDirection, direction);
      final capX = tester.getCenter(texts.at(0)).dx;
      final besideX = tester.getCenter(texts.at(1)).dx;
      expect(rtl ? capX > besideX : capX < besideX, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyChatBubble and MyChatReaction resolve start corners '
        '($direction)', (tester) async {
      await _pumpDirectional(
        tester,
        direction,
        SizedBox(
          width: 400,
          child: Column(
            children: [
              MyChatBubble(
                type: MyChatBubbleType.sharpCorner.copyWith(
                  corner: () => MyChatBubbleCorner.topStart,
                  tailBehavior: () => MyTailBehavior.first,
                ),
                child: const Text('sharp'),
              ),
              MyChatReaction(
                corner: MyChatBubbleCorner.bottomStart,
                reaction: const MyChatReactionContainer(child: Text('R')),
                child: MyChatBubble(child: const Text('bubble text here')),
              ),
            ],
          ),
        ),
      );
      final sharp = tester.widget<Container>(
        find
            .ancestor(of: find.text('sharp'), matching: find.byType(Container))
            .first,
      );
      final radius = (sharp.decoration! as BoxDecoration).borderRadius!.resolve(
        direction,
      );
      expect(rtl ? radius.topRight : radius.topLeft, Radius.zero);
      expect(rtl ? radius.topLeft : radius.topRight, isNot(Radius.zero));

      final reaction = _cx(tester, find.text('R'));
      final bubble = _cx(tester, find.text('bubble text here'));
      expect(rtl ? reaction > bubble : reaction < bubble, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyProgress fills from and labels at the reading start '
        '($direction)', (tester) async {
      await _pumpDirectional(
        tester,
        direction,
        SizedBox(
          width: 400,
          child: MyProgress(
            type: MyProgressType.linear,
            value: 0.5,
            progressLabelPosition: MyProgressLabelPosition.start,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final stack = tester.widget<Stack>(
        find.descendant(
          of: find.byType(MyProgress),
          matching: find.byType(Stack),
        ),
      );
      final track = tester.getRect(find.byWidget(stack.children[0]));
      final fill = tester.getRect(
        find.descendant(
          of: find.byWidget(stack.children[1]),
          matching: find.byType(Container),
        ),
      );
      // Half of the track, not half of the row that includes the label.
      expect(fill.width, moreOrLessEquals(track.width / 2, epsilon: 0.5));
      if (rtl) {
        expect(fill.right, track.right);
      } else {
        expect(fill.left, track.left);
      }
      final label = _cx(tester, find.text('50%'));
      expect(rtl ? label > track.center.dx : label < track.center.dx, isTrue);
      await disposeApp(tester);
    });

    testWidgets('MyReadMoreText cuts right-to-left lines at their end '
        '($direction)', (tester) async {
      await _pumpDirectional(
        tester,
        direction,
        SizedBox(
          width: 300,
          child: MyReadMoreText(
            _hebrew * 3,
            trimMode: MyTrimMode.line,
            trimLines: 2,
            selectable: false,
            trimCollapsedText: ' ...',
            textDirection: direction,
          ),
        ),
      );
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byType(MyReadMoreText),
          matching: find.byType(Text),
        ),
      );
      final shown = text.textSpan!.toPlainText();
      // The cut keeps most of the two lines, whatever the direction.
      expect(shown.length, greaterThan(34));
      await disposeApp(tester);
    });
  }

  test('MySkeletonShimmer horizontal directions follow text direction', () {
    final clock = MySkeletonClock();
    addTearDown(clock.dispose);
    MySkeletonShimmer shimmer(MySkeletonDirection d, TextDirection t) =>
        MySkeletonShimmer(
          clock: clock,
          style: MySkeletonStyle(direction: d),
          colors: const [Colors.black, Colors.white],
          screenSize: const Size(100, 100),
          textDirection: t,
        );
    const space = Size(100, 10);
    final ltrStart = shimmer(
      MySkeletonDirection.startToEnd,
      TextDirection.ltr,
    ).gradientRect(space, 0.25);
    final rtlStart = shimmer(
      MySkeletonDirection.startToEnd,
      TextDirection.rtl,
    ).gradientRect(space, 0.25);
    final ltrEnd = shimmer(
      MySkeletonDirection.endToStart,
      TextDirection.ltr,
    ).gradientRect(space, 0.25);
    expect(rtlStart, ltrEnd);
    expect(rtlStart, isNot(ltrStart));
  });
}
