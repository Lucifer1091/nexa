import 'dart:async';
import 'dart:math';

/// Called before each retry with the number of the attempt that just ended
/// (1, 2, …), its error (`null` when a result is being retried), and the
/// wait before the next attempt.
typedef MyRetryCallback = void Function(
  int attempt,
  Object? error,
  Duration delay,
);

/// Runs [request] and retries it with exponential back-off.
///
/// A result is retried while [retryIf] returns `true` for it, and an error
/// while [retryOnError] returns `true` for it. Without the matching callback
/// a result is returned and an error is rethrown at once. An error thrown by
/// [retryIf] or [retryOnError] itself is passed on to the caller.
///
/// [cancel] stops further retries: [run] then returns the last result, or
/// rethrows the last error, and [wasCanceled] is `true`.
///
/// ```dart
/// final retry = MyCancelableRetry<Response>(
///   () => client.get(url),
///   retryIf: (res) => res.statusCode >= 500,
///   retryOnError: (error) => error is SocketException,
///   onRetry: (attempt, error, delay) =>
///       logs.warn('Attempt $attempt failed; retrying in $delay'),
/// );
/// final response = await retry.run();
/// ```
final class MyCancelableRetry<T> {
  /// Creates a [MyCancelableRetry] for [request].
  ///
  /// The wait before retry `n` (1, 2, …) is `delayFactor * 2^(n-1)`, capped
  /// at [maxDelay], then varied at random by up to [randomizationFactor]
  /// (never going above [maxDelay]). [random] supplies the variation; pass a
  /// seeded one for repeatable delays.
  ///
  /// Throws an [ArgumentError] when [maxAttempts] is below 1,
  /// [randomizationFactor] is outside 0–1, or a duration is negative.
  MyCancelableRetry(
    this.request, {
    this.retryIf,
    this.retryOnError,
    this.onRetry,
    this.delayFactor = const Duration(milliseconds: 200),
    this.maxDelay = const Duration(seconds: 30),
    this.maxAttempts = 8,
    this.randomizationFactor = 0.25,
    Random? random,
  }) : _random = random ?? Random() {
    if (maxAttempts < 1) {
      throw ArgumentError.value(maxAttempts, 'maxAttempts', 'must be >= 1');
    }
    if (randomizationFactor < 0 || randomizationFactor > 1) {
      throw ArgumentError.value(
        randomizationFactor,
        'randomizationFactor',
        'must be between 0 and 1',
      );
    }
    if (delayFactor.isNegative || maxDelay.isNegative) {
      throw ArgumentError('delayFactor and maxDelay must not be negative');
    }
  }

  /// The operation to run and possibly repeat.
  final FutureOr<T> Function() request;

  /// Whether a result must be retried. `null` never retries a result.
  final FutureOr<bool> Function(T result)? retryIf;

  /// Whether an error thrown by [request] must be retried. `null` never
  /// retries an error.
  final FutureOr<bool> Function(Object error)? retryOnError;

  /// Called before each retry, for logging or metrics.
  final MyRetryCallback? onRetry;

  /// The wait before the first retry; each later wait doubles.
  final Duration delayFactor;

  /// The longest wait between two attempts.
  final Duration maxDelay;

  /// The most calls to [request], including the first one.
  final int maxAttempts;

  /// How much each wait varies at random, from 0 (never) to 1 (up to 100%).
  final double randomizationFactor;

  final Random _random;

  bool _running = false;
  bool _canceled = false;
  bool _wasCanceled = false;
  Timer? _delayTimer;
  Completer<void>? _delay;

  /// `true` while [run] is in progress.
  bool get isRunning => _running;

  /// Whether the last [run] was stopped by [cancel], rather than succeeding,
  /// running out of attempts, or getting an error that isn't retried.
  bool get wasCanceled => _wasCanceled;

  /// Runs [request], retrying as configured, and returns the final result.
  ///
  /// Throws a [StateError] when already running.
  Future<T> run() async {
    if (_running) throw StateError('Already running');
    _running = true;
    _canceled = false;
    _wasCanceled = false;
    try {
      for (var attempt = 1; ; attempt++) {
        T? result;
        Object? error;
        StackTrace? stackTrace;
        try {
          result = await request();
        } catch (e, s) {
          (error, stackTrace) = (e, s);
        }

        // [_canceled] is checked again after every await, since [cancel]
        // may have been called while it was pending.
        var retry = !_canceled && attempt < maxAttempts;
        if (retry) {
          retry = error == null
              ? await retryIf?.call(result as T) ?? false
              : await retryOnError?.call(error) ?? false;
        }
        if (retry && !_canceled) {
          final delay = _delayFor(attempt);
          onRetry?.call(attempt, error, delay);
          await _wait(delay);
        }
        if (!retry || _canceled) {
          _wasCanceled = _canceled;
          if (error != null) Error.throwWithStackTrace(error, stackTrace!);
          return result as T;
        }
      }
    } finally {
      _running = false;
      _canceled = false;
    }
  }

  /// Stops retrying the current [run], which then returns its last result
  /// (or rethrows its last error) without waiting out the current delay.
  ///
  /// A request already in progress isn't interrupted: [run] returns once it
  /// finishes. Does nothing when [run] isn't in progress.
  void cancel() {
    if (!_running) return;
    _canceled = true;
    _delayTimer?.cancel();
    final delay = _delay;
    if (delay != null && !delay.isCompleted) delay.complete();
  }

  Future<void> _wait(Duration duration) {
    final delay = _delay = Completer<void>();
    _delayTimer = Timer(duration, () {
      if (!delay.isCompleted) delay.complete();
    });
    return delay.future.whenComplete(() {
      _delay = null;
      _delayTimer = null;
    });
  }

  Duration _delayFor(int attempt) {
    // Computed in doubles, which can't overflow the way a 64-bit Duration
    // can; very large values become infinity and are capped below.
    final max = maxDelay.inMicroseconds.toDouble();
    final factor = delayFactor.inMicroseconds;
    // A zero factor stays zero (0 * infinity would be NaN).
    final base = factor == 0
        ? 0.0
        : min(factor * pow(2.0, attempt - 1).toDouble(), max);
    // Jitter after the cap, so retries at maxDelay still spread out.
    final jitter = 1 + randomizationFactor * (_random.nextDouble() * 2 - 1);
    return Duration(microseconds: min(base * jitter, max).round());
  }
}
