import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Widget _page(BuildContext context, int index) => ColoredBox(
  color: Colors.blue,
  child: Center(child: Text('Page $index')),
);

Widget _box(Widget child) =>
    Center(child: SizedBox(width: 400, height: 200, child: child));

MySwiper _autoplaySwiper(List<int> indexes) => MySwiper(
  itemCount: 3,
  autoplay: true,
  autoplayDelay: 1000,
  onIndexChanged: indexes.add,
  itemBuilder: _page,
);

/// Wraps [child] in a [MediaQuery] changed by [update].
Widget _withMediaQuery(
  MediaQueryData Function(MediaQueryData data) update,
  Widget child,
) => Builder(
  builder: (context) =>
      MediaQuery(data: update(MediaQuery.of(context)), child: child),
);

/// Waits for two autoplay delays.
Future<void> _waitTwoDelays(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 1000));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 1000));
  await tester.pumpAndSettle();
}

void main() {
  group('autoplay visibility', () {
    testWidgets('a disabled TickerMode pauses autoplay until it is enabled', (
      tester,
    ) async {
      final indexes = <int>[];
      final enabled = ValueNotifier<bool>(false);
      addTearDown(enabled.dispose);
      await pumpApp(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: enabled,
          builder: (context, value, child) =>
              TickerMode(enabled: value, child: child!),
          child: _box(_autoplaySwiper(indexes)),
        ),
      );
      await _waitTwoDelays(tester);
      expect(indexes, isEmpty);

      enabled.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();
      expect(indexes, [1]);

      enabled.value = false;
      await tester.pump();
      await _waitTwoDelays(tester);
      expect(indexes, [1]);
      await disposeApp(tester);
    });

    testWidgets('autoplay stops when the app pauses and restarts on resume', (
      tester,
    ) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      final indexes = <int>[];
      await pumpApp(tester, _box(_autoplaySwiper(indexes)));
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();
      expect(indexes, [1]);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await _waitTwoDelays(tester);
      expect(indexes, [1]);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();
      expect(indexes, [1, 2]);
      await disposeApp(tester);
    });

    testWidgets('an inactive app does not autoplay', (tester) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      final indexes = <int>[];
      await pumpApp(tester, _box(_autoplaySwiper(indexes)));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await _waitTwoDelays(tester);
      expect(indexes, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('a stopped autoplay does not restart on resume', (
      tester,
    ) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      final controller = MySwiperController();
      addTearDown(controller.dispose);
      final indexes = <int>[];
      await pumpApp(
        tester,
        _box(
          MySwiper(
            itemCount: 3,
            autoplay: true,
            autoplayDelay: 1000,
            controller: controller,
            onIndexChanged: indexes.add,
            itemBuilder: _page,
          ),
        ),
      );
      controller.stopAutoplay();
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _waitTwoDelays(tester);
      expect(indexes, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('disableAnimations turns autoplay off', (tester) async {
      final indexes = <int>[];
      await pumpApp(
        tester,
        _withMediaQuery(
          (data) => data.copyWith(disableAnimations: true),
          _box(_autoplaySwiper(indexes)),
        ),
      );
      await _waitTwoDelays(tester);
      expect(indexes, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('accessibleNavigation turns autoplay off', (tester) async {
      final indexes = <int>[];
      await pumpApp(
        tester,
        _withMediaQuery(
          (data) => data.copyWith(accessibleNavigation: true),
          _box(_autoplaySwiper(indexes)),
        ),
      );
      await _waitTwoDelays(tester);
      expect(indexes, isEmpty);
      await disposeApp(tester);
    });

    testWidgets('startAutoplay waits while the TickerMode is disabled', (
      tester,
    ) async {
      final controller = MySwiperController();
      addTearDown(controller.dispose);
      final indexes = <int>[];
      await pumpApp(
        tester,
        TickerMode(
          enabled: false,
          child: _box(
            MySwiper(
              itemCount: 3,
              autoplayDelay: 1000,
              controller: controller,
              onIndexChanged: indexes.add,
              itemBuilder: _page,
            ),
          ),
        ),
      );
      controller.startAutoplay();
      await _waitTwoDelays(tester);
      expect(indexes, isEmpty);
      await disposeApp(tester);
    });
  });

  group('disableAnimations', () {
    for (final layout in [MySwiperLayout.defaultLayout, MySwiperLayout.stack]) {
      testWidgets('controller moves jump in the ${layout.name} layout', (
        tester,
      ) async {
        final controller = MySwiperController();
        addTearDown(controller.dispose);
        final indexes = <int>[];
        await pumpApp(
          tester,
          _withMediaQuery(
            (data) => data.copyWith(disableAnimations: true),
            _box(
              MySwiper(
                itemCount: 3,
                layout: layout,
                itemWidth: 300,
                itemHeight: 150,
                controller: controller,
                onIndexChanged: indexes.add,
                itemBuilder: _page,
              ),
            ),
          ),
        );
        // The stack layout measures itself after the first frame.
        await tester.pump();

        var done = false;
        unawaited(controller.next().then((_) => done = true));
        await tester.pump();
        expect(done, isTrue);
        expect(indexes, [1]);
        await disposeApp(tester);
      });
    }

    testWidgets('a changed index jumps', (tester) async {
      final index = ValueNotifier<int>(0);
      addTearDown(index.dispose);
      await pumpApp(
        tester,
        _withMediaQuery(
          (data) => data.copyWith(disableAnimations: true),
          _box(
            ValueListenableBuilder<int>(
              valueListenable: index,
              builder: (context, value, _) =>
                  MySwiper(itemCount: 3, index: value, itemBuilder: _page),
            ),
          ),
        ),
      );
      index.value = 2;
      // The jump happens after the frame that rebuilds the swiper.
      await tester.pump();
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      final box = tester.getRect(find.byType(MySwiper));
      final page = tester.getRect(find.text('Page 2'));
      expect(box.contains(page.center), isTrue);
      await disposeApp(tester);
    });
  });

  group('semantics', () {
    testWidgets('each slide is labelled with its position', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = MySwiperController();
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        _box(
          MySwiper(
            itemCount: 3,
            loop: false,
            controller: controller,
            itemBuilder: _page,
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp(r'^Slide 1 of 3')), findsOneWidget);

      unawaited(controller.move(1));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp(r'^Slide 2 of 3')), findsOneWidget);
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('slideSemanticsLabel overrides the label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        _box(
          MySwiper.list(
            list: const ['a', 'b'],
            loop: false,
            slideSemanticsLabel: (index, count) => 'Bild ${index + 1}/$count',
            builder: (context, String item, index) => Text(item),
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp(r'^Bild 1/2')), findsOneWidget);
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('arrow pagination buttons are labelled 48 by 48 buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final indexes = <int>[];
      await pumpApp(
        tester,
        _box(
          MySwiper(
            itemCount: 3,
            loop: false,
            onIndexChanged: indexes.add,
            pagination: const MySwiperPagination(
              builder: MySwiperArrowPagination(autoHideWhenAtBoundary: false),
            ),
            itemBuilder: _page,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Next')),
        isSemantics(
          label: 'Next',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Previous')),
        isSemantics(
          label: 'Previous',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      // The circles keep their size, and a tap just outside one still counts.
      final circle = find.byType(CircleAvatar).last;
      expect(tester.getSize(circle), const Size(20, 20));
      await tester.tapAt(tester.getCenter(circle) + const Offset(18, 0));
      await tester.pumpAndSettle();
      expect(indexes, [1]);
      handle.dispose();
      await disposeApp(tester);
    });

    testWidgets('MySwiperControl arrows are labelled 48 by 48 buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        _box(
          MySwiper(
            itemCount: 3,
            loop: false,
            control: const MySwiperControl(size: 20, padding: EdgeInsets.zero),
            itemBuilder: _page,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Next')),
        isSemantics(
          label: 'Next',
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Previous')),
        isSemantics(label: 'Previous', isButton: true, isEnabled: false),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      expect(tester.getSize(find.byIcon(Icons.arrow_forward_ios)).width, 20);
      handle.dispose();
      await disposeApp(tester);
    });
  });

  testWidgets('MySwiperControl defaults to the color scheme colors', (
    tester,
  ) async {
    await pumpApp(
      tester,
      _box(
        MySwiper(
          itemCount: 3,
          loop: false,
          control: const MySwiperControl(),
          itemBuilder: _page,
        ),
      ),
    );
    final colors = MyColorScheme.fromName('blue');
    expect(
      tester.widget<Icon>(find.byIcon(Icons.arrow_forward_ios)).color,
      colors.primary,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.arrow_back_ios)).color,
      colors.mutedForeground,
    );
    await disposeApp(tester);
  });
}
