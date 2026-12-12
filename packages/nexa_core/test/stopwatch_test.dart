import 'dart:async';

import 'package:nexa_core/nexa_core.dart';
import 'package:test/test.dart';

void main() {
  const step = Duration(milliseconds: 20);

  /// Captures what [logs] sends to its sink while [body] runs.
  Future<List<MyLogRecord>> recorded(Future<void> Function() body) async {
    final records = <MyLogRecord>[];
    final saved = MyLogger.sink;
    MyLogger.sink = records.add;
    try {
      await body();
    } finally {
      MyLogger.sink = saved;
    }
    return records;
  }

  group('MyStopwatch.measure', () {
    test('returns the result and the time', () async {
      final (value, took) = await MyStopwatch.measure(() async {
        await Future<void>.delayed(step);
        return 'done';
      });
      expect(value, 'done');
      expect(took, greaterThanOrEqualTo(const Duration(milliseconds: 15)));

      final (sync, _) = await MyStopwatch.measure(() => 42);
      expect(sync, 42);
    });

    test('passes errors on', () async {
      await expectLater(
        MyStopwatch.measure<int>(() async => throw StateError('x')),
        throwsStateError,
      );
    });

    test('label logs the time, or the failure', () async {
      final records = await recorded(() async {
        await MyStopwatch.measure(() => 1, label: 'load');
        await expectLater(
          MyStopwatch.measure<int>(() => throw StateError('x'), label: 'save'),
          throwsStateError,
        );
      });
      expect(records.map((r) => r.level), everyElement(MyLogLevel.debug));
      expect(records[0].message, matches(RegExp(r'^load took \d+')));
      expect(records[1].message, matches(RegExp(r'^save failed after \d+')));
    });

    test('without a label nothing is logged', () async {
      final records = await recorded(() => MyStopwatch.measure(() => 1));
      expect(records, isEmpty);
    });
  });

  group('MyStopwatch.measureSync', () {
    test('returns the result and the time without awaiting', () {
      final (value, took) = MyStopwatch.measureSync(() => 'x' * 3);
      expect(value, 'xxx');
      expect(took, lessThan(const Duration(seconds: 1)));
      expect(
        () => MyStopwatch.measureSync<int>(() => throw StateError('x')),
        throwsStateError,
      );
    });
  });

  group('MyStopwatch.benchmark', () {
    test('runs warm-up and timed runs one after another', () async {
      var calls = 0;
      var running = 0;
      final stats = await MyStopwatch.benchmark(
        () async {
          expect(running, 0, reason: 'never two at once');
          running++;
          calls++;
          await Future<void>.delayed(const Duration(milliseconds: 2));
          running--;
        },
        runs: 5,
        warmup: 3,
      );
      expect(calls, 8);
      expect(stats.runs, 5);
      expect(stats.durations, hasLength(5));
      expect(stats.min, lessThanOrEqualTo(stats.median));
      expect(stats.median, lessThanOrEqualTo(stats.max));
      expect(stats.min, lessThanOrEqualTo(stats.mean));
      expect(stats.mean, lessThanOrEqualTo(stats.max));
      expect(
        stats.toString(),
        matches(RegExp(r'^5 runs: median .+, mean .+, min .+, max .+$')),
      );
    });

    test('rejects invalid settings', () {
      expect(() => MyStopwatch.benchmark(() {}, runs: 0), throwsArgumentError);
      expect(
        () => MyStopwatch.benchmark(() {}, warmup: -1),
        throwsArgumentError,
      );
    });
  });

  test('formatDuration picks a readable unit', () {
    expect(
      MyStopwatch.formatDuration(const Duration(microseconds: 850)),
      '850 µs',
    );
    expect(
      MyStopwatch.formatDuration(const Duration(microseconds: 123400)),
      '123.4 ms',
    );
    expect(
      MyStopwatch.formatDuration(const Duration(milliseconds: 2345)),
      '2.35 s',
    );
  });
}
