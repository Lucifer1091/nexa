import 'dart:async';

import './logger.dart';

/// Measures how long code takes to run.
///
/// ```dart
/// final (user, took) = await MyStopwatch.measure(() => api.getUser(id));
///
/// // Logs "getUser took 123.4 ms" through [logs] at debug level.
/// await MyStopwatch.measure(() => api.getUser(id), label: 'getUser');
///
/// final stats = await MyStopwatch.benchmark(() => parse(json), runs: 20);
/// print(stats); // 20 runs: median 1.2 ms, mean 1.3 ms, min 1.1 ms, max 2.0 ms
/// ```
abstract final class MyStopwatch {
  /// Runs [task] and returns its result with the time it took.
  ///
  /// For an async task, the time includes waiting for the event loop, not
  /// just the work itself. If [task] throws, the error reaches the caller.
  ///
  /// With [label], the time is also logged through [logs] at debug level,
  /// as `label took 123.4 ms`, or `label failed after 123.4 ms` when [task]
  /// throws.
  static Future<(T, Duration)> measure<T>(
    FutureOr<T> Function() task, {
    String? label,
  }) async {
    final stopwatch = Stopwatch()..start();
    try {
      final result = await task();
      return (result, _done(stopwatch, label));
    } catch (_) {
      _done(stopwatch, label, failed: true);
      rethrow;
    }
  }

  /// Runs the synchronous [task] and returns its result with the time it
  /// took, without making the caller `await`. See [measure] for [label].
  static (T, Duration) measureSync<T>(T Function() task, {String? label}) {
    final stopwatch = Stopwatch()..start();
    try {
      final result = task();
      return (result, _done(stopwatch, label));
    } catch (_) {
      _done(stopwatch, label, failed: true);
      rethrow;
    }
  }

  /// Runs [task] [warmup] times without timing it, then [runs] times one
  /// after another, and returns statistics on the timed runs.
  ///
  /// Warm-up runs let caches fill and the compiler optimize, so they don't
  /// skew the result. Compare medians: a single slow run, such as one hit by
  /// garbage collection, moves the mean and max but barely the median.
  ///
  /// Throws an [ArgumentError] when [runs] is less than 1 or [warmup] is
  /// negative.
  static Future<MyBenchmark> benchmark(
    FutureOr<void> Function() task, {
    int runs = 10,
    int warmup = 2,
  }) async {
    if (runs < 1) {
      throw ArgumentError.value(runs, 'runs', 'must be at least 1');
    }
    if (warmup < 0) {
      throw ArgumentError.value(warmup, 'warmup', 'must not be negative');
    }
    for (var i = 0; i < warmup; i++) {
      await task();
    }
    final durations = <Duration>[];
    final stopwatch = Stopwatch();
    for (var i = 0; i < runs; i++) {
      stopwatch
        ..reset()
        ..start();
      await task();
      stopwatch.stop();
      durations.add(stopwatch.elapsed);
    }
    return MyBenchmark._(durations);
  }

  static Duration _done(
    Stopwatch stopwatch,
    String? label, {
    bool failed = false,
  }) {
    stopwatch.stop();
    final elapsed = stopwatch.elapsed;
    if (label != null) {
      logs.debug(
        failed
            ? '$label failed after ${formatDuration(elapsed)}'
            : '$label took ${formatDuration(elapsed)}',
      );
    }
    return elapsed;
  }

  /// Formats [duration] for timings: `850 µs`, `123.4 ms` or `2.35 s`.
  static String formatDuration(Duration duration) {
    final us = duration.inMicroseconds;
    if (us.abs() < 1000) return '$us µs';
    if (us.abs() < 1000000) return '${(us / 1000).toStringAsFixed(1)} ms';
    return '${(us / 1000000).toStringAsFixed(2)} s';
  }
}

/// Statistics from [MyStopwatch.benchmark].
final class MyBenchmark {
  MyBenchmark._(List<Duration> durations)
    : durations = List.unmodifiable(durations),
      _sorted = [...durations]..sort();

  /// Each timed run, in the order they ran.
  final List<Duration> durations;

  final List<Duration> _sorted;

  /// The number of timed runs.
  int get runs => durations.length;

  /// The fastest run.
  Duration get min => _sorted.first;

  /// The slowest run.
  Duration get max => _sorted.last;

  /// The average run.
  Duration get mean => Duration(
    microseconds:
        (durations.fold<int>(0, (sum, d) => sum + d.inMicroseconds) / runs)
            .round(),
  );

  /// The middle run, or the average of the two middle runs when [runs] is
  /// even. Less affected by a single slow run than [mean].
  Duration get median {
    final mid = runs ~/ 2;
    if (runs.isOdd) return _sorted[mid];
    return Duration(
      microseconds:
          ((_sorted[mid - 1].inMicroseconds + _sorted[mid].inMicroseconds) / 2)
              .round(),
    );
  }

  /// A one-line summary, such as
  /// `10 runs: median 1.2 ms, mean 1.3 ms, min 1.1 ms, max 2.0 ms`.
  @override
  String toString() {
    String f(Duration d) => MyStopwatch.formatDuration(d);
    return '$runs runs: median ${f(median)}, mean ${f(mean)}, '
        'min ${f(min)}, max ${f(max)}';
  }
}
