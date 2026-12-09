import 'dart:async';

import '../constants/types.dart';

/// de-bounces [run] method calls and runs it only once in given [duration].
/// It will ignore any calls to [run] until [duration] has passed since the
/// last call to [run].
/// It can be used to de-bounce any method calls like search, filter, etc.
final class MyDebouncer {
  /// Allows to create an instance with optional [Duration] with
  /// immediateFirstRun set to false. See [immediateFirstRun] for more details.
  MyDebouncer([Duration? duration])
    : duration = duration ?? const Duration(milliseconds: 300),
      immediateFirstRun = false;

  /// Allows to create an instance with optional [Duration] with
  /// immediateFirstRun set to true. See [immediateFirstRun] for more details.
  MyDebouncer.immediate([Duration? duration])
    : duration = duration ?? const Duration(milliseconds: 300),
      immediateFirstRun = true;

  /// de-bounce period. Default is 300 milliseconds.
  /// It will ignore any calls to [run] until [duration] has passed since the
  /// last call to [run].
  final Duration duration;

  /// Allows to run the first call immediately. Default is false.
  /// If set to true, the first call to [run] will be executed immediately
  /// calling the [action] and then it will wait for [duration] to run the next
  /// call if there's any.
  ///
  /// If set to false, any call to [run] will be ignored until [duration] has
  /// passed since the last call to [run] and then it will run the [action].
  final bool immediateFirstRun;

  Timer? _timer;

  /// Returns true if timer is running and a call is scheduled to run in future
  /// else returns false.
  bool get isRunning => _timer?.isActive ?? false;

  /// Runs [action] after debounced interval.
  /// If [immediateFirstRun] is set to true, it will run the [action]
  /// immediately for the first call and then it will wait for [duration] to
  /// run the next call if there's any.
  ///
  /// This [immediateFirstRun] will override the instance level setting. If
  /// not provided, it will use the instance level setting.
  ///
  /// Returns a [Future] that completes with the result of the [action] call
  /// when it is executed. If [action] is async, it will wait for the
  /// future to complete and then it will complete the returned future.
  ///
  /// Note that returned future will complete with the result of the [action]
  /// call only when it is executed. If the [action] is not executed due to
  /// debouncing, the returned future will not complete.
  Future<R> run<R>(FutureOrCallback<R> action, {bool? immediateFirstRun}) {
    immediateFirstRun ??= this.immediateFirstRun;

    final completer = Completer<R>();

    if (immediateFirstRun && !isRunning) {
      // Execute the action immediately and cancel the previous timer if any!
      _timer?.cancel();
      // fake timer to prevent immediate call on next run.
      _timer = Timer(duration, () {});
      return _runAction<R>(action, completer);
    }

    _timer?.cancel();
    _timer = Timer(duration, () => _runAction<R>(action, completer));

    return completer.future;
  }

  Future<R> _runAction<R>(FutureOrCallback<R> action, Completer<R> completer) {
    final FutureOr<R> result;
    try {
      result = action();
    } catch (e, s) {
      completer.completeError(e, s);
      return completer.future;
    }

    if (result is Future<R>) {
      // action is async and returns a future. Wait for the future to complete
      // and then complete the completer.
      unawaited(
        result
            .then((result) => completer.complete(result))
            .catchError(completer.completeError),
      );
      return completer.future;
    }

    // action is sync and returns a value.
    completer.complete(result);
    return completer.future;
  }

  /// alias for [run]. This also makes it so that you can use the instance
  /// as a function.
  ///
  /// e.g.
  /// ```dart
  /// final debouncer = DeBouncer();
  /// debouncer(() async {
  ///   // your action here
  ///   print('debounced action');
  /// });
  /// ```
  ///
  /// Returns a [Future] that completes with the result of the [action] call
  /// when it is executed. See [run] for more details.
  Future<R> call<R>(FutureOrCallback<R> action) => run<R>(action);

  /// Allows to cancel current timer.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Runs an action at most once per [duration].
///
/// The first call opens a throttle window of [duration]. With
/// [immediateFirstRun] its action runs at the start of the window (leading
/// edge); without it the action runs when the window ends (trailing edge).
/// Calls made while a window is open are ignored and the future they return
/// never completes.
final class MyThrottler {
  /// Creates a [MyThrottler] with a throttle window of [duration].
  ///
  /// [duration] defaults to 300 milliseconds. If [immediateFirstRun] is `true`,
  /// the call that opens a window runs immediately; otherwise it runs when
  /// the window ends.
  MyThrottler([Duration? duration, this.immediateFirstRun = false])
    : duration = duration ?? const Duration(milliseconds: 300);

  /// Creates a [MyThrottler] whose calls run immediately when they open a
  /// window.
  ///
  /// [duration] defaults to 300 milliseconds.
  MyThrottler.immediate([Duration? duration])
    : duration = duration ?? const Duration(milliseconds: 300),
      immediateFirstRun = true;

  /// The throttle window.
  final Duration duration;

  /// Whether the call that opens a window runs immediately (`true`) or when
  /// the window ends (`false`, the default).
  final bool immediateFirstRun;

  Timer? _timer;
  bool _isAvailable = true;

  /// Returns true while a throttle window is open.
  bool get isRunning => _timer?.isActive ?? false;

  /// Runs [action] unless a throttle window is open.
  ///
  /// If no window is open, this call opens one and [action] runs immediately
  /// when [immediateFirstRun] is `true`, or when the window closes otherwise.
  /// The [immediateFirstRun] argument overrides the instance setting for this
  /// call.
  ///
  /// Returns a [Future] that completes with the result (or error) of [action]
  /// once it has run. If the call is throttled, or [cancel] is called before
  /// a trailing action runs, the returned future never completes.
  Future<R> run<R>(FutureOrCallback<R> action, {bool? immediateFirstRun}) {
    immediateFirstRun ??= this.immediateFirstRun;
    final completer = Completer<R>();

    // If throttled, return a future that never completes.
    if (!_isAvailable) return completer.future;

    _isAvailable = false;
    if (immediateFirstRun) {
      _timer = Timer(duration, () {
        _isAvailable = true;
      });
      unawaited(_runAction<R>(action, completer));
    } else {
      _timer = Timer(duration, () {
        _isAvailable = true;
        unawaited(_runAction<R>(action, completer));
      });
    }
    return completer.future;
  }

  Future<void> _runAction<R>(
    FutureOrCallback<R> action,
    Completer<R> completer,
  ) async {
    try {
      final result = await action();
      completer.complete(result);
    } catch (e, s) {
      completer.completeError(e, s);
    }
  }

  /// alias for [run]. This also makes it so that you can use the instance
  /// as a function.
  ///
  /// e.g.
  /// ```dart
  /// final throttler = MyThrottler();
  /// throttler(() async {
  ///   // your action here
  ///   print('throttled action');
  /// });
  /// ```
  ///
  /// Returns a [Future] that completes with the result of the [action] call
  /// when it is executed. See [run] for more details.
  Future<R> call<R>(FutureOrCallback<R> action) => run<R>(action);

  /// Closes the current throttle window so the next call is not throttled.
  ///
  /// A trailing action that has not run yet is dropped and its future never
  /// completes.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    _isAvailable = true;
  }
}
