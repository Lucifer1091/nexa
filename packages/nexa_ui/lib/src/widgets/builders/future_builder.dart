import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../extensions/misc/async.dart';

/// Builds from a [FutureOr], resolving it with a [FutureBuilder] when needed.
///
/// If [future] is a [Future], this behaves like [MyFutureBuilder]. If it is
/// already a value, [onSuccess] is called with it right away, or [onError] (or
/// [inProgress]) when the value is null.
class MyFutureOrBuilder<T> extends StatelessWidget {
  /// Creates a [MyFutureOrBuilder].
  const MyFutureOrBuilder({
    required this.future,
    required this.onSuccess,
    required this.inProgress,
    super.key,
    this.rememberFutureResult = false,
    this.initialData,
    this.onLoading,
    this.onError,
  });

  /// Future to resolve.
  final FutureOr<T> future;

  /// Whether the first future (and so its result) is kept across rebuilds.
  ///
  /// When true, later futures passed by rebuilds are ignored, so a parent
  /// that creates a new future in `build` does not restart the work. Give the
  /// widget a new key to start over with a new future.
  final bool rememberFutureResult;

  /// Widget to display when connected to an asynchronous computation and awaiting interaction.
  final Widget? onLoading;

  /// Widget to display when the asynchronous computation is not done yet.
  final Widget inProgress;

  /// Function to call when the asynchronous computation is done.
  final Widget Function(T snapshotData) onSuccess;

  /// Function to call when the asynchronous computation is done with error.
  /// If no function is passed, whenNotDone() will be used instead
  final Widget Function(Object? error)? onError;

  /// The data that will be used until a non-null [future] has completed.
  ///
  /// See [FutureBuilder] for more info
  final T? initialData;

  @override
  Widget build(BuildContext context) {
    if (future is Future<T>) {
      return MyFutureBuilder<T>(
        future: future as Future<T>,
        initialData: initialData,
        onSuccess: onSuccess,
        inProgress: inProgress,
        onError: onError,
        onLoading: onLoading,
        rememberFutureResult: rememberFutureResult,
      );
    }

    final T? data = AsyncSnapshot.withData(
      ConnectionState.done,
      future as T,
    ).data;

    if (data != null) {
      return onSuccess(data);
    } else {
      return onError?.call(Exception('No Records Found.')) ?? inProgress;
    }
  }
}

/// Builds a widget for each state of a [Future].
///
/// Shows [onLoading] (or [inProgress]) while waiting, [onSuccess] once the
/// future has completed with data, and [onError] (or [inProgress]) when it
/// fails.
class MyFutureBuilder<T> extends StatefulWidget {
  /// Creates a [MyFutureBuilder].
  const MyFutureBuilder({
    required this.future,
    required this.onSuccess,
    required this.inProgress,
    this.rememberFutureResult = false,
    this.initialData,
    this.onLoading,
    this.onError,
    super.key,
  });

  /// Future to resolve.
  final Future<T>? future;

  /// Whether the first future (and so its result) is kept across rebuilds.
  ///
  /// When true, later futures passed by rebuilds are ignored, so a parent
  /// that creates a new future in `build` does not restart the work. Give the
  /// widget a new key to start over with a new future.
  final bool rememberFutureResult;

  /// Widget to display when connected to an asynchronous computation and awaiting interaction.
  final Widget? onLoading;

  /// Widget to display when the asynchronous computation is not done yet.
  final Widget inProgress;

  /// Function to call when the asynchronous computation is done.
  final Widget Function(T snapshotData) onSuccess;

  /// Function to call when the asynchronous computation is done with error.
  /// If no function is passed, whenNotDone() will be used instead
  final Widget Function(Object? error)? onError;

  /// The data that will be used until a non-null [future] has completed.
  ///
  /// See [FutureBuilder] for more info
  final T? initialData;

  @override
  State<MyFutureBuilder<T>> createState() => _MyFutureBuilderState<T>();
}

class _MyFutureBuilderState<T> extends State<MyFutureBuilder<T>> {
  /// The future the [FutureBuilder] resolves.
  ///
  /// With [MyFutureBuilder.rememberFutureResult] the first non-null future is
  /// kept, so a parent that creates a new future on every build does not
  /// restart the work or lose its result.
  Future<T>? _future;

  @override
  void initState() {
    super.initState();
    _future = widget.future;
  }

  @override
  void didUpdateWidget(covariant MyFutureBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.rememberFutureResult || _future == null) {
      _future = widget.future;
    }
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    return FutureBuilder<T>(
      key: ValueKey(future),
      initialData: widget.initialData,
      future: future,
      builder: (context, snapshot) {
        return snapshot.when(
          loading: () => widget.onLoading ?? widget.inProgress,
          // Also shows initialData while the future is pending.
          data: (data, isComplete) => widget.onSuccess(data),
          error: (error, stackTrace) {
            if (widget.onError != null) {
              return widget.onError!(error);
            } else {
              return widget.inProgress;
            }
          },
        );
      },
    );
  }
}
