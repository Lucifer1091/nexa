import 'dart:async';

import '../constants/types.dart';

/// The error a [MyDebouncer] or [MyThrottler] call fails with when it was
/// replaced by a newer call or cancelled before it ran.
///
/// Futures that fail with it are marked as handled, so a caller that doesn't
/// await them never sees an unhandled error.
final class MyCallCanceled implements Exception {
  /// Creates a [MyCallCanceled].
  const MyCallCanceled();

  @override
  String toString() =>
      'MyCallCanceled: the call was replaced or cancelled before it ran';
}

void _reject<R>(Completer<R> completer) {
  if (completer.isCompleted) return;
  completer.future.ignore();
  completer.completeError(const MyCallCanceled());
}

Future<R> _rejected<R>() {
  final completer = Completer<R>();
  _reject(completer);
  return completer.future;
}

/// A call waiting to run, with the completer its caller is waiting on.
final class _PendingCall<R> {
  _PendingCall(this._action);

  final FutureOrCallback<R> _action;
  final Completer<R> _completer = Completer<R>();

  Future<R> get future => _completer.future;

  /// Runs the action and completes [future] with its result or error.
  void run() {
    if (!_completer.isCompleted) _completer.complete(Future<R>.sync(_action));
  }

  /// Fails [future] with [MyCallCanceled].
  void cancel() => _reject(_completer);
}

/// Runs only the last of a burst of calls, once [duration] has passed
/// without a new call. Useful for search-as-you-type and similar input.
///
/// Each [run] returns a future. The future of a call that was replaced by a
/// newer one, or dropped by [cancel], fails with [MyCallCanceled].
///
/// ```dart
/// final debouncer = MyDebouncer(const Duration(milliseconds: 300));
/// onChanged: (text) => debouncer.run(() => search(text));
///
/// // Autosave: save at least every 2 s while typing, and on dispose.
/// final saver = MyDebouncer(
///   const Duration(milliseconds: 500),
///   maxWait: const Duration(seconds: 2),
/// );
/// onChanged: (text) => saver.run(() => save(text));
/// void dispose() => saver.flush();
/// ```
final class MyDebouncer {
  /// Creates a debouncer that waits [duration] after the last call before
  /// running it.
  ///
  /// With [maxWait], a waiting call also runs once [maxWait] has passed since
  /// it started waiting, so a steady stream of calls can't delay it forever.
  MyDebouncer(this.duration, {this.maxWait}) : immediateFirstRun = false;

  /// Creates a debouncer that runs the first call of a burst at once, then
  /// behaves like [MyDebouncer.new] until [duration] passes without a call.
  MyDebouncer.immediate(this.duration, {this.maxWait})
    : immediateFirstRun = true;

  /// How long to wait after the last call.
  final Duration duration;

  /// The longest a call waits while new calls keep arriving, or `null` for
  /// no limit.
  final Duration? maxWait;

  /// Whether the first call of a burst runs at once.
  final bool immediateFirstRun;

  Timer? _idle;
  Timer? _maxWait;
  _PendingCall<dynamic>? _pending;

  /// `true` while a call is waiting to run.
  bool get isPending => _pending != null;

  /// `true` while a burst is open: a call is waiting, or less than
  /// [duration] has passed since the last call.
  bool get isActive => _idle?.isActive ?? false;

  /// Schedules [action], replacing any call that hasn't run yet.
  ///
  /// The returned future completes with [action]'s result or error, or
  /// fails with [MyCallCanceled] if this call is replaced or cancelled.
  Future<R> run<R>(FutureOrCallback<R> action) {
    if (immediateFirstRun && !isActive) {
      // Opens the burst, so the next calls within [duration] are debounced.
      _idle = Timer(duration, _onIdle);
      return Future<R>.sync(action);
    }

    _pending?.cancel();
    final call = _pending = _PendingCall<R>(action);
    _idle?.cancel();
    _idle = Timer(duration, _onIdle);
    final maxWait = this.maxWait;
    if (maxWait != null) _maxWait ??= Timer(maxWait, _runPending);
    return call.future;
  }

  /// Same as [run], so the debouncer can be called like a function.
  ///
  /// ```dart
  /// debouncer(() => search(text));
  /// ```
  Future<R> call<R>(FutureOrCallback<R> action) => run<R>(action);

  /// Runs the waiting call now, if there is one, and closes the burst.
  ///
  /// The returned future completes when that call finishes, with its error
  /// if it fails; at once when nothing is waiting.
  Future<void> flush() {
    final pending = _pending;
    _closeBurst();
    _pending = null;
    pending?.run();
    return pending?.future ?? Future<void>.value();
  }

  /// Drops the call that hasn't run yet, whose future fails with
  /// [MyCallCanceled], and closes the burst.
  void cancel() {
    _closeBurst();
    _pending?.cancel();
    _pending = null;
  }

  void _onIdle() {
    _idle = null;
    _runPending();
  }

  /// Runs the waiting call. When [maxWait] triggers this, the burst stays
  /// open, so the next call is still debounced.
  void _runPending() {
    _maxWait?.cancel();
    _maxWait = null;
    final pending = _pending;
    _pending = null;
    pending?.run();
  }

  void _closeBurst() {
    _idle?.cancel();
    _idle = null;
    _maxWait?.cancel();
    _maxWait = null;
  }
}

/// Runs at most one call per [duration].
///
/// * By default the first call opens a window, later calls in the window
///   replace it, and the latest one runs when the window ends.
/// * With [MyThrottler.immediate], the first call runs at once. Calls during
///   the window are dropped, or with `trailing: true` the latest of them
///   runs when the window ends (and opens the next window).
///
/// The future of a call that was replaced, dropped or cancelled fails with
/// [MyCallCanceled].
///
/// ```dart
/// final throttler = MyThrottler.immediate(
///   const Duration(milliseconds: 100),
///   trailing: true, // the final scroll position is never lost
/// );
/// onScroll: (offset) => throttler.run(() => save(offset));
/// ```
final class MyThrottler {
  /// Creates a throttler that runs the latest call at the end of each
  /// [duration] window.
  MyThrottler(this.duration) : immediateFirstRun = false, trailing = true;

  /// Creates a throttler that runs the first call at once and, until
  /// [duration] has passed, drops later calls, or with [trailing] keeps the
  /// latest of them to run when the window ends.
  MyThrottler.immediate(this.duration, {this.trailing = false})
    : immediateFirstRun = true;

  /// The length of each window.
  final Duration duration;

  /// Whether the first call runs at once instead of at the end of the
  /// window.
  final bool immediateFirstRun;

  /// Whether the latest call of a window runs when the window ends. Always
  /// `true` for [MyThrottler.new].
  final bool trailing;

  Timer? _window;
  _PendingCall<dynamic>? _pending;

  /// `true` while a call is waiting for the window to end.
  bool get isPending => _pending != null;

  /// `true` while a window is open.
  bool get isActive => _window?.isActive ?? false;

  /// Runs or schedules [action] as described on [MyThrottler].
  Future<R> run<R>(FutureOrCallback<R> action) {
    if (immediateFirstRun && !isActive) {
      _window = Timer(duration, _onWindowEnd);
      return Future<R>.sync(action);
    }
    if (!trailing) return _rejected<R>();

    _pending?.cancel();
    final call = _pending = _PendingCall<R>(action);
    _window ??= Timer(duration, _onWindowEnd);
    return call.future;
  }

  /// Same as [run], so the throttler can be called like a function.
  Future<R> call<R>(FutureOrCallback<R> action) => run<R>(action);

  /// Runs the waiting call now, if there is one, and closes the window.
  ///
  /// The returned future completes when that call finishes, with its error
  /// if it fails; at once when nothing is waiting.
  Future<void> flush() {
    final pending = _pending;
    _window?.cancel();
    _window = null;
    _pending = null;
    pending?.run();
    return pending?.future ?? Future<void>.value();
  }

  /// Closes the window and drops the call that hasn't run yet; its future
  /// fails with [MyCallCanceled].
  void cancel() {
    _window?.cancel();
    _window = null;
    _pending?.cancel();
    _pending = null;
  }

  void _onWindowEnd() {
    _window = null;
    final pending = _pending;
    _pending = null;
    if (pending == null) return;
    // In immediate mode the trailing call starts the next window, so two
    // calls never run less than [duration] apart.
    if (immediateFirstRun) _window = Timer(duration, _onWindowEnd);
    pending.run();
  }
}
