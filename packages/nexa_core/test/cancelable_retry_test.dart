import 'dart:async';
import 'dart:math';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  group('MyCancelableRetry', () {
    MyCancelableRetry<int> counting(
      List<int> calls, {
      int maxAttempts = 8,
      bool Function(int)? retryIf,
      Duration delayFactor = const Duration(milliseconds: 1),
    }) {
      return MyCancelableRetry<int>(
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
      final retry = MyCancelableRetry<String>(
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
      final r = MyCancelableRetry<int>(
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
      r.cancel();
      expect(await future.timeout(const Duration(seconds: 1)), 1);
      expect(r.isRunning, isFalse);
    });

    test('cancel during a request stops further retries', () async {
      final gate = Completer<void>();
      var n = 0;
      final retry = MyCancelableRetry<int>(
        () async {
          n++;
          await gate.future;
          return n;
        },
        retryIf: (_) => true,
        delayFactor: const Duration(milliseconds: 1),
      );
      final future = retry.run();
      retry.cancel();
      gate.complete();
      expect(await future, 1);
    });

    test('a throwing request propagates and allows running again', () async {
      var shouldThrow = true;
      final retry = MyCancelableRetry<int>(
        () => shouldThrow ? throw StateError('net') : 5,
        retryIf: (_) => false,
      );
      await expectLater(retry.run(), throwsStateError);
      expect(retry.isRunning, isFalse);
      shouldThrow = false;
      expect(await retry.run(), 5);
    });

    test('retryOnError retries thrown errors', () async {
      var n = 0;
      final retry = MyCancelableRetry<int>(
        () => ++n < 3 ? throw StateError('net') : n,
        retryOnError: (e) => e is StateError,
        delayFactor: Duration.zero,
      );
      expect(await retry.run(), 3);

      var m = 0;
      final giveUp = MyCancelableRetry<int>(
        () {
          m++;
          throw StateError('net');
        },
        retryOnError: (_) => true,
        delayFactor: Duration.zero,
        maxAttempts: 2,
      );
      await expectLater(giveUp.run(), throwsStateError);
      expect(m, 2);
    });

    test('rejects invalid settings', () {
      expect(
        () => MyCancelableRetry<int>(() => 1, maxAttempts: 0),
        throwsArgumentError,
      );
      expect(
        () => MyCancelableRetry<int>(() => 1, randomizationFactor: 2),
        throwsArgumentError,
      );
      expect(
        () => MyCancelableRetry<int>(
          () => 1,
          delayFactor: const Duration(seconds: -1),
        ),
        throwsArgumentError,
      );
    });

    test('a cancel while nothing is running does nothing', () async {
      var n = 0;
      final retry = MyCancelableRetry<int>(() => ++n);
      retry.cancel();
      expect(await retry.run(), 1);
      expect(retry.wasCanceled, isFalse);
    });

    test('a cancel during an async retry check skips the delay', () async {
      final check = Completer<bool>();
      final retry = MyCancelableRetry<int>(
        () => 1,
        retryIf: (_) => check.future,
        delayFactor: const Duration(seconds: 30),
      );
      final sw = Stopwatch()..start();
      final running = retry.run();
      await Future<void>.delayed(Duration.zero);
      retry.cancel();
      check.complete(true);
      expect(await running, 1);
      expect(sw.elapsed, lessThan(const Duration(seconds: 5)));
      expect(retry.wasCanceled, isTrue);
    });

    test('wasCanceled tells a cancel from running out of attempts', () async {
      final exhausted = MyCancelableRetry<int>(
        () => 0,
        retryIf: (_) => true,
        delayFactor: Duration.zero,
        maxAttempts: 2,
      );
      expect(await exhausted.run(), 0);
      expect(exhausted.wasCanceled, isFalse);

      late final MyCancelableRetry<int> canceled;
      canceled = MyCancelableRetry<int>(() {
        canceled.cancel();
        return 0;
      }, retryIf: (_) => true);
      expect(await canceled.run(), 0);
      expect(canceled.wasCanceled, isTrue);
    });

    test('onRetry reports each retry with its error and delay', () async {
      final calls = <(int, Object?, Duration)>[];
      var n = 0;
      final retry = MyCancelableRetry<int>(
        () {
          n++;
          if (n == 1) throw const FormatException('x');
          return n;
        },
        retryIf: (v) => v < 3,
        retryOnError: (_) => true,
        onRetry: (a, e, d) => calls.add((a, e, d)),
        delayFactor: const Duration(milliseconds: 1),
        randomizationFactor: 0,
      );
      expect(await retry.run(), 3);
      expect(calls, hasLength(2));
      expect(calls[0].$1, 1);
      expect(calls[0].$2, isA<FormatException>());
      expect(calls[0].$3, const Duration(milliseconds: 1));
      expect(calls[1].$1, 2);
      expect(calls[1].$2, isNull);
      expect(calls[1].$3, const Duration(milliseconds: 2));
    });

    /// Runs a retry that always retries, recording each delay.
    Future<List<Duration>> delaysOf({
      required Duration delayFactor,
      required Duration maxDelay,
      required int maxAttempts,
      Random? random,
      double randomizationFactor = 0.25,
    }) async {
      final delays = <Duration>[];
      await MyCancelableRetry<int>(
        () => 0,
        retryIf: (_) => true,
        onRetry: (_, _, d) => delays.add(d),
        delayFactor: delayFactor,
        maxDelay: maxDelay,
        maxAttempts: maxAttempts,
        random: random,
        randomizationFactor: randomizationFactor,
      ).run();
      return delays;
    }

    test('huge delays are capped instead of overflowing', () async {
      // 2^1100 is infinite as a double; the cap still applies.
      final delays = await delaysOf(
        delayFactor: const Duration(days: 365),
        maxDelay: Duration.zero,
        maxAttempts: 1100,
      );
      expect(delays, hasLength(1099));
      expect(delays.every((d) => d == Duration.zero), isTrue);
    });

    test('jitter still spreads delays at maxDelay, never above it', () async {
      final delays = await delaysOf(
        delayFactor: const Duration(days: 365),
        maxDelay: const Duration(microseconds: 500),
        maxAttempts: 20,
        random: Random(1),
      );
      expect(
        delays.every((d) => d <= const Duration(microseconds: 500)),
        isTrue,
      );
      expect(delays.toSet().length, greaterThan(1));
    });

    test('a seeded random gives repeatable delays', () async {
      Future<List<Duration>> run() => delaysOf(
        delayFactor: const Duration(microseconds: 100),
        maxDelay: const Duration(milliseconds: 1),
        maxAttempts: 6,
        random: Random(42),
      );
      expect(await run(), await run());
    });

    test('a zero delayFactor never produces NaN', () async {
      final delays = await delaysOf(
        delayFactor: Duration.zero,
        maxDelay: const Duration(seconds: 1),
        maxAttempts: 1100,
      );
      expect(delays.every((d) => d == Duration.zero), isTrue);
    });

    test('delays grow exponentially and are capped by maxDelay', () async {
      final stamps = <int>[];
      final sw = Stopwatch()..start();
      final retry = MyCancelableRetry<int>(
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
      // Retry delays: 5 ms, 10 ms, then 20 -> capped to 15.
      expect(stamps[1] - stamps[0], greaterThanOrEqualTo(4));
      expect(stamps[1] - stamps[0], lessThan(10));
      expect(stamps[3] - stamps[0], greaterThanOrEqualTo(28));
    });
  });
}
