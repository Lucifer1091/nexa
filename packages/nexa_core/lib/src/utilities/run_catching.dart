import 'dart:async';

import './logger.dart';

/// Runs [action] and returns its result, or `null` when it throws an
/// [Exception].
///
/// - [onError] returns a fallback instead of `null`.
/// - The caught exception is logged through [logs] at warn level, tagged
///   with [label] when given. Pass `log: false` for expected failures, such
///   as parsing user input. [logs] only prints in debug builds by default.
///
/// Only [Exception]s are caught. Errors that point to a bug, such as a
/// [TypeError] or [StateError], still reach the caller, and so does anything
/// [onError] throws, or a thrown object that isn't an [Exception] (some
/// packages throw plain strings).
///
/// When `T` is nullable, a `null` result and a caught exception look the
/// same. Use `Either.tryCatch` or `Either.catchError` when you need to know
/// whether it failed, or need the error itself.
///
/// [action] must not return a [Future]: its errors would escape the `try`.
/// Use [runCatchingAsync] or [MyFutureCatching.orNull] for async work; debug
/// builds fail an assertion when a [Future] is returned.
///
/// ```dart
/// runCatching(() => int.parse('123')); // 123
/// runCatching(() => int.parse('abc')); // null, and a logged warning
/// runCatching(() => int.parse(input), onError: (e, s) => 0, log: false);
/// ```
T? runCatching<T>(
  T Function() action, {
  T? Function(Exception error, StackTrace stackTrace)? onError,
  String? label,
  bool log = true,
}) {
  final T result;
  try {
    result = action();
  } on Exception catch (error, stackTrace) {
    if (log) _logCaught(error, stackTrace, label);
    return onError?.call(error, stackTrace);
  }
  assert(() {
    if (result is! Future) return true;
    result.ignore(); // The assertion below reports the mistake instead.
    return false;
  }(), 'runCatching cannot catch errors from a Future; use runCatchingAsync');
  return result;
}

/// Awaits [action] and returns its result, or `null` when it throws an
/// [Exception].
///
/// Works like [runCatching]: [onError] can return a fallback, caught
/// exceptions are logged unless `log` is `false`, and errors that aren't
/// [Exception]s, as well as anything [onError] throws, reach the caller.
///
/// ```dart
/// final user = await runCatchingAsync(() => api.fetchUser(id));
/// final count = await runCatchingAsync(
///   () => api.count(),
///   onError: (e, s) => 0,
///   label: 'count',
/// );
/// ```
Future<T?> runCatchingAsync<T>(
  FutureOr<T> Function() action, {
  FutureOr<T?> Function(Exception error, StackTrace stackTrace)? onError,
  String? label,
  bool log = true,
}) async {
  try {
    return await action();
  } on Exception catch (error, stackTrace) {
    if (log) _logCaught(error, stackTrace, label);
    return onError == null ? null : await onError(error, stackTrace);
  }
}

/// Turns a failed [Future] into `null`, like [runCatchingAsync].
extension MyFutureCatching<T> on Future<T> {
  /// Completes with this future's value, or `null` when it fails with an
  /// [Exception]. The options work as in [runCatchingAsync].
  ///
  /// ```dart
  /// final user = await api.fetchUser(id).orNull();
  /// final count = await api.count().orNull(onError: (e, s) => 0);
  /// ```
  Future<T?> orNull({
    FutureOr<T?> Function(Exception error, StackTrace stackTrace)? onError,
    String? label,
    bool log = true,
  }) =>
      runCatchingAsync<T>(() => this, onError: onError, label: label, log: log);
}

void _logCaught(Exception error, StackTrace stackTrace, String? label) {
  logs.log(
    MyLogLevel.warn,
    label == null ? 'Caught an exception' : '$label failed',
    error: error,
    stackTrace: stackTrace,
  );
}
