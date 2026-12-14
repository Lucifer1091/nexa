import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';
import '../support/state_probe.dart';

class _Adaptive extends AdaptiveWidget {
  const _Adaptive();

  @override
  Widget buildCompact(BuildContext context) => const Text('compact');

  @override
  Widget? buildExpanded(BuildContext context) => const Text('expanded');
}

/// Pumps [child] below a [BreakpointProvider] on a surface [width] wide.
Future<void> _pumpAt(WidgetTester tester, double width, Widget child) async {
  await pumpApp(
    tester,
    BreakpointProvider(child: child),
    size: Size(width, 800),
  );
}

void main() {
  group('Breakpoint', () {
    test('forWidth picks the highest breakpoint starting below width', () {
      expect(Breakpoint.forWidth(0).type, BreakpointType.compact);
      expect(Breakpoint.forWidth(700).type, BreakpointType.medium);
      expect(Breakpoint.forWidth(900).type, BreakpointType.expanded);
      expect(Breakpoint.forWidth(1300).type, BreakpointType.large);
      expect(Breakpoint.forWidth(5000).type, BreakpointType.extraLarge);
    });

    test('comparisons and resolve fallbacks', () {
      const compact = Breakpoint.compact();
      const medium = Breakpoint.medium();
      const large = Breakpoint.large();
      expect(medium > compact, isTrue);
      expect(medium >= medium, isTrue);
      expect(compact < medium, isTrue);
      expect(compact <= compact, isTrue);
      expect(medium.isBetween(compact, large), isTrue);
      expect(medium.isEqualTo(const Breakpoint.medium()), isTrue);
      expect(medium.isNotEqualTo(compact), isTrue);
      expect(medium.isAtLeast(BreakpointType.compact), isTrue);
      expect(medium.isAtMost(BreakpointType.compact), isFalse);
      expect(
        medium.isBetweenTypes(BreakpointType.compact, BreakpointType.large),
        isTrue,
      );
      expect(medium.match('MEDIUM'), isTrue);
      expect(compact.isCompact, isTrue);
      expect(medium.isMedium, isTrue);
      expect(const Breakpoint.expanded().isExpanded, isTrue);
      expect(large.isLarge, isTrue);
      expect(const Breakpoint.extraLarge().isExtraLarge, isTrue);
      expect(medium.toString(), 'medium');
      expect(medium.toPrettyString(), 'medium: 600.0, 840.0');
      expect(
        medium.copyWith(type: BreakpointType.large, start: 700).start,
        700,
      );
      expect(medium.hashCode, const Breakpoint.medium().hashCode);

      expect(large.resolve(compact: 1, medium: 2), 2);
      expect(const Breakpoint.extraLarge().resolve(compact: 1, expanded: 3), 3);
      expect(compact.resolve(compact: 1, medium: 2), 1);
    });
  });

  group('responsive widgets', () {
    for (final (width, expected) in [
      (400.0, 'c'),
      (700.0, 'm'),
      (1000.0, 'e'),
      (1400.0, 'l'),
      (1800.0, 'xl'),
    ]) {
      testWidgets('Responsive shows "$expected" at width $width', (
        tester,
      ) async {
        String? fromValue;
        var callbacks = '';
        await _pumpAt(
          tester,
          width,
          Column(
            children: [
              const Responsive(
                compact: Text('c'),
                medium: Text('m'),
                expanded: Text('e'),
                large: Text('l'),
                extraLarge: Text('xl'),
              ),
              Responsive.builder(
                compact: (_) => const Text('bc'),
                large: (_) => const Text('bl'),
              ),
              Builder(
                builder: (context) {
                  fromValue = Responsive.value<String>(
                    context,
                    compact: 'vc',
                    medium: 'vm',
                  );
                  Responsive.callback(
                    context,
                    compact: () => callbacks = 'compact',
                    expanded: () => callbacks = 'expanded',
                  );
                  return const SizedBox();
                },
              ),
            ],
          ),
        );
        expect(find.text(expected), findsOneWidget);
        expect(find.text(width >= 1200 ? 'bl' : 'bc'), findsOneWidget);
        expect(fromValue, width >= 600 ? 'vm' : 'vc');
        expect(callbacks, width >= 840 ? 'expanded' : 'compact');
        await disposeApp(tester);
      });
    }

    testWidgets('AdaptiveWidget falls back to a smaller layout', (
      tester,
    ) async {
      await _pumpAt(tester, 700, const _Adaptive());
      expect(find.text('compact'), findsOneWidget);
      await disposeApp(tester);
      await _pumpAt(tester, 1800, const _Adaptive());
      expect(find.text('expanded'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('ResponsiveVisibility hides content on other breakpoints', (
      tester,
    ) async {
      await _pumpAt(
        tester,
        400,
        Column(
          children: [
            ResponsiveVisibility.compact(builder: (_) => const Text('only c')),
            ResponsiveVisibility.medium(
              builder: (_) => const Text('only m'),
              replacement: (_) => const Text('not m'),
            ),
            ResponsiveVisibility.expanded(builder: (_) => const Text('only e')),
            ResponsiveVisibility.large(builder: (_) => const Text('only l')),
            ResponsiveVisibility.extraLarge(
              builder: (_) => const Text('only xl'),
            ),
            ResponsiveVisibility(
              showCompact: false,
              builder: (_) => const Text('not compact'),
            ),
          ],
        ),
      );
      expect(find.text('only c'), findsOneWidget);
      expect(find.text('not m'), findsOneWidget);
      expect(find.text('only m'), findsNothing);
      expect(find.text('only e'), findsNothing);
      expect(find.text('not compact'), findsNothing);
      await disposeApp(tester);
    });

    testWidgets('context extensions and layout builders', (tester) async {
      late BuildContext inner;
      PlatformSizeInfo? info;
      await _pumpAt(
        tester,
        1000,
        Column(
          children: [
            PlatformInfoLayoutBuilder(
              builder: (context, i) {
                info = i;
                return const SizedBox();
              },
            ),
            BreakpointLayoutBuilder(
              builder: (context, breakpoint) {
                inner = context;
                return Text('bp ${breakpoint.type.name}');
              },
            ),
          ],
        ),
      );
      expect(find.text('bp expanded'), findsOneWidget);
      expect(info!.breakpoint.isExpanded, isTrue);
      expect(info!.screenSize.width, 1000);
      expect(inner.readBreakpoint.isExpanded, isTrue);
      expect(inner.maybeReadBreakpoint, isNotNull);
      expect(inner.maybeWatchBreakpoint, isNotNull);
      expect(const Breakpoint.expanded().isActive(inner), isTrue);
      await disposeApp(tester);
    });

    testWidgets('Breakpoint.of without provider throws', (tester) async {
      late BuildContext inner;
      await pumpApp(
        tester,
        Builder(
          builder: (context) {
            inner = context;
            return const SizedBox();
          },
        ),
      );
      expect(Breakpoint.maybeOf(inner), isNull);
      expect(() => Breakpoint.of(inner), throwsFlutterError);
      await disposeApp(tester);
    });

    testWidgets('custom unsorted breakpoints are sorted', (tester) async {
      setSurface(tester, const Size(500, 800));
      await tester.pumpWidget(
        buildTestApp(
          BreakpointProvider(
            breakpoints: const [
              Breakpoint(start: 400, type: BreakpointType.large),
              Breakpoint(start: 0, type: BreakpointType.compact),
            ],
            child: BreakpointLayoutBuilder(
              builder: (context, bp) => Text('bp ${bp.type.name}'),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('bp large'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('SplitView', () {
    testWidgets('shows navigation beside content when wide', (tester) async {
      Widget view() => SplitView(
        navigationBuilder: (_) => const Text('nav'),
        contentBuilder: (_) => const Text('content'),
      );
      await pumpApp(tester, view(), size: const Size(1000, 800));
      expect(find.text('nav'), findsOneWidget);
      expect(find.text('content'), findsOneWidget);
      await disposeApp(tester);

      await pumpApp(tester, view(), size: const Size(400, 800));
      expect(find.text('nav'), findsNothing);
      expect(find.text('content'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  group('alignments', () {
    testWidgets('align their child to the named corner', (tester) async {
      await pumpApp(
        tester,
        const Stack(
          children: [
            TopLeft(child: Text('tl')),
            TopCenter(child: Text('tc')),
            TopRight(child: Text('tr')),
            CenterLeft(child: Text('cl')),
            CenterRight(child: Text('cr')),
            BottomLeft(child: Text('bl')),
            BottomCenter(child: Text('bc')),
            BottomRight(child: Text('br')),
          ],
        ),
        size: const Size(400, 400),
      );
      expect(tester.getTopLeft(find.text('tl')), Offset.zero);
      expect(tester.getBottomRight(find.text('br')), const Offset(400, 400));
      expect(tester.getCenter(find.text('cl')).dy, closeTo(200, 1));
      await disposeApp(tester);
    });
  });

  group('SplitView state', () {
    testWidgets('content keeps its state across the breakpoint', (
      tester,
    ) async {
      final width = ValueNotifier<double>(400);
      addTearDown(width.dispose);
      await pumpApp(
        tester,
        ValueListenableBuilder<double>(
          valueListenable: width,
          builder: (context, value, _) => SizedBox(
            width: value,
            child: SplitView(
              navigationBuilder: (_) => const Text('nav'),
              contentBuilder: (_) => const StateProbe(),
            ),
          ),
        ),
        size: const Size(1000, 800),
      );
      tester.state<StateProbeState>(find.byType(StateProbe)).increment();
      await tester.pump();
      expect(find.text('nav'), findsNothing);

      width.value = 900;
      await tester.pump();
      expect(find.text('nav'), findsOneWidget);
      expect(find.text('count: 1'), findsOneWidget);

      width.value = 400;
      await tester.pump();
      expect(find.text('nav'), findsNothing);
      expect(find.text('count: 1'), findsOneWidget);
      await disposeApp(tester);
    });
  });
}
