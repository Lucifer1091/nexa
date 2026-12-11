import 'dart:async';

/// Runs [action] and returns its result, or `null` when it throws an
/// [Exception].
///
/// Give [onError] to return a fallback instead of `null`. Only [Exception]s
/// are caught: errors that point to a bug, such as a [TypeError] or
/// [StateError], still reach the caller, and so does anything [onError]
/// throws. Use [runCatchingAsync] for asynchronous work.
///
/// ```dart
/// runCatching(() => int.parse('123')); // 123
/// runCatching(() => int.parse('abc')); // null
/// runCatching(() => int.parse('abc'), onError: (e, s) => 0); // 0
/// ```
T? runCatching<T>(
  T Function() action, {
  T? Function(Exception error, StackTrace stackTrace)? onError,
}) {
  try {
    return action();
  } on Exception catch (error, stackTrace) {
    return onError?.call(error, stackTrace);
  }
}

/// Awaits [action] and returns its result, or `null` when it throws an
/// [Exception].
///
/// Works like [runCatching]: [onError] can return a fallback, and errors that
/// aren't [Exception]s, as well as anything [onError] throws, reach the
/// caller.
///
/// ```dart
/// final user = await runCatchingAsync(() => api.fetchUser(id));
/// final count = await runCatchingAsync(
///   () => api.count(),
///   onError: (e, s) => 0,
/// );
/// ```
Future<T?> runCatchingAsync<T>(
  FutureOr<T> Function() action, {
  FutureOr<T?> Function(Exception error, StackTrace stackTrace)? onError,
}) async {
  try {
    return await action();
  } on Exception catch (error, stackTrace) {
    return onError == null ? null : await onError(error, stackTrace);
  }
}
