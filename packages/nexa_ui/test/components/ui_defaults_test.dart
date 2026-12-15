import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

Widget _app(Widget child, {MyUIDefaults? defaults}) {
  return MaterialApp(
    builder: (context, navigator) => MyUILayer(
      theme: MyColorScheme.fromName('blue'),
      defaults: defaults,
      child: navigator!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  test('MyUIDefaults equality and copyWith', () {
    const defaults = MyUIDefaults();
    expect(defaults, const MyUIDefaults());
    expect(defaults.hashCode, const MyUIDefaults().hashCode);
    expect(defaults.delayedBuilderDelay, const Duration(milliseconds: 200));
    expect(
      defaults.delayedBuilderFadeDuration,
      const Duration(milliseconds: 300),
    );

    final changed = defaults.copyWith(delayedBuilderDelay: Duration.zero);
    expect(changed.delayedBuilderDelay, Duration.zero);
    expect(changed, isNot(defaults));
    expect(changed.dataHandler, defaults.dataHandler);

    Widget loading() => const SizedBox();
    final config = const MyDataHandlerConfig().copyWith(loadingWidget: loading);
    expect(config.loadingWidget, loading);
    expect(config, MyDataHandlerConfig(loadingWidget: loading));
    expect(config, isNot(const MyDataHandlerConfig()));
  });

  testWidgets('of falls back to const defaults without a scope', (
    tester,
  ) async {
    late MyUIDefaults found;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          found = MyUIDefaults.of(context);
          expect(MyUIDefaults.maybeOf(context), isNull);
          return const SizedBox();
        },
      ),
    );
    expect(found, const MyUIDefaults());
  });

  testWidgets('MyUILayer provides its defaults and keeps an outer scope', (
    tester,
  ) async {
    const outer = MyUIDefaults(delayedBuilderDelay: Duration(seconds: 1));
    MyUIDefaults? found;
    final probe = Builder(
      builder: (context) {
        found = MyUIDefaults.of(context);
        return const SizedBox();
      },
    );

    await tester.pumpWidget(_app(probe, defaults: outer));
    await tester.pump();
    expect(found, outer);

    await tester.pumpWidget(
      MyUIDefaultsScope(defaults: outer, child: _app(probe)),
    );
    await tester.pump();
    expect(found, outer);
    await disposeApp(tester);
  });

  testWidgets('MyDelayedBuilder reads its defaults from the scope', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        defaults: const MyUIDefaults(
          delayedBuilderDelay: Duration(milliseconds: 500),
          delayedBuilderFadeDuration: Duration(milliseconds: 50),
          delayedBuilderPlaceholder: Text('scoped placeholder'),
        ),
        MyDelayedBuilder(
          alwaysTransition: true,
          builder: (context) => const Text('ready'),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('scoped placeholder'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ready'), findsNothing);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    // The scoped fade (50 ms) is shorter than the built-in 300 ms.
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('ready'), findsOneWidget);
    expect(find.text('scoped placeholder'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('a MyDelayedBuilder argument overrides the scope', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        defaults: const MyUIDefaults(
          delayedBuilderPlaceholder: Text('scoped placeholder'),
        ),
        MyDelayedBuilder(
          alwaysTransition: true,
          delay: const Duration(milliseconds: 10),
          placeholder: const Text('own placeholder'),
          builder: (context) => const Text('ready'),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('own placeholder'), findsOneWidget);
    expect(find.text('scoped placeholder'), findsNothing);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('ready'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('MyDataHandler uses the scoped widgets unless overridden', (
    tester,
  ) async {
    final handler = MyDataHandler<String>();
    addTearDown(handler.dispose);
    final defaults = MyUIDefaults(
      dataHandler: MyDataHandlerConfig(
        loadingWidget: () => const Text('scoped loading'),
        errorWidget: (error) => Text('scoped error $error'),
        emptyWidget: (message) => Text('scoped empty $message'),
      ),
    );

    await tester.pumpWidget(
      _app(
        defaults: defaults,
        Column(
          children: [
            handler.when(onSuccess: Text.new),
            handler.when(
              onSuccess: Text.new,
              onLoading: () => const Text('own loading'),
            ),
            handler.when(onSuccess: Text.new, useDefaultWidgets: false),
          ],
        ),
      ),
    );
    await tester.pump();
    handler.onEmpty('none');
    await tester.pump();
    expect(find.text('scoped empty none'), findsNWidgets(2));
    expect(find.text('none'), findsOneWidget);

    handler.startLoading();
    await tester.pump();
    expect(find.text('scoped loading'), findsOneWidget);
    expect(find.text('own loading'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    handler.onError('boom');
    await tester.pump();
    expect(find.text('scoped error boom'), findsNWidgets(2));

    handler.onSuccess('hello');
    await tester.pump();
    expect(find.text('hello'), findsNWidgets(3));
    await disposeApp(tester);
  });
}
