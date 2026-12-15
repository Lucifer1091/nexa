import 'package:material_ui/material_ui.dart';

/// A mixin for [State] objects that reacts to app lifecycle changes.
///
/// Override [onChangeLifecycleState] to be notified. The listener is registered
/// in `initState` and removed in `dispose`.
mixin MyLifecycleMixin<T extends StatefulWidget> on State<T> {
  MyLifecycleEventHandler? _lifecycleHandler;

  /// Called when the app lifecycle state changes to [lifecycleState].
  void onChangeLifecycleState(AppLifecycleState lifecycleState) {}

  @override
  void initState() {
    super.initState();

    _lifecycleHandler = MyLifecycleEventHandler.listenLifecycle(
      onChangeState: onChangeLifecycleState,
    );
  }

  @override
  void dispose() {
    final handler = _lifecycleHandler;
    if (handler != null) {
      MyLifecycleEventHandler.unlistenLifecycle(handler);
      _lifecycleHandler = null;
    }
    super.dispose();
  }
}

/// Calls [onChangeState] when the app lifecycle state changes.
///
/// Register one with [listenLifecycle] (or use [MyLifecycleMixin]), and read the
/// app-wide state with [stateCurrent], [statePrevious] and [isPaused].
class MyLifecycleEventHandler extends WidgetsBindingObserver {
  /// Creates a [MyLifecycleEventHandler] that reports changes to [onChangeState].
  MyLifecycleEventHandler({required this.onChangeState});

  /// Called with the new state whenever the app lifecycle state changes.
  final void Function(AppLifecycleState) onChangeState;

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    onChangeState(state);
  }

  /// Creates a [MyLifecycleEventHandler], registers it with the widgets binding
  /// and returns it.
  ///
  /// Pass the result to [unlistenLifecycle] to stop listening.
  static MyLifecycleEventHandler listenLifecycle({
    required void Function(AppLifecycleState) onChangeState,
  }) {
    _LifecycleTracker.ensureInstalled();
    final observer = MyLifecycleEventHandler(onChangeState: onChangeState);
    WidgetsBinding.instance.addObserver(observer);
    return observer;
  }

  /// Stops [observer] from receiving lifecycle changes.
  static void unlistenLifecycle(MyLifecycleEventHandler observer) {
    WidgetsBinding.instance.removeObserver(observer);
  }

  /// The current app lifecycle state, as reported by the binding.
  static AppLifecycleState get stateCurrent =>
      WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;

  /// The state before the last change, tracked since the first handler was
  /// registered.
  static AppLifecycleState get statePrevious =>
      _LifecycleTracker.previous ?? stateCurrent;

  /// Whether the app is hidden or paused.
  static bool get isPaused => stateCurrent.isPause;
}

/// Tracks the previous lifecycle state once for the whole app. The app
/// lifecycle is process-wide, so one observer is enough; individual handlers
/// only receive events and never write shared state.
final class _LifecycleTracker with WidgetsBindingObserver {
  _LifecycleTracker._();

  static _LifecycleTracker? _instance;
  static AppLifecycleState? previous;
  static AppLifecycleState? _last;

  static void ensureInstalled() {
    if (_instance != null) return;
    _last = WidgetsBinding.instance.lifecycleState;
    WidgetsBinding.instance.addObserver(_instance = _LifecycleTracker._());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    previous = _last;
    _last = state;
  }
}

/// Convenience getters for [AppLifecycleState].
extension MyAppLifecycleStateExtension on AppLifecycleState {
  /// Whether this is [AppLifecycleState.inactive].
  bool get isInactive => this == AppLifecycleState.inactive;

  /// Whether this is [AppLifecycleState.hidden] or [AppLifecycleState.paused].
  bool get isPause =>
      [AppLifecycleState.hidden, AppLifecycleState.paused].contains(this);

  /// Whether this is [AppLifecycleState.resumed].
  bool get isResume => [AppLifecycleState.resumed].contains(this);
}
