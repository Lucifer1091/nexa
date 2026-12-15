import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

class _LifecycleProbe extends StatefulWidget {
  const _LifecycleProbe(this.states);

  final List<AppLifecycleState> states;

  @override
  State<_LifecycleProbe> createState() => _LifecycleProbeState();
}

class _LifecycleProbeState extends State<_LifecycleProbe>
    with MyLifecycleMixin<_LifecycleProbe> {
  @override
  void onChangeLifecycleState(AppLifecycleState lifecycleState) {
    widget.states.add(lifecycleState);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// Lays its child out with [MyBoxValueConstraints] carrying [value].
class _ValueBox extends SingleChildRenderObjectWidget {
  const _ValueBox({required this.value, super.child});

  final int value;

  @override
  _RenderValueBox createRenderObject(BuildContext context) =>
      _RenderValueBox(value);

  @override
  void updateRenderObject(BuildContext context, _RenderValueBox renderObject) {
    renderObject.value = value;
  }
}

class _RenderValueBox extends RenderProxyBox {
  _RenderValueBox(this._value);

  int _value;
  set value(int v) {
    if (v == _value) return;
    _value = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    child!.layout(
      MyBoxValueConstraints<int>(value: _value, constraints: constraints),
      parentUsesSize: true,
    );
    size = child!.size;
  }
}

void main() {
  testWidgets('MyAutoRefreshBuilder ticks on its period', (tester) async {
    var runs = 0;
    await pumpApp(
      tester,
      MyAutoRefreshBuilder(
        duration: const Duration(seconds: 1),
        enableWidgetBindingObserver: true,
        run: () => runs++,
        builder: (tick) => Text('tick $tick'),
      ),
    );
    expect(find.text('tick 0'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(runs, 2);
    expect(find.text('tick 2'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 3));
    expect(runs, 2);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(runs, 3);
    await disposeApp(tester);
  });

  testWidgets('MyAutoRefreshBuilder waits for its initial delay', (
    tester,
  ) async {
    var runs = 0;
    Widget build(int delay) => MyAutoRefreshBuilder(
      duration: const Duration(seconds: 1),
      initialDelay: delay,
      run: () => runs++,
      child: const Text('child'),
    );
    await pumpApp(tester, build(2));
    expect(find.text('child'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(runs, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(runs, 1);
    await tester.pumpWidget(buildTestApp(build(1)));
    // Removed during its initial delay: no timer may outlive it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(runs, 1);
  });

  testWidgets('MyDelayedBuilder shows placeholder, then the content', (
    tester,
  ) async {
    await pumpApp(
      tester,
      MyDelayedBuilder(
        delay: const Duration(milliseconds: 200),
        fadeDuration: const Duration(milliseconds: 100),
        alwaysTransition: true,
        placeholder: const Text('wait'),
        builder: (context) => const Text('ready'),
      ),
    );
    expect(find.text('wait'), findsOneWidget);
    expect(find.text('ready'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('ready'), findsOneWidget);

    await tester.pumpWidget(
      buildTestApp(
        MyDelayedBuilder(
          stillLoading: true,
          builder: (context) => const Text('never'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('never'), findsNothing);
    await tester.pumpWidget(
      buildTestApp(MyDelayedBuilder(builder: (context) => const Text('now'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('now'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyFocusableControlBuilder reports press, hover and focus', (
    tester,
  ) async {
    var presses = 0;
    var longPresses = 0;
    var hoverChanges = 0;
    var focusChanges = 0;
    late MyFocusableControlState state;
    await pumpApp(
      tester,
      Center(
        child: MyFocusableControlBuilder(
          semanticButtonLabel: 'control',
          onPressed: () => presses++,
          onLongPressed: () => longPresses++,
          onHoverChanged: (_, _) => hoverChanges++,
          onFocusChanged: (_, _) => focusChanges++,
          builder: (context, control) {
            state = control;
            return const SizedBox(width: 80, height: 40, child: Text('ctl'));
          },
        ),
      ),
    );
    await tester.tap(find.text('ctl'));
    await tester.pump();
    expect(presses, 1);
    expect(state.isFocused, isTrue);
    expect(focusChanges, greaterThan(0));

    await tester.longPress(find.text('ctl'));
    await tester.pump();
    expect(longPresses, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(presses, 2);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('ctl')));
    await tester.pump();
    expect(state.isHovered, isTrue);
    expect(hoverChanges, 1);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(state.isHovered, isFalse);
    await disposeApp(tester);
  });

  testWidgets('MyFocusableControlBuilder tracks focus and highlight apart', (
    tester,
  ) async {
    final manager = FocusManager.instance;
    final strategy = manager.highlightStrategy;
    addTearDown(() => manager.highlightStrategy = strategy);
    manager.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;

    final focused = <bool>[];
    late MyFocusableControlState state;
    await pumpApp(
      tester,
      Center(
        child: MyFocusableControlBuilder(
          onPressed: () {},
          onFocusChanged: (_, control) => focused.add(control.isFocused),
          builder: (context, control) {
            state = control;
            return const SizedBox(width: 80, height: 40, child: Text('ctl'));
          },
        ),
      ),
    );
    state.focusNode.requestFocus();
    await tester.pump();
    expect(state.isFocused, isTrue);
    expect(state.showFocusHighlight, isTrue);
    expect(focused, [true]);

    // Switching to pointer/touch interaction hides the highlight only.
    manager.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
    await tester.pump();
    expect(state.showFocusHighlight, isFalse);
    expect(state.isFocused, isTrue);
    expect(focused, [true]);

    state.focusNode.unfocus();
    await tester.pump();
    expect(state.isFocused, isFalse);
    expect(focused, [true, false]);
    await disposeApp(tester);
  });

  testWidgets('disabled MyFocusableControlBuilder ignores presses', (
    tester,
  ) async {
    var presses = 0;
    await pumpApp(
      tester,
      Center(
        child: MyFocusableControlBuilder(
          enabled: false,
          onPressed: () => presses++,
          builder: (context, control) =>
              const SizedBox(width: 80, height: 40, child: Text('off')),
        ),
      ),
    );
    await tester.tap(find.text('off'), warnIfMissed: false);
    await tester.pump();
    expect(presses, 0);
    await disposeApp(tester);
  });

  group('future and stream builders', () {
    testWidgets('MyFutureBuilder shows progress then data', (tester) async {
      final completer = Completer<String>();
      await pumpApp(
        tester,
        MyFutureBuilder<String>(
          future: completer.future,
          rememberFutureResult: true,
          inProgress: const Text('progress'),
          onSuccess: (data) => Text('data $data'),
        ),
      );
      expect(find.text('progress'), findsOneWidget);
      completer.complete('ok');
      await tester.pump();
      await tester.pump();
      expect(find.text('data ok'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyFutureBuilder shows initialData while pending', (
      tester,
    ) async {
      final completer = Completer<String>();
      await pumpApp(
        tester,
        MyFutureBuilder<String>(
          future: completer.future,
          initialData: 'cached',
          inProgress: const Text('progress'),
          onSuccess: (data) => Text('data $data'),
        ),
      );
      expect(find.text('data cached'), findsOneWidget);
      completer.complete('fresh');
      await tester.pump();
      expect(find.text('data fresh'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('rememberFutureResult keeps the first future', (tester) async {
      var calls = 0;
      Future<String> load() async => 'result ${++calls}';
      Widget build(int rebuild) => MyFutureBuilder<String>(
        key: const ValueKey('remember'),
        // A parent creating a new future on every build.
        future: load(),
        rememberFutureResult: true,
        inProgress: Text('progress $rebuild'),
        onSuccess: (data) => Text(data),
      );
      await pumpApp(tester, build(0));
      await tester.pump();
      expect(find.text('result 1'), findsOneWidget);

      await tester.pumpWidget(buildTestApp(build(1)));
      expect(find.text('result 1'), findsOneWidget);
      await tester.pump();
      expect(find.text('result 1'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyStreamBuilder shows initialData before the first event', (
      tester,
    ) async {
      final controller = StreamController<int>();
      addTearDown(controller.close);
      await pumpApp(
        tester,
        MyStreamBuilder<int>(
          stream: controller.stream,
          initialData: 7,
          inProgress: const Text('progress'),
          onSuccess: (data) => Text('value $data'),
        ),
      );
      expect(find.text('value 7'), findsOneWidget);
      controller.add(8);
      await tester.pump();
      expect(find.text('value 8'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyFutureBuilder shows errors', (tester) async {
      final failing = Completer<String>();
      await pumpApp(
        tester,
        MyFutureBuilder<String>(
          future: failing.future,
          inProgress: const Text('progress'),
          onLoading: const Text('loading'),
          onError: (error) => Text('error $error'),
          onSuccess: (data) => Text('data $data'),
        ),
      );
      expect(find.text('loading'), findsOneWidget);
      failing.completeError('boom');
      await tester.pump();
      await tester.pump();
      expect(find.text('error boom'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyFutureOrBuilder handles sync values and futures', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Column(
          children: [
            MyFutureOrBuilder<int>(
              future: 3,
              inProgress: const Text('progress'),
              onSuccess: (data) => Text('sync $data'),
            ),
            MyFutureOrBuilder<int?>(
              future: null,
              inProgress: const Text('empty'),
              onSuccess: (data) => Text('sync $data'),
            ),
            MyFutureOrBuilder<int>(
              future: Future.value(4),
              inProgress: const Text('progress'),
              onSuccess: (data) => Text('async $data'),
            ),
          ],
        ),
      );
      await tester.pump();
      expect(find.text('sync 3'), findsOneWidget);
      expect(find.text('empty'), findsOneWidget);
      expect(find.text('async 4'), findsOneWidget);
      await disposeApp(tester);
    });

    testWidgets('MyStreamBuilder follows the stream', (tester) async {
      final controller = StreamController<int>();
      addTearDown(controller.close);
      await pumpApp(
        tester,
        MyStreamBuilder<int>(
          stream: controller.stream,
          inProgress: const Text('waiting'),
          onError: (error) => Text('error $error'),
          onSuccess: (data) => Text('value $data'),
        ),
      );
      expect(find.text('waiting'), findsOneWidget);
      controller.add(1);
      await tester.pump();
      await tester.pump();
      expect(find.text('value 1'), findsOneWidget);
      controller.addError('bad');
      await tester.pump();
      await tester.pump();
      expect(find.text('error bad'), findsOneWidget);
      await disposeApp(tester);
    });
  });

  testWidgets('MyHoverBuilder rebuilds on hover', (tester) async {
    await pumpApp(
      tester,
      Center(
        child: MyHoverBuilder(
          builder: (context, hovering) => SizedBox(
            width: 80,
            height: 40,
            child: Text(hovering ? 'hover' : 'idle'),
          ),
        ),
      ),
    );
    expect(find.text('idle'), findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('idle')));
    await tester.pump();
    expect(find.text('hover'), findsOneWidget);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(find.text('idle'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyKeepAliveWrapper keeps an off-screen item alive', (
    tester,
  ) async {
    await pumpApp(
      tester,
      ListView(
        children: [
          const MyKeepAliveWrapper(child: Text('kept')),
          for (var i = 0; i < 30; i++) SizedBox(height: 100, child: Text('$i')),
        ],
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pump();
    expect(find.text('kept', skipOffstage: false), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('lifecycle handlers receive state changes', (tester) async {
    final mixinStates = <AppLifecycleState>[];
    final handlerStates = <AppLifecycleState>[];
    final handler = MyLifecycleEventHandler.listenLifecycle(
      onChangeState: handlerStates.add,
    );
    addTearDown(() => MyLifecycleEventHandler.unlistenLifecycle(handler));
    await pumpApp(tester, _LifecycleProbe(mixinStates));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(MyLifecycleEventHandler.isPaused, isTrue);
    expect(MyLifecycleEventHandler.statePrevious, AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(MyLifecycleEventHandler.stateCurrent.isResume, isTrue);
    expect(AppLifecycleState.inactive.isInactive, isTrue);
    expect(mixinStates, contains(AppLifecycleState.paused));
    expect(handlerStates.last, AppLifecycleState.resumed);
    await disposeApp(tester);
  });

  testWidgets('MyListenablesBuilder rebuilds when any listenable fires', (
    tester,
  ) async {
    final a = ValueNotifier(0);
    final b = ValueNotifier('x');
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    var builds = 0;
    await pumpApp(
      tester,
      MyListenablesBuilder(
        listenables: [a, b, null],
        buildWhen: () => a.value != 99,
        builder: (context) {
          builds++;
          return Text('${a.value}${b.value}');
        },
      ),
    );
    a.value = 1;
    await tester.pump();
    expect(find.text('1x'), findsOneWidget);
    b.value = 'y';
    await tester.pump();
    expect(find.text('1y'), findsOneWidget);
    final before = builds;
    a.value = 99;
    await tester.pump();
    expect(builds, before);

    await tester.pumpWidget(
      buildTestApp(
        MyListenablesBuilder(
          listenables: [b],
          threshold: const Duration(hours: 1),
          builder: (context) => Text('only ${b.value}'),
        ),
      ),
    );
    // Within the threshold of the last build, the rebuild is deferred.
    b.value = 'z';
    await tester.pump();
    expect(find.text('only y'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyListenablesBuilder shows the last change after a threshold', (
    tester,
  ) async {
    final a = ValueNotifier(0);
    addTearDown(a.dispose);
    await pumpApp(
      tester,
      MyListenablesBuilder(
        listenables: [a],
        threshold: const Duration(milliseconds: 200),
        builder: (context) => Text('v${a.value}'),
      ),
    );
    a.value = 1;
    await tester.pump();
    expect(find.text('v1'), findsOneWidget);
    a
      ..value = 2
      ..value = 3;
    await tester.pump();
    expect(find.text('v1'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('v3'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyScrollControllerBuilder reports scrolling', (tester) async {
    final offsets = <double>[];
    await pumpApp(
      tester,
      MyScrollControllerBuilder(
        listener: (controller) => offsets.add(controller.offset),
        builder: (context, controller) => ListView(
          controller: controller,
          children: [for (var i = 0; i < 40; i++) Text('row $i')],
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(offsets, isNotEmpty);
    expect(offsets.last, greaterThan(0));
    await disposeApp(tester);
  });

  testWidgets('MyValueBuilder updates its value', (tester) async {
    await pumpApp(
      tester,
      MyValueBuilder<int>(
        initialValue: 1,
        builder: (context, setValue, value) => TextButton(
          onPressed: () => setValue((value ?? 0) + 1),
          child: Text('value $value'),
        ),
      ),
    );
    await tester.tap(find.text('value 1'));
    await tester.pump();
    await tester.pump();
    expect(find.text('value 2'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyValueBuilder setValue schedules a frame when idle', (
    tester,
  ) async {
    late int? Function(int?) setter;
    await pumpApp(
      tester,
      MyValueBuilder<int>(
        initialValue: 1,
        builder: (context, setValue, value) {
          setter = setValue;
          return Text('value $value');
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    setter(5);
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pump();
    expect(find.text('value 5'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyValueLayoutBuilder passes value and constraints', (
    tester,
  ) async {
    final c1 = MyBoxValueConstraints<int>(
      value: 1,
      constraints: const BoxConstraints(maxWidth: 10),
    );
    final c2 = MyBoxValueConstraints<int>(
      value: 1,
      constraints: const BoxConstraints(maxWidth: 10),
    );
    expect(c1, c2);
    expect(c1.hashCode, c2.hashCode);
    expect(c1.toString(), isNotEmpty);

    var taps = 0;
    Widget build(int value) => Center(
      child: SizedBox(
        width: 120,
        height: 60,
        child: _ValueBox(
          value: value,
          child: MyValueLayoutBuilder<int>(
            builder: (context, constraints) => GestureDetector(
              onTap: () => taps++,
              child: Text('w=${constraints.maxWidth} v=${constraints.value}'),
            ),
          ),
        ),
      ),
    );
    await pumpApp(tester, build(1));
    expect(find.text('w=120.0 v=1'), findsOneWidget);
    await tester.pumpWidget(buildTestApp(build(2)));
    expect(find.text('w=120.0 v=2'), findsOneWidget);
    await tester.tap(find.text('w=120.0 v=2'));
    expect(taps, 1);
    expect(find.byType(MyValueLayoutBuilder<int>), findsOneWidget);
    await disposeApp(tester);
  });
}
