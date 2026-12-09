import 'dart:async';
import 'dart:math';

final _rnd = Random();

/// Utility for wrapping an asynchronous function
/// in automatic retry logic with ability to cancel it.
///
/// Allows to automatically retry request on some condition.
/// Retry logic implemented with exponential back-off,
/// useful when making requests over network.
/// If you don't need to continue retry - you can cancel retry.
/// In such case last result will be returned.
class MyCancelableRetry<T> {
  /// Creates a [MyCancelableRetry] for [request].
  ///
  /// [request] is called again while [retryIf] returns `true` for its result,
  /// at most [maxAttempts] times. Between attempts it waits an exponentially
  /// growing delay, see [delayFactor], [maxDelay] and [randomizationFactor].
  MyCancelableRetry(
    this.request, {
    required this.retryIf,
    this.delayFactor = const Duration(milliseconds: 200),
    this.maxDelay = const Duration(seconds: 30),
    this.maxAttempts = 8,
    this.randomizationFactor = 0.25,
  });

  /// The asynchronous operation to run and possibly repeat.
  final FutureOr<T> Function() request;

  /// Decides whether [request] must be retried for a given result.
  final FutureOr<bool> Function(T) retryIf;

  /// Base of the exponential back-off delay.
  ///
  /// The wait before attempt `n + 1` is `delayFactor * 2^n`, randomized by
  /// [randomizationFactor] and capped at [maxDelay].
  final Duration delayFactor;

  /// Upper bound of the delay between two attempts.
  final Duration maxDelay;

  /// Maximum number of calls to [request], including the first one.
  final int maxAttempts;

  /// Fraction by which each delay is randomly increased or decreased.
  ///
  /// For example `0.25` varies the delay by up to 25% in either direction.
  final double randomizationFactor;

  MyCancelableOperation<dynamic>? _delay;
  bool _running = false;
  bool _canceled = false;

  /// Returns `true` if retry is running.
  bool get isRunning => _running;

  /// Runs request and returns result.
  ///
  /// Will be finished when:
  /// - request returns result, which not satisfies [retryIf] condition, or
  /// - [cancel] is called, or
  /// - [maxAttempts] is reached.
  ///
  /// Throws [StateError] if already running.
  Future<T> run() async {
    if (_running) throw StateError('Already running');
    _running = true;
    _canceled = false;

    var attempts = 0;
    T res;

    try {
      // ignore: literal_only_boolean_expressions
      while (true) {
        res = await request();
        attempts++;
        if (!_canceled && attempts < maxAttempts && await retryIf(res)) {
          final delay = _delay = MyCancelableOperation<void>.fromFuture(
            Future<void>.delayed(_getDelay(attempts)),
          );
          await delay.valueOrCancellation();
          _delay = null;
          if (delay.isCanceled) break;
        } else {
          break;
        }
      }
    } finally {
      _running = false;
    }
    return res;
  }

  /// Cancels retries.
  ///
  /// In such case last result will be returned from [run].
  Future<void> cancel() async {
    _canceled = true;
    await _delay?.cancel();
  }

  Duration _getDelay(int attempt) {
    assert(attempt > 0, 'Attempts must be greater than zero');

    final rndFactor = 1 + randomizationFactor * (_rnd.nextDouble() * 2 - 1);

    // prevent overflows
    final exp = min(attempt, 31);
    final delay = delayFactor * pow(2.0, exp) * rndFactor;
    return delay < maxDelay ? delay : maxDelay;
  }
}

/// An asynchronous operation that can be cancelled.
///
/// The value of this operation is exposed as [value]. When this operation is
/// cancelled, [value] won't complete either successfully or with an error. If
/// [value] has already completed, cancelling the operation does nothing.
class MyCancelableOperation<T> {
  MyCancelableOperation._(this._completer);

  /// Creates a [MyCancelableOperation] with the same result as the [result]
  /// future.
  ///
  /// When this operation is canceled, [onCancel] will be called and any value
  /// or error later produced by [result] will be discarded.
  /// If [onCancel] returns a [Future], it will be returned by [cancel].
  ///
  /// The [onCancel] function will be called synchronously
  /// when the new operation is canceled, and will be called at most once.
  ///
  /// Calling this constructor is equivalent to creating a
  /// [MyCancelableCompleter] and completing it with [result].
  factory MyCancelableOperation.fromFuture(
    Future<T> result, {
    FutureOr<T> Function()? onCancel,
  }) => (MyCancelableCompleter<T>(
    onCancel: onCancel,
  )..complete(result)).operation;

  /// Creates a [MyCancelableOperation] which completes to [value].
  ///
  /// Canceling this operation does nothing.
  ///
  /// Calling this constructor is equivalent to creating a
  /// [MyCancelableCompleter] and completing it with [value].
  factory MyCancelableOperation.fromValue(T value) =>
      (MyCancelableCompleter<T>()..complete(value)).operation;

  /// The completer that produced this operation.
  ///
  /// That completer is canceled when [cancel] is called.
  MyCancelableCompleter<T> _completer;

  /// Creates a [MyCancelableOperation] wrapping [subscription].
  ///
  /// This overrides [StreamSubscription.onDone] and
  /// [StreamSubscription.onError] so that the returned operation will complete
  /// when the subscription completes or emits an error.
  /// When this operation is canceled or when it emits an error, the
  /// subscription will be canceled (unlike
  /// `MyCancelableOperation.fromFuture(subscription.asFuture())`).
  static MyCancelableOperation<void> fromSubscription(
    StreamSubscription<void> subscription,
  ) {
    final completer = MyCancelableCompleter<void>(
      onCancel: subscription.cancel,
    );
    subscription
      ..onDone(completer.complete)
      ..onError((Object error, StackTrace stackTrace) {
        unawaited(
          subscription.cancel().whenComplete(() {
            completer.completeError(error, stackTrace);
          }),
        );
      });
    return completer.operation;
  }

  /// Creates a [MyCancelableOperation] that completes with the value of the first
  /// of [operations] to complete.
  ///
  /// Once any of [operations] completes, its result is forwarded to the
  /// new [MyCancelableOperation] and the rest are cancelled. If the
  /// new operation is cancelled, all the [operations] are cancelled as
  /// well.
  static MyCancelableOperation<T> race<T>(
    Iterable<MyCancelableOperation<T>> operations,
  ) {
    operations = operations.toList();
    if (operations.isEmpty) {
      throw ArgumentError('May not be empty', 'operations');
    }

    var done = false;
    // Note: if one or more of the completers have already completed,
    // they're not actually cancelled by this.
    Future<void> cancelAll() {
      done = true;
      return Future.wait([
        for (final operation in operations)
          if (!operation.isCanceled) operation.cancel(),
      ]);
    }

    final completer = MyCancelableCompleter<T>(onCancel: cancelAll);
    for (final operation in operations) {
      operation.then(
        (value) {
          if (!done) {
            unawaited(
              cancelAll().whenComplete(() => completer.complete(value)),
            );
          }
        },
        onError: (error, stackTrace) {
          if (!done) {
            unawaited(
              cancelAll().whenComplete(
                () => completer.completeError(error, stackTrace),
              ),
            );
          }
        },
        propagateCancel: false,
      );
    }

    return completer.operation;
  }

  /// The result of this operation, if not cancelled.
  ///
  /// This future will not complete if the operation is cancelled.
  /// Use [valueOrCancellation] for a future which completes
  /// both if the operation is cancelled and if it isn't.
  Future<T> get value => _completer._inner?.future ?? Completer<T>().future;

  /// Creates a [Stream] containing the result of this operation.
  ///
  /// This is like `value.asStream()`, but if a subscription to the stream is
  /// canceled, this operation is as well.
  Stream<T> asStream() {
    final controller = StreamController<T>(
      sync: true,
      onCancel: _completer._cancel,
    );

    unawaited(
      _completer._inner?.future.then(
        (value) async {
          controller.add(value);
          await controller.close();
        },
        onError: (Object error, StackTrace stackTrace) async {
          controller.addError(error, stackTrace);
          await controller.close();
        },
      ),
    );
    return controller.stream;
  }

  /// Creates a [Future] that completes when this operation completes *or* when
  /// it's cancelled.
  ///
  /// If this operation completes, this completes to the same result as [value].
  /// If this operation is cancelled, the returned future waits for the future
  /// returned by [cancel], then completes to [cancellationValue].
  Future<T?> valueOrCancellation([T? cancellationValue]) {
    final completer = Completer<T?>.sync();
    unawaited(value.then(completer.complete, onError: completer.completeError));

    unawaited(
      _completer._cancelCompleter?.future.then((_) {
        completer.complete(cancellationValue);
      }, onError: completer.completeError),
    );

    return completer.future;
  }

  /// Creates a new cancelable operation to be completed when this operation
  /// completes normally or as an error, or is cancelled.
  ///
  /// If this operation completes normally the value is passed to [onValue]
  /// and the returned operation is completed with the result.
  ///
  /// If this operation completes as an error, and no [onError] callback is
  /// provided, the returned operation is completed with the same error and
  /// stack trace.
  /// If this operation completes as an error, and an [onError] callback is
  /// provided, the returned operation is completed with the result.
  ///
  /// If this operation is canceled, and no [onCancel] callback is provided,
  /// the returned operation is canceled.
  /// If this operation is canceled, and an [onCancel] callback is provided,
  /// the returned operation is completed with the result.
  ///
  /// At most one of [onValue], [onError], or [onCancel] will be called.
  /// If any of [onValue], [onError], or [onCancel] throw a synchronous error,
  /// or return a `Future` that completes as an error, the error will be
  /// forwarded through the returned operation.
  ///
  /// If the returned operation is canceled before this operation completes or
  /// is canceled, the [onValue], [onError], and [onCancel] callbacks will not
  /// be invoked. If [propagateCancel] is `true` (the default) then this
  /// operation is canceled as well. Pass `false` if there are multiple
  /// listeners on this operation and canceling the [onValue], [onError], and
  /// [onCancel] callbacks should not cancel the other listeners.
  MyCancelableOperation<R> then<R>(
    FutureOr<R> Function(T) onValue, {
    FutureOr<R> Function(Object, StackTrace)? onError,
    FutureOr<R> Function()? onCancel,
    bool propagateCancel = true,
  }) => thenOperation<R>(
    (value, completer) {
      completer.complete(onValue(value));
    },
    onError: onError == null
        ? null
        : (error, stackTrace, completer) {
            completer.complete(onError(error, stackTrace));
          },
    onCancel: onCancel == null
        ? null
        : (completer) {
            completer.complete(onCancel());
          },
    propagateCancel: propagateCancel,
  );

  /// Creates a new cancelable operation to be completed when this operation
  /// completes normally or as an error, or is cancelled.
  ///
  /// If this operation completes normally the value is passed to [onValue]
  /// with a [MyCancelableCompleter] controlling the returned operation.
  ///
  /// If this operation completes as an error, and no [onError] callback is
  /// provided, the returned operation is completed with the same error and
  /// stack trace.
  /// If this operation completes as an error, and an [onError] callback is
  /// provided, the error and stack trace are passed to [onError] with a
  /// [MyCancelableCompleter] controlling the returned operation.
  ///
  /// If this operation is canceled, and no [onCancel] callback is provided,
  /// the returned operation is canceled.
  /// If this operation is canceled, and an [onCancel] callback is provided,
  /// the [onCancel] callback is called with a [MyCancelableCompleter] controlling
  /// the returned operation.
  ///
  /// At most one of [onValue], [onError], or [onCancel] will be called.
  /// If any of [onValue], [onError], or [onCancel] throw a synchronous error,
  /// or return a `Future` that completes as an error, the error will be
  /// forwarded through the returned operation.
  ///
  /// If the returned operation is canceled before this operation completes or
  /// is canceled, the [onValue], [onError], and [onCancel] callbacks will not
  /// be invoked. If [propagateCancel] is `true` (the default) then this
  /// operation is canceled as well. Pass `false` if there are multiple
  /// listeners on this operation and canceling the [onValue], [onError], and
  /// [onCancel] callbacks should not cancel the other listeners.
  MyCancelableOperation<R> thenOperation<R>(
    FutureOr<void> Function(T, MyCancelableCompleter<R>) onValue, {
    FutureOr<void> Function(Object, StackTrace, MyCancelableCompleter<R>)?
    onError,
    FutureOr<void> Function(MyCancelableCompleter<R>)? onCancel,
    bool propagateCancel = true,
  }) {
    final completer = MyCancelableCompleter<R>(
      onCancel: propagateCancel ? _cancelIfNotCanceled : null,
    );

    // if `_completer._inner` completes before `completer` is cancelled
    // call `onValue` or `onError` with the result, and complete `completer`
    // with the result of that call (unless cancelled in the meantime).
    //
    // If `_completer._cancelCompleter` completes (always with a value)
    // before `completer` is cancelled, then call `onCancel` (if supplied)
    // with that that value and complete `completer` with the result of that
    // call (unless cancelled in the meantime).
    //
    // If any of the callbacks throw synchronously, the `completer` is
    // completed with that error.
    //
    // If no `onCancel` is provided, and `_completer._cancelCompleter`
    // completes before `completer` is cancelled,
    // then cancel `cancelCompleter`. (Cancelling twice is safe.)

    unawaited(
      _completer._inner?.future.then<void>(
        (value) async {
          if (completer.isCanceled) return;
          try {
            await onValue(value, completer);
          } catch (error, stack) {
            completer.completeError(error, stack);
          }
        },
        onError: onError == null
            ? completer
                  .completeError // Is ignored if already cancelled.
            : (Object error, StackTrace stack) async {
                if (completer.isCanceled) return;
                try {
                  await onError(error, stack, completer);
                } catch (error2, stack2) {
                  completer.completeErrorIfPending(
                    error2,
                    identical(error, error2) ? stack : stack2,
                  );
                }
              },
      ),
    );
    final cancelForwarder = _CancelForwarder<R>(completer, onCancel);
    if (_completer.isCanceled) {
      unawaited(cancelForwarder._forward());
    } else {
      (_completer._cancelForwarders ??= []).add(cancelForwarder);
    }
    return completer.operation;
  }

  /// Cancels this operation.
  ///
  /// If this operation [isCompleted] or [isCanceled] this call is ignored.
  /// Returns the result of the `onCancel` callback, if one exists.
  Future<void> cancel() => _completer._cancel();

  Future<void>? _cancelIfNotCanceled() => isCanceled ? null : cancel();

  /// Whether this operation has been canceled before it completed.
  bool get isCanceled => _completer._isCanceled;

  /// Whether the result of this operation is ready.
  ///
  /// When ready, the [value] future is completed with the result value
  /// or error, and this operation can no longer be cancelled.
  /// An operation may be complete before the listeners on [value] are invoked.
  bool get isCompleted => _completer._isCompleted;
}

/// A completer for a [MyCancelableOperation].
class MyCancelableCompleter<T> {
  /// Creates a new completer for a [MyCancelableOperation].
  ///
  /// The cancelable [operation] can be completed using
  /// [complete] or [completeError].
  ///
  /// The [_onCancel] function is called if the [operation] is canceled,
  /// by calling [MyCancelableOperation.cancel]
  /// before the operation has completed.
  /// If [_onCancel] returns a [Future],
  /// that future is also returned by [MyCancelableOperation.cancel].
  ///
  /// The [_onCancel] function will be called at most once.
  MyCancelableCompleter({this._onCancel});
  // The cancelable completer is in one of the following states:
  // * Initial:
  //      _inner != null
  //      _cancelCompleter != null
  //      _mayComplete: true
  //
  // * Async-completed: `complete` called with a future while Initial.
  //      _inner != null
  //      _cancelCompleter != null
  //      _mayComplete: false
  //
  // * Completed: `complete` called with a value or `completeError` called
  //     while Initial, or the future passed in Async-completed completes
  //     while AsyncCompleted.
  //      _inner != null
  //      _cancelCompleter == null
  //      _mayComplete: false
  //
  // * Cancelled may-complete: `_cancel` called while Initial.
  //      Allows calling `complete`/`completeError` even if it does nothing.
  //      _inner == null
  //      _cancelCompleter != null
  //      _mayComplete: true
  //
  // * Cancelled can't-complete: `_cancel` called while Async-completed.
  //      _inner == null
  //      _cancelCompleter != null
  //      _mayComplete: false

  /// The completer for the wrapped future.
  ///
  /// At most one of `_inner.future` and `_cancelCompleter.future` will
  /// ever complete.
  /// Set to `null` when when the operation is canceled, because then
  /// it's guaranteed that this completer will never complete.
  Completer<T>? _inner = Completer<T>();

  /// Completed when `cancel` is called.
  ///
  /// At most one of `_inner.future` and `_cancelCompleter.future` will
  /// ever complete.
  /// Set to `null` when [_inner] is completed, because then it's
  /// guaranteed that this completer will never complete.
  Completer<Object?>? _cancelCompleter = Completer<Object?>();

  /// The callback to call if the operation is canceled.
  final FutureOr<void> Function()? _onCancel;

  /// Additional cancellations to forward during cancel.
  ///
  /// When a cancelable operation is chained through `then` or `thenOperation` a
  /// cancellation on the original operation will synchronously cancel the
  /// chained operations.
  List<_CancelForwarder<dynamic>>? _cancelForwarders;

  /// Whether [complete] or [completeError] may still be called.
  ///
  /// Set to false when calling either.
  ///
  /// When completing by calling [complete] with a future,
  /// it's still possible to cancel until the result is actually
  /// available.
  /// You are also allowed to call [complete] or [completeError]
  /// after the operation has been canceled, as long as you only call it once.
  /// It just won't do anything after the operation is cancelled.
  /// This value only guards the calls to [complete] and [completeError].
  bool _mayComplete = true;

  /// The operation controlled by this completer.
  late final operation = MyCancelableOperation<T>._(this);

  /// Whether the [_inner] completer has been completed.
  ///
  /// At this point it's no longer possible to cancel the operation.
  bool get _isCompleted => _cancelCompleter == null;

  /// Whether the completer was canceled before the result was ready.
  ///
  /// At this point, it's no longer possible to complete the operation.
  bool get _isCanceled => _inner == null;

  /// Whether the [complete] or [completeError] have been called.
  ///
  /// Once this completer has been completed with either a result or error,
  /// neither method may be called again.
  ///
  /// If [complete] was called with a [Future] argument, this completer may be
  /// completed before it's [operation] is completed. In that case the
  /// [operation] may still be canceled before the result is available.
  bool get isCompleted => !_mayComplete;

  /// Whether the completer was canceled before the result was ready.
  bool get isCanceled => _isCanceled;

  /// Completes [operation] with [value].
  ///
  /// If [value] is a [Future] the [operation] will complete
  /// with the result of that `Future` once it is available.
  /// In that case [isCompleted] will be `true` before the [operation]
  /// is complete.
  ///
  /// If the type [T] is not nullable [value] may be not be omitted or `null`.
  ///
  /// This method may not be called after either [complete] or [completeError]
  /// has been called once.
  /// The [isCompleted] is true when either of these methods have been called.
  void complete([FutureOr<T>? value]) {
    if (!_mayComplete) throw StateError('Operation already completed');
    _mayComplete = false;

    if (value is! Future<T>) {
      _completeNow()?.complete(value);
      return;
    }

    if (_inner == null) {
      // Make sure errors from [value] aren't top-leveled.
      value.ignore();
      return;
    }

    unawaited(
      value.then(
        (result) {
          _completeNow()?.complete(result);
        },
        onError: (Object error, StackTrace stackTrace) {
          _completeNow()?.completeError(error, stackTrace);
        },
      ),
    );
  }

  /// Makes this [MyCancelableCompleter.operation] complete with the same result
  /// as [result].
  ///
  /// If [propagateCancel] is `true` (the default), and the [operation] of this
  /// completer is canceled before [result] completes, then [result] is also
  /// canceled.
  void completeOperation(
    MyCancelableOperation<T> result, {
    bool propagateCancel = true,
  }) {
    if (!_mayComplete) throw StateError('Already completed');
    _mayComplete = false;
    if (isCanceled) {
      if (propagateCancel) unawaited(result.cancel());
      result.value.ignore();
      return;
    }
    result.then<void>(
      (value) {
        _inner?.complete(
          value,
        ); // _inner is set to null if this.operation is cancelled.
      },
      onError: (error, stack) {
        _inner?.completeError(error, stack);
      },
      onCancel: () {
        unawaited(operation.cancel());
      },
    );
    if (propagateCancel) {
      unawaited(_cancelCompleter?.future.whenComplete(result.cancel));
    }
  }

  /// Completer to use for completing with a result.
  ///
  /// Returns `null` if it's not possible to complete any more.
  /// Sets [_cancelCompleter] to `null` if returning non-`null`.
  Completer<T>? _completeNow() {
    final inner = _inner;
    if (inner == null) return null;
    _cancelCompleter = null;
    return inner;
  }

  /// Completes [operation] with [error] and [stackTrace].
  ///
  /// This method may not be called after either [complete] or [completeError]
  /// has been called once.
  /// The [isCompleted] is true when either of these methods have been called.
  void completeError(Object error, [StackTrace? stackTrace]) {
    if (!_mayComplete) throw StateError('Operation already completed');
    _mayComplete = false;
    _completeNow()?.completeError(error, stackTrace);
  }

  /// Cancels the operation.
  ///
  /// If the operation has already completed, prior to being cancelled,
  /// this method does nothing.
  /// If the operation has already been cancelled, this method returns
  /// the same result as the first call to `_cancel`.
  ///
  /// The result of the operation may only be available some time after
  /// the completer has been completed (using [complete] or [completeError],
  /// which sets [isCompleted] to true) if completed with a [Future].
  /// The completer can be cancelled until the result becomes available,
  /// even if [isCompleted] is true.
  Future<void> _cancel() {
    final cancelCompleter = _cancelCompleter;
    if (cancelCompleter == null) return Future.value();

    if (_inner != null) {
      _inner = null;
      cancelCompleter.complete(_invokeCancelCallbacks());
    }
    return cancelCompleter.future;
  }

  /// Invoke [_onCancel] and forward to other completers in [_cancelForwarders].
  ///
  /// Returns the same value as [_onCancel]. Legacy uses may return a value
  /// despite the signature having `void` return.
  Future<Object?> _invokeCancelCallbacks() async {
    final FutureOr<Object?> toReturn = _onCancel?.call();
    final isFuture = toReturn is Future;
    final cancelFutures = <Future<Object?>>[
      if (isFuture) toReturn,
      ...?_cancelForwarders?.map(_forward).nonNulls,
    ];
    final results = (isFuture && cancelFutures.length == 1)
        ? [await toReturn]
        : cancelFutures.isNotEmpty
        ? await Future.wait(cancelFutures)
        : List<FutureOr<Object?>>.empty();
    return isFuture ? results.first : toReturn;
  }
}

class _CancelForwarder<T> {
  _CancelForwarder(this.completer, this.onCancel);
  final MyCancelableCompleter<T> completer;
  final FutureOr<void> Function(MyCancelableCompleter<T>)? onCancel;

  Future<void>? _forward() {
    if (completer.isCanceled) return null;
    final onCancel = this.onCancel;
    if (onCancel == null) return completer._cancel();
    try {
      final result = onCancel(completer);
      if (result is Future) {
        return result.catchError(completer.completeErrorIfPending);
      }
    } catch (error, stack) {
      completer.completeErrorIfPending(error, stack);
    }
    return null;
  }
}

// Helper function to avoid a closure for  `List<_CancelForwarder>.map`.
Future<void>? _forward(_CancelForwarder<Object?> forwarder) =>
    forwarder._forward();

/// Extra helpers for [MyCancelableCompleter].
extension CancelableCompleterX<T> on MyCancelableCompleter<T> {
  /// Completes this completer with [error] and [stackTrace] unless it is
  /// already completed.
  void completeErrorIfPending(Object error, StackTrace stackTrace) {
    if (isCompleted) return;
    completeError(error, stackTrace);
  }
}
