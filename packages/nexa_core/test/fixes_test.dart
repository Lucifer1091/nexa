// Regression tests for bugs fixed before the 0.1.0 release.
import 'dart:async';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

const _tick = Duration(milliseconds: 20);

Future<void> _wait([Duration d = const Duration(milliseconds: 40)]) =>
    Future<void>.delayed(d);

void main() {
  group('Throttler.immediateFirstRun', () {
    test('false: the first call runs when the window ends', () async {
      final t = Throttler(_tick);
      final calls = <int>[];
      final first = t.run(() {
        calls.add(1);
        return 1;
      });
      unawaited(t.run(() => calls.add(2)));

      expect(calls, isEmpty, reason: 'not run synchronously');
      await Future<void>.delayed(Duration.zero);
      expect(calls, isEmpty, reason: 'still waiting for the window to end');
      expect(t.isRunning, isTrue);

      expect(await first, 1);
      expect(calls, [1]);
      await _wait();
      expect(calls, [1], reason: 'the throttled call is dropped');
    });

    test('true: the first call runs immediately', () async {
      final t = Throttler.immediate(_tick);
      final calls = <int>[];
      unawaited(t.run(() => calls.add(1)));
      unawaited(t.run(() => calls.add(2)));
      await Future<void>.delayed(Duration.zero);
      expect(calls, [1]);
      expect(t.isRunning, isTrue);
      await _wait();
      expect(calls, [1]);
    });

    test('the per-call argument overrides the instance setting', () async {
      final t = Throttler(_tick);
      final calls = <int>[];
      unawaited(t.run(() => calls.add(1), immediateFirstRun: true));
      await Future<void>.delayed(Duration.zero);
      expect(calls, [1]);
      t.cancel();
    });

    test('cancel drops a pending trailing call', () async {
      final t = Throttler(_tick);
      final calls = <int>[];
      unawaited(t.run(() => calls.add(1)));
      t.cancel();
      await _wait();
      expect(calls, isEmpty);
      expect(t.isRunning, isFalse);
    });
  });

  group('InMemoryCache concurrent fetches', () {
    test('concurrent callers for one key share a single fetch', () async {
      final cache = InMemoryCache<int>(const Duration(seconds: 10));
      var calls = 0;
      final gate = Completer<void>();
      Future<int> load() async {
        calls++;
        await gate.future;
        return 42;
      }

      final a = cache.fetch(load, key: 'k');
      final b = cache.fetch(load, key: 'k');
      final c = cache.fetch(() async => -1, key: 'k');
      gate.complete();

      expect(await Future.wait([a, b, c]), [42, 42, 42]);
      expect(calls, 1);
      expect(await cache.fetch(load, key: 'k'), 42);
      expect(calls, 1);
    });

    test('different keys are fetched independently', () async {
      final cache = InMemoryCache<String>(const Duration(seconds: 10));
      final results = await Future.wait([
        cache.fetch(() async => 'a', key: 'a'),
        cache.fetch(() async => 'b', key: 'b'),
      ]);
      expect(results, ['a', 'b']);
    });

    test('a failed fetch is shared, not cached, and retried', () async {
      final cache = InMemoryCache<int>(const Duration(seconds: 10));
      var calls = 0;
      final gate = Completer<void>();
      Future<int> failing() async {
        calls++;
        await gate.future;
        throw StateError('boom');
      }

      final a = cache.fetch(failing, key: 'k');
      final b = cache.fetch(failing, key: 'k');
      gate.complete();
      await expectLater(a, throwsStateError);
      await expectLater(b, throwsStateError);
      expect(calls, 1);

      expect(await cache.fetch(() async => 7, key: 'k'), 7);
    });

    test('a callback that throws synchronously is not cached', () async {
      final cache = InMemoryCache<int>(const Duration(seconds: 10));
      await expectLater(
        cache.fetch(() => throw StateError('sync'), key: 'k'),
        throwsStateError,
      );
      expect(await cache.fetch(() async => 1, key: 'k'), 1);
    });
  });
}
