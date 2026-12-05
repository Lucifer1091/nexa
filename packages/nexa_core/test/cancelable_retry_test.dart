import 'dart:async';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('CancelableRetry', () {
    CancelableRetry<int> counting(
      List<int> calls, {
      int maxAttempts = 8,
      bool Function(int)? retryIf,
      Duration delayFactor = const Duration(milliseconds: 1),
    }) {
      return CancelableRetry<int>(
        () {
          calls.add(calls.length + 1);
          return calls.length;
        },
        retryIf: retryIf ?? (_) => true,
        delayFactor: delayFactor,
        maxDelay: const Duration(milliseconds: 5),
        maxAttempts: maxAttempts,
        randomizationFactor: 0,
      );
    }

    test('returns the first result that does not need a retry', () async {
      final calls = <int>[];
      final retry = counting(calls, retryIf: (v) => v < 3);
      expect(await retry.run(), 3);
      expect(calls, [1, 2, 3]);
      expect(retry.isRunning, isFalse);
    });

    test('does not retry when retryIf is false', () async {
      final calls = <int>[];
      expect(await counting(calls, retryIf: (_) => false).run(), 1);
      expect(calls, hasLength(1));
    });

    test('maxAttempts limits the total number of calls', () async {
      final calls = <int>[];
      expect(await counting(calls, maxAttempts: 3).run(), 3);
      expect(calls, hasLength(3));

      final once = <int>[];
      expect(await counting(once, maxAttempts: 1).run(), 1);
      expect(once, hasLength(1));
    });

    test('supports async request and retryIf', () async {
      var n = 0;
      final retry = CancelableRetry<String>(
        () async => 'try ${++n}',
        retryIf: (v) async => v != 'try 2',
        delayFactor: const Duration(milliseconds: 1),
        randomizationFactor: 0,
      );
      expect(await retry.run(), 'try 2');
    });

    test('isRunning and throws StateError when run twice', () async {
      final calls = <int>[];
      final retry = counting(calls, maxAttempts: 2);
      final future = retry.run();
      expect(retry.isRunning, isTrue);
      expect(retry.run, throwsStateError);
      await future;
      expect(retry.isRunning, isFalse);
    });

    test('cancel during a delay returns the last result', () async {
      final calls = <int>[];
      final r = CancelableRetry<int>(
        () {
          calls.add(1);
          return calls.length;
        },
        retryIf: (_) => true,
        delayFactor: const Duration(seconds: 10),
        maxDelay: const Duration(seconds: 10),
      );
      final future = r.run();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await r.cancel();
      expect(await future.timeout(const Duration(seconds: 1)), 1);
      expect(r.isRunning, isFalse);
    });

    test('cancel during a request stops further retries', () async {
      final gate = Completer<void>();
      var n = 0;
      final retry = CancelableRetry<int>(
        () async {
          n++;
          await gate.future;
          return n;
        },
        retryIf: (_) => true,
        delayFactor: const Duration(milliseconds: 1),
      );
      final future = retry.run();
      await retry.cancel();
      gate.complete();
      expect(await future, 1);
    });

    test('a throwing request propagates and allows running again', () async {
      var shouldThrow = true;
      final retry = CancelableRetry<int>(
        () => shouldThrow ? throw StateError('net') : 5,
        retryIf: (_) => false,
      );
      await expectLater(retry.run(), throwsStateError);
      expect(retry.isRunning, isFalse);
      shouldThrow = false;
      expect(await retry.run(), 5);
    });

    test('delays grow exponentially and are capped by maxDelay', () async {
      final stamps = <int>[];
      final sw = Stopwatch()..start();
      final retry = CancelableRetry<int>(
        () {
          stamps.add(sw.elapsedMilliseconds);
          return stamps.length;
        },
        retryIf: (_) => true,
        delayFactor: const Duration(milliseconds: 5),
        maxDelay: const Duration(milliseconds: 15),
        maxAttempts: 4,
        randomizationFactor: 0,
      );
      await retry.run();
      expect(stamps, hasLength(4));
      // Retry delays: 10 ms, then 20 -> capped to 15, 40 -> 15.
      expect(stamps[1] - stamps[0], greaterThanOrEqualTo(8));
      expect(stamps[3] - stamps[0], greaterThanOrEqualTo(35));
    });
  });

  group('CancelableOperation', () {
    test('fromValue completes and cannot be canceled', () async {
      final op = CancelableOperation.fromValue(3);
      expect(op.isCompleted, isTrue);
      await op.cancel();
      expect(op.isCanceled, isFalse);
      expect(await op.value, 3);
      expect(await op.valueOrCancellation(-1), 3);
    });

    test('fromFuture can be canceled and calls onCancel once', () async {
      var cancels = 0;
      final completer = Completer<int>();
      final op = CancelableOperation.fromFuture(
        completer.future,
        onCancel: () {
          cancels++;
          return 0;
        },
      );
      expect(op.isCompleted, isFalse);
      final orCancel = op.valueOrCancellation(-1);
      await op.cancel();
      await op.cancel();
      expect(op.isCanceled, isTrue);
      expect(cancels, 1);
      expect(await orCancel, -1);
      completer.complete(1);
    });

    test('valueOrCancellation forwards errors', () async {
      final op = CancelableOperation<int>.fromFuture(
        Future<int>.error(StateError('x')),
      );
      await expectLater(op.valueOrCancellation(), throwsStateError);
      await expectLater(op.value, throwsStateError);
    });

    test('then maps value, error and cancellation', () async {
      expect(
        await CancelableOperation.fromValue(2).then((v) => v * 10).value,
        20,
      );

      final errorOp = CancelableOperation<int>.fromFuture(
        Future<int>.error(ArgumentError('e')),
      );
      expect(
        await errorOp.then((v) => 'v', onError: (e, s) => 'handled').value,
        'handled',
      );

      final noHandler = CancelableOperation<int>.fromFuture(
        Future<int>.error(ArgumentError('e')),
      );
      await expectLater(noHandler.then((v) => v).value, throwsArgumentError);

      final pending = CancelableOperation.fromFuture(Completer<int>().future);
      final chained = pending.then((v) => 'v', onCancel: () => 'canceled');
      await pending.cancel();
      expect(await chained.value, 'canceled');

      final pending2 = CancelableOperation.fromFuture(Completer<int>().future);
      final chained2 = pending2.then((v) => v);
      await pending2.cancel();
      expect(chained2.isCanceled, isTrue);
    });

    test('then forwards errors thrown by callbacks', () async {
      final op = CancelableOperation.fromValue(1);
      await expectLater(
        op.then<int>((v) => throw StateError('cb')).value,
        throwsStateError,
      );
      final errorOp = CancelableOperation<int>.fromFuture(
        Future<int>.error(ArgumentError('e')),
      );
      await expectLater(
        errorOp
            .then<int>((v) => v, onError: (e, s) => throw StateError('h'))
            .value,
        throwsStateError,
      );
    });

    test('canceling a chained operation propagates by default', () async {
      final source = CancelableOperation.fromFuture(Completer<int>().future);
      final chained = source.then((v) => v);
      await chained.cancel();
      expect(source.isCanceled, isTrue);

      final source2 = CancelableOperation.fromFuture(Completer<int>().future);
      final chained2 = source2.then((v) => v, propagateCancel: false);
      await chained2.cancel();
      expect(source2.isCanceled, isFalse);
    });

    test('thenOperation on an already canceled operation', () async {
      final source = CancelableOperation.fromFuture(Completer<int>().future);
      await source.cancel();
      final chained = source.thenOperation<String>(
        (v, c) => c.complete('$v'),
        onCancel: (c) => c.complete('was canceled'),
      );
      expect(await chained.value, 'was canceled');
    });

    test('asStream emits the value or error', () async {
      expect(await CancelableOperation.fromValue(4).asStream().toList(), [4]);
      final errorOp = CancelableOperation<int>.fromFuture(
        Future<int>.error(StateError('s')),
      );
      await expectLater(errorOp.asStream().toList(), throwsStateError);
    });

    test('race completes with the first and cancels the rest', () async {
      final slow = CancelableOperation.fromFuture(Completer<int>().future);
      final fast = CancelableOperation.fromValue(1);
      final winner = CancelableOperation.race([slow, fast]);
      expect(await winner.value, 1);
      expect(slow.isCanceled, isTrue);

      final failing = CancelableOperation<int>.fromFuture(
        Future<int>.error(StateError('r')),
      );
      final other = CancelableOperation.fromFuture(Completer<int>().future);
      await expectLater(
        CancelableOperation.race([failing, other]).value,
        throwsStateError,
      );

      expect(() => CancelableOperation.race<int>([]), throwsArgumentError);

      final a = CancelableOperation.fromFuture(Completer<int>().future);
      final b = CancelableOperation.fromFuture(Completer<int>().future);
      await CancelableOperation.race([a, b]).cancel();
      expect(a.isCanceled && b.isCanceled, isTrue);
    });

    test('fromSubscription completes on done, errors and cancels', () async {
      final done = CancelableOperation.fromSubscription(
        Stream<void>.fromIterable([null]).listen(null),
      );
      await done.value;
      expect(done.isCompleted, isTrue);

      final failing = CancelableOperation.fromSubscription(
        Stream<void>.error(StateError('sub')).listen(null),
      );
      await expectLater(failing.value, throwsStateError);

      var canceled = false;
      final controller = StreamController<void>(
        onCancel: () => canceled = true,
      );
      final op = CancelableOperation.fromSubscription(
        controller.stream.listen(null),
      );
      await op.cancel();
      expect(canceled, isTrue);
    });
  });

  group('CancelableCompleter', () {
    test('complete with value and with future', () async {
      final c = CancelableCompleter<int>()..complete(1);
      expect(c.isCompleted, isTrue);
      expect(await c.operation.value, 1);
      expect(() => c.complete(2), throwsStateError);

      final c2 = CancelableCompleter<int>()..complete(Future.value(2));
      expect(await c2.operation.value, 2);

      final c3 = CancelableCompleter<int>()
        ..complete(Future<int>.error(StateError('f')));
      await expectLater(c3.operation.value, throwsStateError);
    });

    test('completeError and completeErrorIfPending', () async {
      final c = CancelableCompleter<int>()..completeError(StateError('e'));
      await expectLater(c.operation.value, throwsStateError);
      expect(() => c.completeError('again'), throwsStateError);
      // No-op once completed.
      c.completeErrorIfPending('ignored', StackTrace.current);

      final c2 = CancelableCompleter<int>()
        ..completeErrorIfPending(ArgumentError('p'), StackTrace.current);
      await expectLater(c2.operation.value, throwsArgumentError);
    });

    test('complete after cancel is ignored', () async {
      final c = CancelableCompleter<int>();
      await c.operation.cancel();
      expect(c.isCanceled, isTrue);
      c.complete(Future.value(1));
      expect(c.operation.isCompleted, isFalse);
    });

    test('completeOperation mirrors another operation', () async {
      final c = CancelableCompleter<int>()
        ..completeOperation(CancelableOperation.fromValue(9));
      expect(await c.operation.value, 9);
      expect(
        () => c.completeOperation(CancelableOperation.fromValue(1)),
        throwsStateError,
      );

      final source = CancelableOperation.fromFuture(Completer<int>().future);
      final c2 = CancelableCompleter<int>()..completeOperation(source);
      await c2.operation.cancel();
      expect(source.isCanceled, isTrue);

      final source3 = CancelableOperation.fromFuture(Completer<int>().future);
      final c3 = CancelableCompleter<int>();
      await c3.operation.cancel();
      c3.completeOperation(source3);
      expect(source3.isCanceled, isTrue);

      final errorSource = CancelableOperation<int>.fromFuture(
        Future<int>.error(StateError('x')),
      );
      final c4 = CancelableCompleter<int>()..completeOperation(errorSource);
      await expectLater(c4.operation.value, throwsStateError);
    });
  });
}
