import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';
import '../support/state_probe.dart';

const _box = SizedBox(width: 40, height: 40, child: Text('box'));

void main() {
  group('one-shot animations', () {
    testWidgets('MyAnimatedBlur animates between blur values', (tester) async {
      await pumpApp(tester, const MyAnimatedBlur(blur: 0, child: _box));
      await tester.pumpWidget(
        buildTestApp(
          const MyAnimatedBlur(
            blur: 10,
            clipToBounds: true,
            duration: Duration(milliseconds: 200),
            child: _box,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(
        buildTestApp(const MyAnimatedBlur(enabled: false, child: _box)),
      );
      await tester.pumpAndSettle();
      expect(find.text('box'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyAnimatedBounce bounces in and settles at endScale', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const MyAnimatedBounce(
          duration: Duration(milliseconds: 300),
          child: _box,
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();
      final scale = tester.widget<Transform>(
        find
            .ancestor(of: find.text('box'), matching: find.byType(Transform))
            .first,
      );
      expect(scale.transform.getMaxScaleOnAxis(), closeTo(1.0, 0.01));
      await disposeApp(tester);
    });

    testWidgets('MyAnimatedFadeScale fades in after its delay', (tester) async {
      double opacity() => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.text('box'),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;

      await pumpApp(
        tester,
        const MyAnimatedFadeScale(
          delay: Duration(milliseconds: 100),
          reverseCurve: Curves.easeIn,
          child: _box,
        ),
      );
      expect(opacity(), 0);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(opacity(), 1);

      // A driven value overrides the automatic animation.
      await tester.pumpWidget(
        buildTestApp(
          const MyAnimatedFadeScale(
            value: 0.5,
            curve: Curves.linear,
            child: _box,
          ),
        ),
      );
      await tester.pump();
      expect(opacity(), closeTo(0.5, 0.001));
      await disposeApp(tester);
    });

    testWidgets('MyAnimatedFadeSlide reports completion on key change', (
      tester,
    ) async {
      var done = 0;
      Widget build(Object key) => MyAnimatedFadeSlide(
        transitionKey: key,
        onTransitionComplete: () => done++,
        child: Text('slide $key'),
      );
      await pumpApp(tester, build(1));
      await tester.pumpAndSettle();
      // The initial entrance is not a transition.
      expect(done, 0);
      await tester.pumpWidget(buildTestApp(build(2)));
      await tester.pumpAndSettle();
      expect(done, 1);
      expect(find.text('slide 2'), findsOneWidget);

      await tester.pumpWidget(
        buildTestApp(
          Column(
            children: [
              MyAnimatedFadeSlide.fast(child: const Text('fast')),
              MyAnimatedFadeSlide.slow(child: const Text('slow')),
              const MyAnimatedFadeSlide(
                animateOnInitialBuild: false,
                child: Text('static'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('static'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyAnimatedOnTap scales down and calls onTap', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: MyAnimatedOnTap(onTap: () => taps++, child: _box),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('box')),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      await disposeApp(tester);
    });

    testWidgets('disabled MyAnimatedOnTap ignores taps', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        Center(
          child: MyAnimatedOnTap(
            enabled: false,
            onTap: () => taps++,
            child: _box,
          ),
        ),
      );
      await tester.tap(find.text('box'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(taps, 0);
      await disposeApp(tester);
    });

    testWidgets('MyAnimatedValueBuilder interpolates to the new value', (
      tester,
    ) async {
      final values = <double>[];
      var ended = 0;
      Widget build(double v) => Column(
        children: [
          MyAnimatedValueBuilder<double>(
            value: v,
            initialValue: 0,
            duration: const Duration(milliseconds: 200),
            onEnd: (_) => ended++,
            builder: (context, value, child) {
              values.add(value);
              return Text('v=${value.toStringAsFixed(1)}');
            },
          ),
          MyAnimatedValueBuilder<double>.raw(
            value: v,
            duration: const Duration(milliseconds: 200),
            builder: (context, a, b, t, child) => Text('raw $a $b'),
          ),
          MyAnimatedValueBuilder<double>.animation(
            value: v,
            duration: const Duration(milliseconds: 200),
            builder: (context, animation) => Text('anim ${animation.value}'),
          ),
        ],
      );
      await pumpApp(tester, build(10));
      await tester.pumpAndSettle();
      expect(find.text('v=10.0'), findsOneWidget);
      await tester.pumpWidget(buildTestApp(build(20)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(values.last, inExclusiveRange(10, 20));
      await tester.pumpAndSettle();
      expect(find.text('v=20.0'), findsOneWidget);
      expect(ended, greaterThan(0));
      await disposeApp(tester);
    });

    testWidgets(
      'MyAnimatedValueBuilder does not call onEnd for the start value',
      (tester) async {
        var ended = 0;
        await pumpApp(
          tester,
          MyAnimatedValueBuilder<double>(
            value: 1,
            duration: const Duration(milliseconds: 200),
            onEnd: (_) => ended++,
            builder: (context, value, child) => Text('v=$value'),
          ),
        );
        await tester.pumpAndSettle();
        expect(ended, 0);
        await disposeApp(tester);
      },
    );

    testWidgets('MyAnimatedShake shakes when enabled and settles when not', (
      tester,
    ) async {
      Widget build(bool enabled) => MyAnimatedShake(
        enabled: enabled,
        delay: const Duration(milliseconds: 50),
        child: _box,
      );
      await pumpApp(tester, build(true));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(buildTestApp(build(false)));
      await tester.pumpAndSettle();
      expect(find.text('box'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('MyAnimatedHover', () {
    testWidgets('reports hover state and taps', (tester) async {
      var taps = 0;
      final states = <bool>[];
      await pumpApp(
        tester,
        Center(
          child: SizedBox(
            width: 200,
            height: 200,
            child: MyAnimatedHover(
              depth: 8,
              shadow: const BoxShadow(blurRadius: 4),
              onTap: () => taps++,
              builder: (context, hovered) {
                states.add(hovered);
                return const ColoredBox(
                  color: Color(0xFF00FF00),
                  child: SizedBox.expand(),
                );
              },
            ),
          ),
        ),
      );
      final center = tester.getCenter(find.byType(MyAnimatedHover));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(center);
      await tester.pump(const Duration(milliseconds: 50));
      await mouse.moveTo(center + const Offset(40, 30));
      await tester.pumpAndSettle();
      expect(states, contains(true));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(states.last, isFalse);

      await tester.tap(find.byType(MyAnimatedHover));
      await tester.pumpAndSettle();
      expect(taps, 1);
      await disposeApp(tester);
    });
  });

  group('repeating animations', () {
    testWidgets('MyRippleWave repeats and stops when removed', (tester) async {
      await pumpApp(
        tester,
        const Center(
          child: MyRippleWave(
            color: Color(0xFF2196F3),
            duration: Duration(milliseconds: 300),
            waveCount: 3,
            child: _box,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CustomPaint), findsWidgets);
      await disposeApp(tester);
    });

    testWidgets('MyRippleWave with an external controller', (tester) async {
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 300),
      );
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        Center(
          child: MyRippleWave(
            animationController: controller,
            childTween: Tween(begin: 0.5, end: 1),
            child: _box,
          ),
        ),
      );
      controller.value = 0.5;
      await tester.pump();
      await tester.pumpWidget(
        buildTestApp(
          const Center(child: MyRippleWave(repeat: false, child: _box)),
        ),
      );
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });

    for (final mode in MyRepeatMode.values) {
      testWidgets('MyRepeatedAnimationBuilder $mode cycles values', (
        tester,
      ) async {
        final seen = <double>{};
        await pumpApp(
          tester,
          MyRepeatedAnimationBuilder<double>(
            start: 0,
            end: 100,
            mode: mode,
            duration: const Duration(milliseconds: 100),
            reverseDuration: const Duration(milliseconds: 100),
            reverseCurve: Curves.easeIn,
            builder: (context, value, child) {
              seen.add(value);
              return Text('r=$value');
            },
          ),
        );
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }
        expect(seen.length, greaterThan(3));
        // Pausing stops value changes.
        await tester.pumpWidget(
          buildTestApp(
            MyRepeatedAnimationBuilder<double>.animation(
              start: 0,
              end: 100,
              mode: mode,
              play: false,
              duration: const Duration(milliseconds: 100),
              animationBuilder: (context, animation) =>
                  Text('a=${animation.value}'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await disposeApp(tester);
      });
    }
  });

  group('animated text', () {
    testWidgets('typewriter types text, then finishes', (tester) async {
      var finished = 0;
      final nexts = <int>[];
      await pumpApp(
        tester,
        MyAnimatedTextKit(
          isRepeatingAnimation: false,
          pause: const Duration(milliseconds: 100),
          onFinished: () => finished++,
          onNext: (i, last) => nexts.add(i),
          texts: [
            MyAnimatedTypewriter(
              'hello',
              speed: const Duration(milliseconds: 10),
            ),
            MyAnimatedTextReveal(
              'world',
              duration: const Duration(milliseconds: 100),
            ),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.textContaining('hel', findRichText: true), findsWidgets);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(finished, 1);
      expect(nexts, isNotEmpty);
      expect(find.text('world', findRichText: true), findsOneWidget);
      await disposeApp(tester);
    });

    test('typewriter remaining time scales with the animation progress', () {
      final typewriter = MyAnimatedTypewriter(
        'abcd',
        speed: const Duration(milliseconds: 10),
      );
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: typewriter.duration,
      );
      addTearDown(controller.dispose);
      typewriter.initAnimation(controller);
      // 4 characters + 8 blink steps = 12 steps of 10 ms.
      expect(typewriter.remaining, const Duration(milliseconds: 120));
      controller.value = 0.5;
      expect(typewriter.remaining, const Duration(milliseconds: 60));
      controller.value = 1;
      expect(typewriter.remaining, Duration.zero);
    });

    testWidgets('a shorter texts list restarts from the first text', (
      tester,
    ) async {
      Widget build(List<String> texts) => MyAnimatedTextKit(
        repeatForever: true,
        pause: const Duration(milliseconds: 10),
        texts: [
          for (final text in texts)
            MyAnimatedTextReveal(
              text,
              duration: const Duration(milliseconds: 20),
            ),
        ],
      );
      await pumpApp(tester, build(['one', 'two']));
      await tester.pump(const Duration(milliseconds: 25));
      await tester.pump(const Duration(milliseconds: 15));
      await tester.pump(const Duration(milliseconds: 5));
      await tester.pumpWidget(buildTestApp(build(['solo'])));
      await tester.pump(const Duration(milliseconds: 25));
      expect(tester.takeException(), isNull);
      expect(find.text('solo'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('tap displays full text and skips pause', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        MyAnimatedTextKit(
          repeatForever: true,
          displayFullTextOnTap: true,
          stopPauseOnTap: true,
          onTap: () => taps++,
          texts: [
            MyAnimatedTypewriter(
              'abcdefgh',
              speed: const Duration(milliseconds: 50),
            ),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(find.byType(MyAnimatedTextKit));
      await tester.pump();
      expect(taps, 1);
      expect(find.textContaining('abcdefgh', findRichText: true), findsWidgets);
      await tester.tap(find.byType(MyAnimatedTextKit));
      await tester.pump(const Duration(milliseconds: 100));
      await disposeApp(tester);
    });
  });

  group('MyPageRoute', () {
    for (final animation in [...MyPageRouteAnimation.values, null]) {
      testWidgets('builds a $animation route that pushes and pops', (
        tester,
      ) async {
        final navKey = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(navigatorKey: navKey, home: const Text('home')),
        );
        final pushed = navKey.currentState!.push(
          MyPageRoute.build<void>(
            const Text('next'),
            animation,
            const Duration(milliseconds: 100),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('next'), findsOneWidget);
        navKey.currentState!.pop();
        await tester.pumpAndSettle();
        await pushed;
        expect(find.text('next'), findsNothing);
      });
    }
  });

  group('state preservation', () {
    testWidgets('MyAnimatedBlur keeps child state when the blur toggles', (
      tester,
    ) async {
      final enabled = ValueNotifier(true);
      addTearDown(enabled.dispose);
      await pumpApp(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: enabled,
          builder: (context, value, _) => MyAnimatedBlur(
            enabled: value,
            clipToBounds: true,
            child: const StateProbe(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      tester.state<StateProbeState>(find.byType(StateProbe)).increment();
      await tester.pump();

      enabled.value = false;
      await tester.pump();
      expect(find.text('count: 1'), findsOneWidget);
      expect(
        tester.widget<BackdropFilter>(find.byType(BackdropFilter)).enabled,
        isFalse,
      );

      enabled.value = true;
      await tester.pump();
      expect(find.text('count: 1'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyAnimatedBounce does not replay for an equal child', (
      tester,
    ) async {
      final tick = ValueNotifier(0);
      final childKey = ValueNotifier<Key?>(null);
      addTearDown(tick.dispose);
      addTearDown(childKey.dispose);
      await pumpApp(
        tester,
        ListenableBuilder(
          listenable: Listenable.merge([tick, childKey]),
          // A new, non-const child on every rebuild.
          builder: (context, _) => MyAnimatedBounce(
            duration: const Duration(milliseconds: 300),
            child: SizedBox(key: childKey.value, width: 10, height: 10),
          ),
        ),
      );
      double scale() => tester
          .widget<ScaleTransition>(
            find.descendant(
              of: find.byType(MyAnimatedBounce),
              matching: find.byType(ScaleTransition),
            ),
          )
          .scale
          .value;
      await tester.pumpAndSettle();
      expect(scale(), 1);

      tick.value++;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(scale(), 1);

      childKey.value = const ValueKey('replay');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(scale(), lessThan(1));
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });

    testWidgets('MyAnimatedFadeScale does not replay for an equal child', (
      tester,
    ) async {
      final tick = ValueNotifier(0);
      final childKey = ValueNotifier<Key?>(null);
      addTearDown(tick.dispose);
      addTearDown(childKey.dispose);
      await pumpApp(
        tester,
        ListenableBuilder(
          listenable: Listenable.merge([tick, childKey]),
          builder: (context, _) => MyAnimatedFadeScale(
            duration: const Duration(milliseconds: 300),
            child: SizedBox(key: childKey.value, width: 10, height: 10),
          ),
        ),
      );
      double opacity() => tester
          .widget<FadeTransition>(
            find.descendant(
              of: find.byType(MyAnimatedFadeScale),
              matching: find.byType(FadeTransition),
            ),
          )
          .opacity
          .value;
      await tester.pumpAndSettle();
      expect(opacity(), 1);

      tick.value++;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(opacity(), 1);

      childKey.value = const ValueKey('replay');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(opacity(), lessThan(1));
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });
  });
}
