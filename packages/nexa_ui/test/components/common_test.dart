import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';
import '../support/state_probe.dart';

const _target = SizedBox(width: 100, height: 60, child: Text('target'));

void main() {
  group('MyGestureDetector', () {
    testWidgets('taps, double taps and long presses reach callbacks', (
      tester,
    ) async {
      final events = <String>[];
      final hovers = <bool>[];
      await pumpApp(
        tester,
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MyGestureDetector(
                onHover: hovers.add,
                onTap: () => events.add('tap'),
                onTapDown: (_) => events.add('down'),
                onTapUp: (_) => events.add('up'),
                onSecondaryTap: () => events.add('secondary'),
                onSecondaryTapDown: (_) => events.add('secondaryDown'),
                onSecondaryTapUp: (_) => events.add('secondaryUp'),
                onLongPress: () => events.add('long'),
                onLongPressStart: (_) => events.add('longStart'),
                onLongPressEnd: (_) => events.add('longEnd'),
                onLongPressUp: () => events.add('longUp'),
                onLongPressDown: (_) => events.add('longDown'),
                onLongPressMoveUpdate: (_) => events.add('longMove'),
                child: const SizedBox(width: 100, height: 60, child: Text('a')),
              ),
              MyGestureDetector(
                onDoubleTap: () => events.add('double'),
                onDoubleTapDown: (_) => events.add('doubleDown'),
                onTapCancel: () => events.add('cancel'),
                onDoubleTapCancel: () => events.add('doubleCancel'),
                child: const SizedBox(width: 100, height: 60, child: Text('b')),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('a'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(events, containsAllInOrder(['down', 'up', 'tap']));
      // On a touch platform, tap down/up drive the hover callback.
      expect(hovers.first, isTrue);
      expect(hovers.last, isFalse);

      events.clear();
      await tester.tap(find.text('a'), buttons: kSecondaryButton);
      await tester.pump();
      expect(
        events,
        containsAll(['secondaryDown', 'secondaryUp', 'secondary']),
      );

      events.clear();
      final g = await tester.startGesture(tester.getCenter(find.text('a')));
      await tester.pump(const Duration(milliseconds: 600));
      await g.moveBy(const Offset(5, 0));
      await g.up();
      await tester.pump();
      expect(
        events,
        containsAll(['longDown', 'longStart', 'long', 'longMove', 'longEnd']),
      );
      expect(events, contains('longUp'));

      events.clear();
      await tester.tap(find.text('b'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('b'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(events, containsAll(['doubleDown', 'double']));
      await disposeApp(tester);
    });

    testWidgets('mouse hover uses a MouseRegion on desktop', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final hovers = <bool>[];
      await pumpApp(
        tester,
        Center(
          child: MyGestureDetector(
            onHover: hovers.add,
            hoverStrategies: const MyHoverStrategies().copyWith(
              hover: {MyHoverStrategy.onTapDown},
            ),
            onTap: () {},
            child: _target,
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('target')));
      await tester.pump();
      expect(hovers, [true]);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(hovers.first, isTrue);
      expect(hovers.last, isFalse);
      await disposeApp(tester);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('a detector without tap callbacks lets taps reach ancestors', (
      tester,
    ) async {
      var ancestorTaps = 0;
      var longPresses = 0;
      final hovers = <bool>[];
      await pumpApp(
        tester,
        Center(
          child: GestureDetector(
            onTap: () => ancestorTaps++,
            child: MyGestureDetector(
              onHover: hovers.add,
              onLongPress: () => longPresses++,
              child: _target,
            ),
          ),
        ),
      );
      await tester.tap(find.text('target'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(ancestorTaps, 1, reason: 'the inner detector must not win taps');

      await tester.longPress(find.text('target'));
      await tester.pump();
      expect(longPresses, 1);
      expect(ancestorTaps, 1);
      await disposeApp(tester);
    });

    testWidgets('secondary-only detector does not claim primary taps', (
      tester,
    ) async {
      var ancestorTaps = 0;
      var secondary = 0;
      await pumpApp(
        tester,
        Center(
          child: GestureDetector(
            onTap: () => ancestorTaps++,
            child: MyGestureDetector(
              onSecondaryTapDown: (_) => secondary++,
              child: _target,
            ),
          ),
        ),
      );
      await tester.tap(find.text('target'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('target'), buttons: kSecondaryButton);
      await tester.pump();
      expect(ancestorTaps, 1);
      expect(secondary, 1);
      await disposeApp(tester);
    });

    testWidgets('positions are local to a nested navigator overlay', (
      tester,
    ) async {
      TapDownDetails? details;
      await pumpApp(
        tester,
        Row(
          children: [
            const SizedBox(width: 150),
            Expanded(
              child: Navigator(
                onGenerateRoute: (_) => PageRouteBuilder<void>(
                  pageBuilder: (_, _, _) => Align(
                    alignment: Alignment.topLeft,
                    child: MyGestureDetector(
                      onTapDown: (d) => details = d,
                      child: _target,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      await tester.tapAt(const Offset(170, 30));
      await tester.pump(const Duration(milliseconds: 500));
      // `globalPosition` is documented to be overlay-local inside a nested
      // navigator; `localPosition` stays local to the detector.
      expect(details!.globalPosition, const Offset(20, 30));
      expect(details!.localPosition, const Offset(20, 30));
      await disposeApp(tester);
    });

    test('details copyWith keeps unspecified values', () {
      final down = TapDownDetails(
        globalPosition: const Offset(1, 2),
        localPosition: const Offset(3, 4),
        kind: PointerDeviceKind.touch,
      ).copyWith(globalPosition: const Offset(9, 9));
      expect(down.globalPosition, const Offset(9, 9));
      expect(down.localPosition, const Offset(3, 4));
      final up = TapUpDetails(
        kind: PointerDeviceKind.mouse,
        globalPosition: const Offset(1, 2),
      ).copyWith(localPosition: const Offset(5, 5));
      expect(up.localPosition, const Offset(5, 5));
      expect(up.kind, PointerDeviceKind.mouse);
    });
  });

  group('MyMouseArea', () {
    testWidgets('grouped areas enter and exit together', (tester) async {
      final events = <String>[];
      await pumpApp(
        tester,
        MyMouseAreaSurface(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MyMouseArea(
                groupId: 'g',
                cursor: SystemMouseCursors.click,
                debugLabel: 'one',
                onEnter: (_) => events.add('enter1'),
                onExit: (_) => events.add('exit1'),
                child: const SizedBox(width: 100, height: 50, child: Text('1')),
              ),
              MyMouseArea(
                groupId: 'g',
                onEnter: (_) => events.add('enter2'),
                onExit: (_) => events.add('exit2'),
                child: const SizedBox(width: 100, height: 50, child: Text('2')),
              ),
              const SizedBox(height: 100),
              MyMouseArea(
                behavior: HitTestBehavior.opaque,
                onEnter: (_) => events.add('enter3'),
                onExit: (_) => events.add('exit3'),
                child: const SizedBox(width: 100, height: 50, child: Text('3')),
              ),
              const MyMouseArea(
                enabled: false,
                child: SizedBox(width: 100, height: 50, child: Text('4')),
              ),
            ],
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(700, 500));
      await mouse.moveTo(tester.getCenter(find.text('1')));
      await tester.pump();
      expect(events, containsAll(['enter1', 'enter2']));

      // Moving inside the group does not exit it.
      events.clear();
      await mouse.moveTo(tester.getCenter(find.text('2')));
      await tester.pump();
      expect(events, isNot(contains('exit1')));

      await mouse.moveTo(tester.getCenter(find.text('3')));
      await tester.pump();
      expect(events, containsAll(['exit1', 'exit2', 'enter3']));
      await mouse.moveTo(tester.getCenter(find.text('4')));
      await tester.pump();
      expect(events, contains('exit3'));
      await disposeApp(tester);
    });

    testWidgets('registry lookup finds the surface', (tester) async {
      late BuildContext inner;
      await pumpApp(
        tester,
        MyMouseAreaSurface(
          child: Builder(
            builder: (context) {
              inner = context;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(MyMouseAreaRegistry.maybeOf(inner), isNotNull);
      expect(MyMouseAreaRegistry.of(inner), isNotNull);
      await disposeApp(tester);
    });
  });

  group('MyBorder / MyDecoration', () {
    test('equal values compare equal', () {
      const side = MyBorderSide(color: Color(0xFF000000), width: 1);
      expect(side, const MyBorderSide(color: Color(0xFF000000), width: 1));
      expect(
        side.hashCode,
        const MyBorderSide(color: Color(0xFF000000), width: 1).hashCode,
      );
      final a = MyBorder.all(width: 2, color: const Color(0xFFFF0000));
      final b = MyBorder.all(width: 2, color: const Color(0xFFFF0000));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(MyDecoration(border: a), MyDecoration(border: b));
      expect(
        const MyRoundedSuperellipseBorder(side: side),
        const MyRoundedSuperellipseBorder(side: side),
      );
    });

    test('merge, copyWith, lerp and conversions', () {
      final base = MyBorder.all(width: 1, color: const Color(0xFF000000));
      final merged = base.merge(
        const MyBorder(top: MyBorderSide(width: 3), offset: 2),
      );
      expect(merged.top!.width, 3);
      expect(merged.start!.width, 1);
      expect(merged.offset, 2);
      expect(base.merge(MyBorder.none), MyBorder.none);
      expect(base.merge(null), base);
      expect(base.hasBorder, isTrue);
      expect(const MyBorder().hasBorder, isFalse);
      expect(base.toBorder().top.width, 1);
      expect(const MyBorderSide(width: 0).toBorderSide(), BorderSide.none);
      expect(const MyBorderSide().merge(MyBorderSide.none), MyBorderSide.none);
      expect(base.toString(), contains('MyBorder'));
      expect(
        const MyBorderSide(width: 2).copyWith(color: const Color(0xFF00FF00)),
        const MyBorderSide(width: 2, color: Color(0xFF00FF00)),
      );

      const symmetric = MyBorder.symmetric(
        vertical: MyBorderSide(width: 1),
        horizontal: MyBorderSide(width: 2),
      );
      // Like Border.symmetric: vertical sides are start/end.
      expect(symmetric.start!.width, 1);
      expect(symmetric.top!.width, 2);

      final mid = MyBorder.lerp(
        MyBorder.all(width: 0),
        MyBorder.all(width: 4),
        0.5,
      )!;
      expect(mid.top!.width, 2);
      expect(MyBorderSide.lerp(null, null, 0.5), isNull);

      final rounded = const MyRoundedSuperellipseBorder(
        side: MyBorderSide(width: 1),
      ).merge(const MyRoundedSuperellipseBorder(side: MyBorderSide(width: 2)));
      expect((rounded as MyRoundedSuperellipseBorder).side!.width, 2);
      expect(rounded.toBorder(), isA<RoundedSuperellipseBorder>());
      expect(rounded.toString(), contains('MyRoundedSuperellipseBorder'));

      final decoration = MyDecoration(
        border: base,
        labelStyle: const TextStyle(fontSize: 10),
        color: const Color(0xFF000000),
      );
      final other = decoration.merge(
        const MyDecoration(
          labelStyle: TextStyle(fontSize: 20),
          color: Color(0xFFFFFFFF),
          hasError: true,
        ),
      );
      expect(other.labelStyle!.fontSize, 20);
      expect(other.hasError, isTrue);
      expect(decoration.merge(MyDecoration.none), MyDecoration.none);
      expect(
        decoration.copyWith(shape: BoxShape.circle).shape,
        BoxShape.circle,
      );
      final lerped = MyDecoration.lerp(decoration, other, 0.5)!;
      expect(lerped.labelStyle!.fontSize, 15);
      expect(MyDecoration.lerp(null, null, 0.5), isNull);
      expect(decoration.hashCode, isNot(other.hashCode));
    });
  });

  group('MyDecorator', () {
    testWidgets('paints primary and focused secondary borders', (tester) async {
      Widget build({bool focused = false, bool error = false}) => Column(
        children: [
          MyDecorator(
            focused: focused,
            radius: BorderRadius.circular(4),
            decoration: MyDecoration(
              hasError: error,
              disableSecondaryBorder: false,
              border: MyBorder.all(width: 1, color: const Color(0xFF000000)),
              errorBorder: MyBorder.all(
                width: 1,
                color: const Color(0xFFFF0000),
              ),
              secondaryErrorBorder: MyBorder.all(
                width: 2,
                color: const Color(0xFFFF0000),
                offset: 2,
              ),
            ),
            child: const SizedBox(width: 50, height: 20, child: Text('d1')),
          ),
          const MyDecorator(
            decoration: MyDecoration(
              shape: BoxShape.circle,
              border: MyRoundedSuperellipseBorder(side: MyBorderSide(width: 1)),
            ),
            child: SizedBox(width: 20, height: 20),
          ),
        ],
      );
      await pumpApp(tester, build());
      expect(find.text('d1'), findsOneWidget);
      await tester.pumpWidget(buildTestApp(build(focused: true)));
      expect(
        find.descendant(
          of: find.byType(MyDecorator).first,
          matching: find.byType(CustomPaint),
        ),
        findsWidgets,
      );
      await tester.pumpWidget(buildTestApp(build(error: true)));
      await tester.pump();
      await disposeApp(tester);
    });
  });

  group('MyDisabled', () {
    testWidgets('disabled child ignores taps and is greyed out', (
      tester,
    ) async {
      var taps = 0;
      Widget build(bool disabled) => Center(
        child: MyDisabled(
          disabled: disabled,
          showForbiddenCursor: true,
          child: TextButton(onPressed: () => taps++, child: const Text('go')),
        ),
      );
      await pumpApp(tester, build(true));
      expect(find.byType(ColorFiltered), findsOneWidget);
      await tester.tap(find.text('go'), warnIfMissed: false);
      expect(taps, 0);
      await tester.pumpWidget(buildTestApp(build(false)));
      expect(find.byType(ColorFiltered), findsNothing);
      await tester.tap(find.text('go'));
      expect(taps, 1);
      await disposeApp(tester);
    });
  });

  group('MyProvider', () {
    testWidgets('read/watch return the provided data', (tester) async {
      late BuildContext inner;
      var builds = 0;
      Widget build(int value) => MyProvider<int>(
        data: value,
        notifyUpdate: (old) => old.data != value,
        child: Builder(
          builder: (context) {
            inner = context;
            builds++;
            return Text('v ${context.watchMy<int>()}');
          },
        ),
      );
      await pumpApp(tester, build(1));
      expect(find.text('v 1'), findsOneWidget);
      expect(inner.readMy<int>(), 1);
      expect(inner.maybeRead<String>(), isNull);
      expect(inner.maybeWatch<int>(), 1);
      expect(() => inner.readMy<String>(), throwsFlutterError);
      await tester.pumpWidget(buildTestApp(build(2)));
      expect(find.text('v 2'), findsOneWidget);
      expect(builds, greaterThan(1));
      await disposeApp(tester);
    });
  });

  group('MyDecorator state', () {
    testWidgets('keeps child state and size when the focus ring toggles', (
      tester,
    ) async {
      final focused = ValueNotifier(false);
      addTearDown(focused.dispose);
      await pumpApp(
        tester,
        Center(
          child: ValueListenableBuilder<bool>(
            valueListenable: focused,
            builder: (context, value, _) =>
                MyDecorator(focused: value, child: const StateProbe()),
          ),
        ),
      );
      tester.state<StateProbeState>(find.byType(StateProbe)).increment();
      await tester.pump();
      final sizeBefore = tester.getSize(find.byType(MyDecorator));

      focused.value = true;
      await tester.pump();
      expect(find.text('count: 1'), findsOneWidget);
      expect(tester.getSize(find.byType(MyDecorator)), sizeBefore);
      expect(
        find.descendant(
          of: find.byType(MyDecorator),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.foregroundPainter != null,
          ),
        ),
        findsOneWidget,
      );

      focused.value = false;
      await tester.pump();
      expect(find.text('count: 1'), findsOneWidget);
      await disposeApp(tester);
    });
  });
}
