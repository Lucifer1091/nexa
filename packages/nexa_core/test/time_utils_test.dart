import 'dart:async';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  const step = Duration(milliseconds: 20);

  group('execution durations', () {
    test('executionDuration measures sync and async tasks', () async {
      var ran = false;
      final sync = await TimeUtils.executionDuration(() => ran = true);
      expect(ran, isTrue);
      expect(sync, lessThan(const Duration(seconds: 1)));

      final async = await TimeUtils.executionDuration(
        () => Future<void>.delayed(step),
      );
      expect(async, greaterThanOrEqualTo(const Duration(milliseconds: 15)));
    });

    test('executionDurations measures each task in order', () async {
      final order = <int>[];
      final durations = await TimeUtils.executionDurations([
        () => order.add(1),
        () async {
          await Future<void>.delayed(step);
          order.add(2);
        },
      ]);
      expect(order, [1, 2]);
      expect(durations, hasLength(2));
      expect(
        durations[1],
        greaterThanOrEqualTo(const Duration(milliseconds: 15)),
      );
    });

    test('compareExecutionTimes returns both durations', () async {
      final (a, b) = await TimeUtils.compareExecutionTimes(
        taskA: () {},
        taskB: () => Future<void>.delayed(step),
      );
      expect(b, greaterThan(a));
    });
  });

  test('throttle runs at most once per interval', () async {
    var calls = 0;
    final throttled =
        TimeUtils.throttle(() => calls++, step) as void Function();
    throttled();
    throttled();
    throttled();
    expect(calls, 1);
    await Future<void>.delayed(step * 2);
    throttled();
    expect(calls, 2);
  });

  test('runPeriodically counts executions until cancelled', () async {
    final counts = <int>[];
    final done = Completer<void>();
    TimeUtils.runPeriodically(
      interval: const Duration(milliseconds: 5),
      onExecute: (timer, count) {
        counts.add(count);
        if (count == 3) {
          timer.cancel();
          done.complete();
        }
      },
    );
    await done.future;
    await Future<void>.delayed(step);
    expect(counts, [1, 2, 3]);
  });

  group('runWithTimeout', () {
    test('returns the value of a fast task', () async {
      expect(await TimeUtils.runWithTimeout(task: () => 42, timeout: step), 42);
      expect(
        await TimeUtils.runWithTimeout(
          task: () async => 'ok',
          timeout: const Duration(seconds: 1),
        ),
        'ok',
      );
    });

    test('propagates task errors', () async {
      await expectLater(
        TimeUtils.runWithTimeout<int>(
          task: () => throw StateError('boom'),
          timeout: step,
        ),
        throwsStateError,
      );
      await expectLater(
        TimeUtils.runWithTimeout<int>(
          task: () async => throw StateError('boom'),
          timeout: step,
        ),
        throwsStateError,
      );
    });

    test('fails with TimeoutException once the timeout elapses', () async {
      final stopwatch = Stopwatch()..start();
      await expectLater(
        TimeUtils.runWithTimeout(
          task: () async {
            await Future<void>.delayed(const Duration(milliseconds: 500));
            return 1;
          },
          timeout: step,
        ),
        throwsA(isA<TimeoutException>()),
      );
      // It must not wait for the slow task to finish.
      expect(stopwatch.elapsed, lessThan(const Duration(milliseconds: 400)));
    });
  });
}
