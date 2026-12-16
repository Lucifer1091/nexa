import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

/// Wraps [child] in a right-to-left [Directionality].
Widget _rtl(Widget child) =>
    Directionality(textDirection: TextDirection.rtl, child: child);

const _surface = Size(400, 800);

void main() {
  group('RTL: widget helpers', () {
    testWidgets('padding(start:) insets from the right in RTL', (tester) async {
      await pumpApp(
        tester,
        _rtl(
          const Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(width: 100, height: 20),
          ).padding(start: 8, end: 2),
        ),
        size: _surface,
      );
      final box = find.byType(SizedBox).last;
      expect(tester.getTopRight(box).dx, _surface.width - 8);
    });

    testWidgets('padding(start:) insets from the left in LTR', (tester) async {
      await pumpApp(
        tester,
        const Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: 100, height: 20),
        ).padding(start: 8, end: 2),
        size: _surface,
      );
      final box = find.byType(SizedBox).last;
      expect(tester.getTopLeft(box).dx, 8);
    });

    testWidgets('gradient() resolves directional gradients in RTL', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _rtl(
          const SizedBox(width: 50, height: 50).gradient(
            const LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('RTL: MyBorder', () {
    test('start/end resolve to physical sides by direction', () {
      const border = MyBorder(
        start: MyBorderSide(width: 1),
        end: MyBorderSide(width: 3),
      );
      final ltr = border.toBorder();
      expect(ltr.left.width, 1);
      expect(ltr.right.width, 3);
      final rtl = border.toBorder(textDirection: TextDirection.rtl);
      expect(rtl.left.width, 3);
      expect(rtl.right.width, 1);
    });

    testWidgets('MyDecorator paints the start side on the right in RTL', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _rtl(
          const Center(
            child: MyDecorator(
              decoration: MyDecoration(
                border: MyBorder(start: MyBorderSide(width: 4)),
              ),
              child: SizedBox(width: 40, height: 40),
            ),
          ),
        ),
      );
      final box = tester
          .widgetList<Container>(find.byType(Container))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((d) => d.border != null);
      final border = box.border! as Border;
      expect(border.right.width, 4);
      expect(border.left, BorderSide.none);
    });
  });

  group('RTL: MyPortal anchors', () {
    Widget portal(MyAnchorBase anchor) => Center(
      child: MyPortal(
        visible: true,
        anchor: anchor,
        portalBuilder: (_) =>
            const SizedBox(key: Key('overlay'), width: 60, height: 30),
        child: const SizedBox(key: Key('target'), width: 120, height: 20),
      ),
    );

    testWidgets('MyAnchor defaults to the start corners (right in RTL)', (
      tester,
    ) async {
      await pumpApp(tester, _rtl(portal(const MyAnchor())), size: _surface);
      await tester.pump();
      final target = tester.getRect(find.byKey(const Key('target')));
      final overlay = tester.getRect(find.byKey(const Key('overlay')));
      expect(overlay.right, target.right);
      expect(overlay.top, target.bottom);
    });

    testWidgets('MyAnchor defaults to the start corners (left in LTR)', (
      tester,
    ) async {
      await pumpApp(tester, portal(const MyAnchor()), size: _surface);
      await tester.pump();
      final target = tester.getRect(find.byKey(const Key('target')));
      final overlay = tester.getRect(find.byKey(const Key('overlay')));
      expect(overlay.left, target.left);
    });

    testWidgets('MyAnchorAuto resolves directional anchors in RTL', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _rtl(
          portal(
            const MyAnchorAuto(
              followerAnchor: AlignmentDirectional.topStart,
              targetAnchor: AlignmentDirectional.bottomStart,
              viewportPadding: EdgeInsetsDirectional.only(start: 8),
            ),
          ),
        ),
        size: _surface,
      );
      await tester.pump();
      final target = tester.getRect(find.byKey(const Key('target')));
      final overlay = tester.getRect(find.byKey(const Key('overlay')));
      expect(overlay.right, target.right);
    });

    testWidgets('MyGlobalAnchor opens towards the reading end in RTL', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _rtl(
          MyPortal(
            visible: true,
            anchor: const MyGlobalAnchor(Offset(200, 200)),
            portalBuilder: (_) =>
                const SizedBox(key: Key('overlay'), width: 60, height: 30),
            child: const SizedBox.shrink(),
          ),
        ),
        size: _surface,
      );
      await tester.pump();
      final overlay = tester.getRect(find.byKey(const Key('overlay')));
      expect(overlay.topRight, const Offset(200, 200));
    });
  });

  group('RTL: animations', () {
    testWidgets('MyAnimatedFadeSlide slides in from the left in RTL', (
      tester,
    ) async {
      Future<double> startOffset(Widget Function(Widget) wrap) async {
        await pumpApp(
          tester,
          wrap(
            const Center(
              child: MyAnimatedFadeSlide(
                initialSlideOffset: Offset(1, 0),
                child: SizedBox(key: Key('slide'), width: 100, height: 20),
              ),
            ),
          ),
          size: _surface,
        );
        final early = tester.getTopLeft(find.byKey(const Key('slide'))).dx;
        await tester.pumpAndSettle();
        final settled = tester.getTopLeft(find.byKey(const Key('slide'))).dx;
        await disposeApp(tester);
        return early - settled;
      }

      expect(await startOffset((w) => w), greaterThan(0));
      expect(await startOffset(_rtl), lessThan(0));
    });

    testWidgets('MyPageRouteAnimation.Slide enters from the left in RTL', (
      tester,
    ) async {
      // The route is built below the Navigator, so the whole app is RTL.
      setSurface(tester, _surface);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, navigator) => _rtl(navigator!),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MyPageRoute.build<void>(
                  const Text('next page'),
                  MyPageRouteAnimation.Slide,
                  const Duration(milliseconds: 400),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final x = tester.getTopLeft(find.text('next page')).dx;
      expect(x, lessThan(0));
      await tester.pumpAndSettle();
    });

    testWidgets('MyAnimatedFadeScale resolves a directional alignment', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _rtl(
          const MyAnimatedFadeScale(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(width: 20, height: 20),
          ),
        ),
      );
      final scale = tester.widget<ScaleTransition>(
        find.byType(ScaleTransition).first,
      );
      expect(scale.alignment, Alignment.centerRight);
      await tester.pumpAndSettle();
    });
  });

  group('RTL: lists', () {
    testWidgets('MyMarqueeWidget follows the ambient direction', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _rtl(
          const SizedBox(
            width: 200,
            child: MyMarqueeWidget(
              child: SizedBox(key: Key('content'), width: 600, height: 20),
            ),
          ),
        ),
        size: _surface,
      );
      final viewport = tester.getRect(find.byType(SingleChildScrollView));
      final content = tester.getRect(find.byKey(const Key('content')));
      // The content starts at the reading start: its right edge is visible.
      expect(content.right, viewport.right);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('MyTimerPageIndicator progress fills from the right in RTL', (
      tester,
    ) async {
      await pumpApp(
        tester,
        _rtl(
          const Center(
            child: MyTimerPageIndicator(totalLength: 3, curve: Curves.linear),
          ),
        ),
        size: _surface,
      );
      await tester.pump(const Duration(seconds: 1));
      final align = find.byWidgetPredicate(
        (w) => w is Align && w.alignment == AlignmentDirectional.centerStart,
      );
      expect(align, findsOneWidget);
      final bar = tester.getRect(align);
      final progress = tester.getRect(
        find.descendant(of: align, matching: find.byType(Container)).first,
      );
      expect(progress.width, lessThan(bar.width));
      expect(progress.right, moreOrLessEquals(bar.right));
      await disposeApp(tester);
    });

    testWidgets('MyStoryboard: the left half advances in RTL', (tester) async {
      MyStoryBuilder story(String label) =>
          (BuildContext context, AnimationController c, double h) =>
              Center(child: Text(label));
      await pumpApp(
        tester,
        _rtl(
          MyStoryboard(
            autoPlay: false,
            stories: [story('one'), story('two'), story('three')],
          ),
        ),
        size: _surface,
      );
      await tester.tapAt(const Offset(50, 400));
      await tester.pump();
      expect(find.text('two'), findsOneWidget);
      await tester.tapAt(const Offset(350, 400));
      await tester.pump();
      expect(find.text('one'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyStoryboard progress bars fill from the right in RTL', (
      tester,
    ) async {
      MyStoryBuilder story(String label) =>
          (BuildContext context, AnimationController c, double h) =>
              Center(child: Text(label));
      await pumpApp(
        tester,
        _rtl(
          MyStoryboard(
            storyDuration: const Duration(seconds: 2),
            stories: [story('one'), story('two')],
          ),
        ),
        size: _surface,
      );
      await tester.pump(const Duration(seconds: 1));
      final fill = find.byType(FractionallySizedBox).first;
      final bar = find
          .ancestor(of: fill, matching: find.byType(Container))
          .first;
      final fillRect = tester.getRect(fill);
      final barRect = tester.getRect(bar);
      expect(fillRect.width, lessThan(barRect.width));
      expect(fillRect.right, moreOrLessEquals(barRect.right));
      await disposeApp(tester);
    });
  });

  group('RTL: display', () {
    testWidgets('directional gradients paint in RTL', (tester) async {
      const gradient = LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
      );
      await pumpApp(
        tester,
        _rtl(
          const Column(
            children: [
              MyGradientWidget(gradient: gradient, child: Text('text')),
              MyGradientBorder(
                gradient: gradient,
                child: SizedBox(width: 40, height: 40),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
