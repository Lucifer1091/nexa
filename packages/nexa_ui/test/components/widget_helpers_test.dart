import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  group('MyFormKeyExtension', () {
    test('a null or detached key is not valid and ignores reset and save', () {
      GlobalKey<FormState>? missing;
      expect(missing.isValid(), isFalse);
      expect(missing.isNotValid(), isTrue);
      expect(missing.validateGranularly(), isNull);
      missing.reset();
      missing.save();

      final detached = GlobalKey<FormState>();
      expect(detached.isValid(), isFalse);
      expect(detached.validateGranularly(), isNull);
    });

    testWidgets('validates, saves and resets the attached form', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      String? saved;
      final controller = TextEditingController(text: 'abc');
      addTearDown(controller.dispose);
      await pumpApp(
        tester,
        Material(
          child: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              validator: (value) => (value ?? '').isEmpty ? 'required' : null,
              onSaved: (value) => saved = value,
            ),
          ),
        ),
      );

      expect(formKey.isValid(), isTrue);
      expect(formKey.validateGranularly(), isEmpty);
      formKey.save();
      expect(saved, 'abc');

      controller.text = '';
      await tester.pump();
      expect(formKey.isNotValid(), isTrue);
      expect(formKey.validateGranularly(), hasLength(1));

      formKey.reset();
      await tester.pump();
      await disposeApp(tester);
    });
  });

  group('MyGlobalKeyExtension', () {
    test('is null when the key is not attached', () {
      final key = GlobalKey();
      expect(key.offset, isNull);
      expect(key.size, isNull);
      expect(key.rect, isNull);
    });

    testWidgets('reports the global offset, size and rect', (tester) async {
      final key = GlobalKey();
      await pumpApp(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 30, top: 20),
            child: SizedBox(key: key, width: 40, height: 10),
          ),
        ),
        size: const Size(400, 400),
      );
      expect(key.size, const Size(40, 10));
      expect(key.offset, const Offset(30, 20));
      expect(key.rect, const Rect.fromLTWH(30, 20, 40, 10));
      await disposeApp(tester);
    });
  });

  group('MyStateExtension', () {
    testWidgets('safeSetState rebuilds only while mounted', (tester) async {
      final key = GlobalKey<_CounterState>();
      await pumpApp(tester, _Counter(key: key));
      final state = key.currentState!;

      expect(state.safeSetState(() => state.count++), isTrue);
      await tester.pump();
      expect(find.text('1'), findsOneWidget);

      await disposeApp(tester);
      expect(state.safeSetState(() => state.count++), isFalse);
    });
  });

  group('MyFunctionExtension', () {
    testWidgets('schedules callbacks after the frame', (tester) async {
      await pumpApp(tester, const SizedBox());
      var postFrame = 0;
      var endOfFrame = 0;
      var delayed = 0;
      (() => postFrame++).schedulerBinding;
      (() => endOfFrame++).endOfFrame;
      (() => delayed++).widgetBindingWithDelay(
        const Duration(milliseconds: 100),
      );
      expect(postFrame, 0);

      await tester.pump();
      expect(postFrame, 1);
      expect(endOfFrame, 1);
      expect(delayed, 0);

      await tester.pump(const Duration(milliseconds: 100));
      expect(delayed, 1);
      await disposeApp(tester);
    });

    test('catchAll forwards synchronous errors', () async {
      Object? caught;
      await (() => throw StateError('boom')).catchAll((error, _) {
        caught = error;
      });
      expect(caught, isA<StateError>());

      var ran = false;
      await (() => ran = true).catchAll((_, _) => fail('no error expected'));
      expect(ran, isTrue);
    });
  });

  group('MyAsyncSnapshotExtension', () {
    String describe(AsyncSnapshot<int> snapshot) => snapshot.when(
      loading: () => 'loading',
      data: (value, isComplete) => '$value ${isComplete ? 'done' : 'live'}',
      error: (error, _) => 'error $error',
    );

    test('state getters', () {
      expect(const AsyncSnapshot<int>.nothing().isNone, isTrue);
      expect(const AsyncSnapshot<int>.waiting().isWaiting, isTrue);
      expect(
        const AsyncSnapshot<int>.withData(ConnectionState.active, 1).isActive,
        isTrue,
      );
      expect(
        const AsyncSnapshot<int>.withData(ConnectionState.done, 1).isDone,
        isTrue,
      );
    });

    test('when maps every state', () {
      expect(describe(const AsyncSnapshot<int>.waiting()), 'loading');
      expect(
        describe(const AsyncSnapshot<int>.withData(ConnectionState.waiting, 1)),
        '1 live',
      );
      expect(
        describe(const AsyncSnapshot<int>.withData(ConnectionState.active, 2)),
        '2 live',
      );
      expect(
        describe(const AsyncSnapshot<int>.withData(ConnectionState.done, 3)),
        '3 done',
      );
      expect(
        describe(const AsyncSnapshot<int>.withError(ConnectionState.done, 'x')),
        'error x',
      );
      expect(describe(const AsyncSnapshot<int>.nothing()), 'loading');
    });

    test('maybeWhen falls back to loading without a data callback', () {
      const snapshot = AsyncSnapshot<int>.withData(ConnectionState.done, 4);
      expect(
        snapshot.maybeWhen(loading: () => 'loading', error: (_, _) => 'error'),
        'loading',
      );
      expect(
        snapshot.maybeWhen(
          loading: () => 'loading',
          error: (_, _) => 'error',
          data: (value, isComplete) => '$value $isComplete',
        ),
        '4 true',
      );
      expect(
        const AsyncSnapshot<int>.withError(
          ConnectionState.active,
          'x',
        ).maybeWhen(loading: () => 'loading', error: (error, _) => '$error'),
        'x',
      );
    });

    testWidgets('works with a StreamBuilder', (tester) async {
      final controller = StreamController<int>();
      addTearDown(controller.close);
      await pumpApp(
        tester,
        StreamBuilder<int>(
          stream: controller.stream,
          builder: (context, snapshot) => Text(describe(snapshot)),
        ),
      );
      expect(find.text('loading'), findsOneWidget);
      controller.add(5);
      await tester.pump();
      expect(find.text('5 live'), findsOneWidget);
      await disposeApp(tester);
    });
  });
}

class _Counter extends StatefulWidget {
  const _Counter({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => Text('$count');
}
