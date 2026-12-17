import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';
import '../support/state_probe.dart';

void main() {
  group('widget extensions', () {
    testWidgets('wrap the widget in the expected parents', (tester) async {
      var taps = 0;
      var doubleTaps = 0;
      const box = SizedBox(width: 20, height: 20);
      await pumpApp(
        tester,
        SingleChildScrollView(
          child: Column(
            children: [
              box.repaintBoundary,
              box.mouseRegion,
              box.center(),
              box.center(enabled: false),
              Row(children: [box.expanded(), box.flexible()]),
              Row(children: [box.expanded(enabled: false)]),
              box.padding(all: 4, start: 8, vertical: 2),
              box.colored(color: const Color(0xFFFF0000)),
              box.opacity(opacity: 0.5),
              box.opacity(opacity: 0.5, enabled: false),
              box.align(align: Alignment.topLeft),
              box.rotate(angle: 0.1),
              box.scale(scale: 2),
              box.translate(offset: const Offset(1, 1)),
              box.sizedBox(width: 30, height: 30),
              box.sizedBox(enabled: false),
              SizedBox(height: 40, child: box.fit(fit: BoxFit.contain)),
              ?box.showIfOrNull(true),
              box.showIfOrEmpty(false),
              box.disabled(),
              box.constrained(maxWidth: 100),
              const Text(
                'click',
              ).clickable(onTap: () => taps++, onDoubleTap: () => doubleTaps++),
              box.clickable(),
              box.blur(x: 1, y: 1),
              box.bgBlur(),
              box.gradient(
                const LinearGradient(
                  colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
                ),
              ),
              Icons.add.edit(size: 12),
              Text('u', style: const TextStyle().underlined()),
              Text('n', style: const TextStyle().underlined(enabled: false)),
            ],
          ),
        ),
      );
      expect(box.showIfOrNull(false), isNull);
      expect(box.preferredSize.preferredSize.height, kToolbarHeight);
      expect(box.sliverToBoxAdapter, isA<SliverToBoxAdapter>());
      expect(box.sliverFillViewPort, isA<SliverFillViewport>());
      expect(box.sliverFillRemaining, isA<SliverFillRemaining>());
      expect(find.byType(Opacity), findsWidgets);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);

      await tester.tap(find.text('click'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('click'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(doubleTaps, 1);
      await tester.tap(find.text('click'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(taps, 1);
      await disposeApp(tester);
    });

    test('EdgeInsets.except overrides only the given sides', () {
      const base = EdgeInsets.all(10);
      expect(base.except(left: 1), const EdgeInsets.fromLTRB(1, 10, 10, 10));
      expect(
        base.except(vertical: 2, horizontal: 3),
        const EdgeInsets.fromLTRB(3, 2, 3, 2),
      );
    });
  });

  group('context extensions', () {
    testWidgets('size, media query and breakpoint helpers', (tester) async {
      late BuildContext ctx;
      await pumpApp(
        tester,
        MyBreakpointProvider(
          child: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
        size: const Size(700, 1000),
      );
      expect(ctx.screenWidth, 700);
      expect(ctx.screenHeight, 1000);
      // BuildContext.size (the render box size) shadows the extension's
      // getter, so it must be called explicitly.
      expect(MyContextSizeExtension(ctx).screenSize, const Size(700, 1000));
      expect(ctx.pw(10), 70);
      expect(ctx.ph(10), 100);
      expect(ctx.isPortrait, isTrue);
      expect(ctx.isLandscape, isFalse);
      expect(ctx.isKeyboardShowing, isFalse);
      expect(ctx.pixelRatio, 1);
      expect(ctx.appBarHeight, kToolbarHeight);
      expect(ctx.safePadding, EdgeInsets.zero);
      expect(ctx.viewPadding, EdgeInsets.zero);
      expect(ctx.mediaQuery, isA<MediaQueryData>());
      expect(ctx.textScaler.scale(1), 1);
      expect(ctx.navigator, isA<NavigatorState>());
      expect(ctx.isMedium, isTrue);
      expect(ctx.isCompact, isFalse);
      expect(ctx.isExpanded, isFalse);
      expect(ctx.isLarge, isFalse);
      expect(ctx.isExtraLarge, isFalse);
      expect(ctx.responsiveValue(compact: 1, medium: 2), 2);
      var called = '';
      ctx.responsiveCallback(
        compact: () => called = 'c',
        medium: () => called = 'm',
      );
      expect(called, 'm');
      await disposeApp(tester);
    });

    testWidgets('focus, form and scaffold helpers', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final scaffoldKey = GlobalKey<ScaffoldState>();
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            key: scaffoldKey,
            drawer: const Drawer(child: Text('drawer')),
            endDrawer: const Drawer(child: Text('end drawer')),
            body: Form(
              child: Builder(
                builder: (context) {
                  ctx = context;
                  return TextField(focusNode: focusNode);
                },
              ),
            ),
          ),
        ),
      );
      expect(ctx.formState, isNotNull);
      expect(ctx.scaffoldState, isNotNull);
      expect(ctx.overlayState, isNotNull);

      ctx.requestFocus(focusNode);
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      expect(ctx.hasFocus, isTrue);
      ctx.unFocus(focusNode);
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
      ctx.requestFocus(focusNode);
      await tester.pump();
      ctx.hideKeyboard();
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);

      ctx.openDrawer();
      await tester.pumpAndSettle();
      expect(find.text('drawer'), findsOneWidget);
      ctx.closeDrawer();
      await tester.pumpAndSettle();
      ctx.openEndDrawer();
      await tester.pumpAndSettle();
      expect(find.text('end drawer'), findsOneWidget);
      ctx.closeEndDrawer();
      await tester.pumpAndSettle();
      expect(find.text('end drawer'), findsNothing);
    });

    testWidgets('scaffold messenger helpers show and hide', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      ctx.showSnackBar(const SnackBar(content: Text('snack')));
      await tester.pumpAndSettle();
      expect(find.text('snack'), findsOneWidget);
      ctx.hideCurrentSnackBar();
      await tester.pumpAndSettle();
      expect(find.text('snack'), findsNothing);
      ctx.showSnackBar(const SnackBar(content: Text('snack2')));
      await tester.pump();
      ctx.removeCurrentSnackBar();
      ctx.clearSnackBars();
      await tester.pumpAndSettle();

      ctx.showMaterialBanner(
        const MaterialBanner(content: Text('banner'), actions: [SizedBox()]),
      );
      await tester.pumpAndSettle();
      expect(find.text('banner'), findsOneWidget);
      ctx.hideCurrentMaterialBanner();
      await tester.pumpAndSettle();
      expect(find.text('banner'), findsNothing);
      ctx.showMaterialBanner(
        const MaterialBanner(content: Text('b2'), actions: [SizedBox()]),
      );
      await tester.pump();
      ctx.removeCurrentMaterialBanner();
      ctx.clearMaterialBanners();
      await tester.pumpAndSettle();
      expect(ctx.scaffoldMessenger, isNotNull);
    });
  });

  group('date and time extensions', () {
    final jan1 = DateTime(2024, 1, 1, 10, 30);
    final jan5 = DateTime(2024, 1, 5);
    final jan10 = DateTime(2024, 1, 10);

    test('DateTime conversions', () {
      expect(jan1.timeOfDay, const TimeOfDay(hour: 10, minute: 30));
      final range = jan5.toRange(jan1);
      expect(range.start, jan1);
      expect(range.end, jan5);
      expect(jan1.toRange(jan5).start, jan1);
      expect(
        jan1.copyTime(const TimeOfDay(hour: 8, minute: 0)),
        DateTime(2024, 1, 1, 8),
      );
      expect(jan1.copyTime(), DateTime(2024, 1, 1, 10, 30));
      expect(DateTime(2024, 1, 3).isWithinRange(range), isTrue);
      expect(null.isWithinRange(range), isFalse);
      // Round-trips through the locale's jm format (intl may use U+202F).
      expect(
        const TimeOfDay(hour: 10, minute: 30).timeToString().toTime(),
        const TimeOfDay(hour: 10, minute: 30),
      );
      expect(''.toTime(), isNull);
    });

    test('TimeOfDay helpers', () {
      const morning = TimeOfDay(hour: 9, minute: 15);
      const evening = TimeOfDay(hour: 18, minute: 0);
      expect(morning.isAm, isTrue);
      expect(evening.isPm, isTrue);
      expect(evening.isAfter(morning), isTrue);
      expect(morning.isBefore(evening), isTrue);
      expect(
        const TimeOfDay(hour: 12, minute: 0).isBetween(morning, evening),
        isTrue,
      );
      expect(morning.copyWith(minute: 0), const TimeOfDay(hour: 9, minute: 0));
      const TimeOfDay? none = null;
      expect(none.isNull, isTrue);
      expect(morning.isNotNull, isTrue);
      expect(none.toDateTime(), isNull);
      expect(none.timeToString(), isNull);
      expect(morning.toDateTime()!.hour, 9);
      expect(morning.timeToString()!.replaceAll('\u202f', ' '), '9:15 AM');
    });

    test('DateTimeRange helpers', () {
      final a = DateTimeRange(start: jan1, end: jan5);
      final b = DateTimeRange(start: DateTime(2024, 1, 3), end: jan10);
      final c = DateTimeRange(
        start: DateTime(2024, 2, 1),
        end: DateTime(2024, 2, 2),
      );
      expect(a.includes(DateTime(2024, 1, 2)), isTrue);
      expect(a.cross(b), isTrue);
      expect(a.cross(c), isFalse);
      expect(
        a.contains(
          DateTimeRange(start: DateTime(2024, 1, 2), end: DateTime(2024, 1, 3)),
        ),
        isTrue,
      );
      expect(a.equals(DateTimeRange(start: jan1, end: jan5)), isTrue);
      const DateTimeRange? none = null;
      expect(none.isNull, isTrue);
      expect(a.isNotNull, isTrue);
      expect(none.cross(a), isFalse);
      expect(a < b, isTrue);
      expect(a <= b, isTrue);
      expect(b > a, isTrue);
      expect(b >= a, isTrue);
      expect(MyDateRange.set(jan1, jan5), a);
      expect(a.setStart(DateTime(2024, 1, 2)).start, DateTime(2024, 1, 2));
      expect(a.setEnd(jan10).end, jan10);
      expect(
        a.setDuration(const Duration(days: 1)).end,
        DateTime(2024, 1, 2, 10, 30),
      );
      expect(a.union(b), DateTimeRange(start: jan1, end: jan10));
      expect(
        a.intersection(b),
        DateTimeRange(start: DateTime(2024, 1, 3), end: jan5),
      );
      expect(() => a.union(c), throwsRangeError);
      expect(() => a.intersection(c), throwsRangeError);
      expect(a.difference(a), isNull);
      expect(a.difference(c), a);
      expect(
        a.difference(b),
        DateTimeRange(start: jan1, end: DateTime(2024, 1, 3)),
      );
      expect(b.difference(a), DateTimeRange(start: jan5, end: jan10));
      expect(
        a.difference(DateTimeRange(start: DateTime(2023), end: DateTime(2025))),
        isNull,
      );
      expect(
        () => b.difference(
          DateTimeRange(start: DateTime(2024, 1, 4), end: DateTime(2024, 1, 6)),
        ),
        throwsRangeError,
      );
      expect(a.toPrint(), contains('|'));
    });

    test('MyTimeRange', () {
      const day = MyTimeRange(
        start: TimeOfDay(hour: 9, minute: 0),
        end: TimeOfDay(hour: 17, minute: 0),
      );
      const night = MyTimeRange(
        start: TimeOfDay(hour: 22, minute: 0),
        end: TimeOfDay(hour: 6, minute: 0),
      );
      const moment = MyTimeRange(
        start: TimeOfDay(hour: 12, minute: 0),
        end: TimeOfDay(hour: 12, minute: 0),
      );
      expect(day.spansMidnight, isFalse);
      expect(night.spansMidnight, isTrue);
      expect(moment.isSingleMoment, isTrue);
      expect(day.includes(DateTime(2024, 1, 1, 12)), isTrue);
      expect(day.includes(DateTime(2024, 1, 1, 20)), isFalse);
      expect(night.includes(DateTime(2024, 1, 1, 23)), isTrue);
      expect(night.includes(DateTime(2024, 1, 1, 3)), isTrue);
      expect(night.includes(DateTime(2024, 1, 1, 12)), isFalse);
      expect(moment.includes(DateTime(2024, 1, 1, 12)), isTrue);
      expect(
        night.toDateRange(DateTime(2024, 1, 1)).end,
        DateTime(2024, 1, 2, 6),
      );
      expect(
        day.toDateRange(DateTime(2024, 1, 1)).end,
        DateTime(2024, 1, 1, 17),
      );
      expect(
        day,
        const MyTimeRange(
          start: TimeOfDay(hour: 9, minute: 0),
          end: TimeOfDay(hour: 17, minute: 0),
        ),
      );
      expect(day.hashCode, isNot(night.hashCode));
      expect(day.toString(), contains('start'));
    });

    test('List.toWidgetList maps values and tolerates null', () {
      expect([1, 2].toWidgetList((v) => Text('$v')).length, 2);
      const List<int>? none = null;
      expect(none.toWidgetList((v) => Text('$v')), isEmpty);
    });
  });

  group('widget extension toggles', () {
    testWidgets('flipping enabled keeps the wrapped widget state', (
      tester,
    ) async {
      final enabled = ValueNotifier(true);
      addTearDown(enabled.dispose);
      await pumpApp(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: enabled,
          builder: (context, on, _) => Column(
            children: [
              const StateProbe(key: ValueKey('center')).center(enabled: on),
              const StateProbe(key: ValueKey('padding'))
                  .padding(all: 4, enabled: on),
              const StateProbe(key: ValueKey('opacity'))
                  .opacity(opacity: 0.5, enabled: on),
              const StateProbe(key: ValueKey('sizedBox'))
                  .sizedBox(width: 80, height: 20, enabled: on),
              const StateProbe(key: ValueKey('clickable'))
                  .clickable(onTap: on ? () {} : null),
            ],
          ),
        ),
      );
      const keys = ['center', 'padding', 'opacity', 'sizedBox', 'clickable'];
      for (final key in keys) {
        tester.state<StateProbeState>(find.byKey(ValueKey(key))).increment();
      }
      await tester.pump();
      expect(find.text('count: 1'), findsNWidgets(keys.length));

      enabled.value = false;
      await tester.pump();
      expect(find.text('count: 1'), findsNWidgets(keys.length));

      enabled.value = true;
      await tester.pump();
      expect(find.text('count: 1'), findsNWidgets(keys.length));
      await disposeApp(tester);
    });

    testWidgets('disabled wrappers lay out as if absent', (tester) async {
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 100,
            height: 50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ColoredBox(
                  key: ValueKey('c'),
                  color: Color(0xFF000000),
                ).center(enabled: false).sizedBox(height: 10),
                const SizedBox(
                  key: ValueKey('p'),
                  width: 20,
                  height: 10,
                ).padding(all: 8, enabled: false),
                const SizedBox(
                  key: ValueKey('s'),
                  width: 20,
                  height: 10,
                ).sizedBox(height: 30, enabled: false),
              ],
            ),
          ),
        ),
      );
      // Center would loosen the constraints; disabled it passes them through.
      expect(
        tester.getSize(find.byKey(const ValueKey('c'))),
        const Size(100, 10),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('p'))),
        const Size(100, 10),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('s'))),
        const Size(100, 10),
      );
      await disposeApp(tester);
    });

    testWidgets('context.screenWidth reads MediaQuery, not the render box', (
      tester,
    ) async {
      late BuildContext ctx;
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 100,
            height: 50,
            child: Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
        size: const Size(700, 1000),
      );
      expect(ctx.screenWidth, 700);
      expect(ctx.screenHeight, 1000);
      // The instance member wins: this is the render box size.
      expect(ctx.size, const Size(100, 50));
      await disposeApp(tester);
    });
  });

  test('TextStyle.fallback keeps a packaged font family and inherit', () {
    const geist = TextStyle(
      fontFamily: 'Geist',
      package: 'nexa_theme',
      inherit: false,
      fontSize: 14,
    );
    final filled = geist.fallback(color: Colors.red, fontSize: 20);
    expect(filled.color, Colors.red);
    expect(filled.fontSize, 14, reason: 'set values are kept');
    expect(filled.inherit, isFalse);
    expect(filled.fontFamily, 'packages/nexa_theme/Geist');
    // Merging into another packaged style must not prefix it twice.
    const base = TextStyle(fontFamily: 'Geist', package: 'nexa_theme');
    expect(base.merge(filled).fontFamily, 'packages/nexa_theme/Geist');
  });
}
