import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Widget _list({Axis direction = Axis.vertical}) => ListView(
  scrollDirection: direction,
  children: [
    for (var i = 0; i < 30; i++)
      SizedBox(height: 60, width: 60, child: Text('Row $i')),
  ],
);

void main() {
  testWidgets('pulling past the threshold calls onRefresh', (tester) async {
    final completer = Completer<void>();
    var refreshes = 0;
    await pumpApp(
      tester,
      MyRefreshTrigger(
        minExtent: 50,
        maxExtent: 100,
        onRefresh: () {
          refreshes++;
          return completer.future;
        },
        child: _list(),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Row 1')),
    );
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
    }
    expect(find.byType(DefaultRefreshIndicator), findsOneWidget);
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(refreshes, 1);

    completer.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // The completed state goes back to idle after completeDuration.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await disposeApp(tester);
  });

  testWidgets('a short pull does not refresh', (tester) async {
    var refreshes = 0;
    await pumpApp(
      tester,
      MyRefreshTrigger(
        minExtent: 80,
        onRefresh: () async => refreshes++,
        child: _list(),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Row 1')),
    );
    await gesture.moveBy(const Offset(0, 10));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 10));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(refreshes, 0);
    await disposeApp(tester);
  });

  testWidgets('refresh() can be triggered programmatically', (tester) async {
    final key = GlobalKey<MyRefreshTriggerState>();
    final stages = <TriggerStage>{};
    var calls = 0;
    await pumpApp(
      tester,
      MyRefreshTrigger(
        key: key,
        completeDuration: const Duration(milliseconds: 100),
        indicatorBuilder: (context, stage) {
          stages.add(stage.stage);
          return Text('stage ${stage.stage.name}');
        },
        child: _list(),
      ),
    );
    final completer = Completer<void>();
    final done = key.currentState!.refresh(() {
      calls++;
      return completer.future;
    });
    await tester.pump();
    expect(find.text('stage refreshing'), findsOneWidget);
    completer.complete();
    await done;
    await tester.pump();
    expect(calls, 1);
    expect(find.text('stage completed'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('stage idle'), findsOneWidget);
    expect(
      stages,
      containsAll(TriggerStage.values.toSet()..remove(TriggerStage.pulling)),
    );
    await disposeApp(tester);
  });

  group('refresh() errors', () {
    Future<GlobalKey<MyRefreshTriggerState>> pump(WidgetTester tester) async {
      final key = GlobalKey<MyRefreshTriggerState>();
      await pumpApp(
        tester,
        MyRefreshTrigger(
          key: key,
          completeDuration: const Duration(milliseconds: 100),
          indicatorBuilder: (context, stage) =>
              Text('stage ${stage.stage.name}'),
          child: _list(),
        ),
      );
      return key;
    }

    testWidgets('a failing callback is reported, not rethrown', (tester) async {
      final key = await pump(tester);
      final done = key.currentState!.refresh(
        () => Future<void>.error(StateError('offline')),
      );
      await tester.pump();
      await expectLater(done, completes);
      await tester.pump();
      expect(tester.takeException(), isA<StateError>());
      // A failure does not show the completed stage.
      expect(find.text('stage completed'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('stage idle'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('an overlapping refresh after a failure still finishes', (
      tester,
    ) async {
      final key = await pump(tester);
      final first = Completer<void>();
      final calls = <String>[];
      final a = key.currentState!.refresh(() {
        calls.add('a');
        return first.future;
      });
      await tester.pump();
      final b = key.currentState!.refresh(() async => calls.add('b'));
      await tester.pump();
      first.completeError(StateError('offline'));
      await a;
      await b;
      await tester.pump();
      expect(tester.takeException(), isA<StateError>());
      expect(calls, ['a', 'b']);
      expect(find.text('stage completed'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('stage idle'), findsOneWidget);

      // Later refreshes run normally.
      await key.currentState!.refresh(() async => calls.add('c'));
      await tester.pump();
      expect(calls, ['a', 'b', 'c']);
      expect(find.text('stage completed'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });
  });

  for (final reverse in [false, true]) {
    testWidgets('horizontal pull (reverse: $reverse) refreshes', (
      tester,
    ) async {
      var refreshes = 0;
      await pumpApp(
        tester,
        MyRefreshTrigger(
          direction: Axis.horizontal,
          reverse: reverse,
          minExtent: 40,
          onRefresh: () async => refreshes++,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < 3; i++)
                SizedBox(width: 60, child: Text('Col $i')),
            ],
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Col 1')),
      );
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(Offset(reverse ? -30 : 30, 0));
        await tester.pump();
      }
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(refreshes, 1);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await disposeApp(tester);
    });
  }

  testWidgets('CrossFadedTransition cross-fades a keyed child', (tester) async {
    await pumpApp(
      tester,
      const CrossFadedTransition(child: Text('one', key: ValueKey(1))),
    );
    await tester.pumpWidget(
      buildTestApp(
        const CrossFadedTransition(
          lerp: CrossFadedTransition.lerpStep,
          child: Text('two', key: ValueKey(2)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('one'), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('two'), findsOneWidget);
    expect(find.text('one'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('CrossFadedTransition shows a new unkeyed child', (tester) async {
    await pumpApp(tester, const CrossFadedTransition(child: Text('one')));
    await tester.pumpWidget(
      buildTestApp(const CrossFadedTransition(child: Text('two'))),
    );
    // Same type and no key: updated in place, without a cross-fade.
    expect(find.text('two'), findsOneWidget);
    expect(find.text('one'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('two'), findsOneWidget);
    await disposeApp(tester);
  });
}
