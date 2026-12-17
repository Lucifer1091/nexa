import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../themes/my_ui_defaults.dart';

/// The state of the data held by a [MyDataHandler].
enum MyDataState {
  /// Data is being fetched or processed.
  loading,

  /// Data was loaded successfully.
  success,

  /// An error occurred while loading data.
  error,

  /// The operation finished but there is no data.
  empty,
}

/// Default loading, error and empty widgets for [MyDataHandler].
///
/// Provide one for a subtree through [MyUIDefaults.dataHandler], usually with
/// `MyUILayer(defaults: ...)`. A widget passed to [MyDataHandler.when] (or
/// another builder) takes precedence over these defaults.
///
/// Example:
/// ```dart
/// MyUILayer(
///   theme: MyColorScheme.fromName('blue'),
///   defaults: MyUIDefaults(
///     dataHandler: MyDataHandlerConfig(
///       loadingWidget: () => const MyLoading(),
///       errorWidget: (error) => Text('Failed: $error'),
///     ),
///   ),
///   child: child,
/// )
/// ```
@immutable
class MyDataHandlerConfig {
  /// Creates a data handler configuration. Each `null` builder falls back to
  /// the built-in default widget.
  const MyDataHandlerConfig({
    this.loadingWidget,
    this.errorWidget,
    this.emptyWidget,
  });

  /// Builds the loading widget, or `null` for a centered
  /// [CircularProgressIndicator].
  final Widget Function()? loadingWidget;

  /// Builds the error widget from the error message, or `null` for a centered
  /// [Text] with the message.
  final Widget Function(String error)? errorWidget;

  /// Builds the empty widget from the empty message, or `null` for a centered
  /// [Text] with the message.
  final Widget Function(String message)? emptyWidget;

  /// Returns a copy with the given builders replaced.
  MyDataHandlerConfig copyWith({
    Widget Function()? loadingWidget,
    Widget Function(String error)? errorWidget,
    Widget Function(String message)? emptyWidget,
  }) {
    return MyDataHandlerConfig(
      loadingWidget: loadingWidget ?? this.loadingWidget,
      errorWidget: errorWidget ?? this.errorWidget,
      emptyWidget: emptyWidget ?? this.emptyWidget,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MyDataHandlerConfig &&
      other.loadingWidget == loadingWidget &&
      other.errorWidget == errorWidget &&
      other.emptyWidget == emptyWidget;

  @override
  int get hashCode => Object.hash(loadingWidget, errorWidget, emptyWidget);
}

/// Holds a value of type [T] together with its loading state, and builds the
/// matching widget for each state.
///
/// The state is one of [MyDataState]. Call [startLoading], [onSuccess],
/// [onError] and [onEmpty] (or [refresh], which calls them for you), and build
/// the UI with [when] or [whenSliverList]. Listeners are notified only when
/// the state or data actually changes.
///
/// The loading, error and empty widgets (built-in, scoped or your own) are
/// wrapped in a live region, so screen readers announce them when they
/// appear. The built-in loading indicator is labelled
/// [MyTranslations.loading].
///
/// Example:
/// ```dart
/// class UserController {
///   final users = MyDataHandler<List<User>>();
///
///   Future<void> loadUsers() => users.refresh(userService.getUsers);
/// }
///
/// // In build:
/// controller.users.when(
///   onSuccess: (users) => UserList(users),
///   onError: (error) => Text(error),
/// );
/// ```
class MyDataHandler<T> extends ChangeNotifier {
  /// Creates a handler, in the [MyDataState.success] state when
  /// [initialData] is given and [MyDataState.empty] otherwise.
  MyDataHandler([T? initialData])
    : _state = initialData != null ? MyDataState.success : MyDataState.empty,
      _data = initialData;

  MyDataState _state;

  T? _data;

  /// The error message in the error state, or the message of the empty state.
  String _errorMessage = '';

  /// Incremented by each [refresh] call, so a slower earlier call cannot
  /// overwrite the result of a later one.
  int _refreshGeneration = 0;

  /// Whether [dispose] has been called.
  bool _disposed = false;

  /// The current state.
  MyDataState get state => _state;

  /// Whether the data is being loaded.
  bool get isLoading => _state == MyDataState.loading;

  /// Whether loading failed.
  bool get hasError => _state == MyDataState.error;

  /// Whether the data loaded successfully and is not `null`.
  bool get hasSuccess => _state == MyDataState.success && _data != null;

  /// Whether there is no data.
  bool get isEmpty => _state == MyDataState.empty;

  /// The current data, or `null` when there is none.
  T? get data => _data;

  /// The error message in the error state, or the custom message passed to
  /// [onEmpty] in the empty state. Empty otherwise.
  String get errorMessage => _errorMessage;

  /// Switches to the loading state and clears the data and error message.
  ///
  /// Does nothing when already loading.
  void startLoading() {
    if (_state != MyDataState.loading) {
      _state = MyDataState.loading;
      _data = null;
      _errorMessage = '';
      notifyListeners();
    }
  }

  /// Switches to the success state with [newData].
  ///
  /// Listeners are notified only when the state or the data changes.
  void onSuccess(T newData) {
    final bool hasChanged = _state != MyDataState.success || _data != newData;
    if (hasChanged) {
      _state = MyDataState.success;
      _data = newData;
      _errorMessage = '';
      notifyListeners();
    }
  }

  /// Switches to the error state with [errorMessage] and clears the data.
  ///
  /// Listeners are notified only when the state or the message changes.
  void onError(String errorMessage) {
    if (_state != MyDataState.error || _errorMessage != errorMessage) {
      _state = MyDataState.error;
      _data = null;
      _errorMessage = errorMessage;
      notifyListeners();
    }
  }

  /// Switches to the empty state with an optional [message] and clears the
  /// data.
  ///
  /// When [message] is empty the default empty widget shows
  /// [MyTranslations.noData]. Listeners are notified only when the state or
  /// the message changes.
  void onEmpty([String message = '']) {
    if (_state != MyDataState.empty || _errorMessage != message) {
      _state = MyDataState.empty;
      _data = null;
      _errorMessage = message;
      notifyListeners();
    }
  }

  /// Builds the widget for the current state and rebuilds it when the state
  /// changes.
  ///
  /// [onSuccess] builds the data. [onLoading], [onError] and [onEmpty]
  /// override the widgets for the other states. When one of them is `null`
  /// and [useDefaultWidgets] is `true`, the matching builder of the nearest
  /// [MyUIDefaults.dataHandler] is used, then a built-in default.
  ///
  /// When [enabled] is `false` and there is data, [onSuccess] is shown
  /// whatever the state.
  Widget when({
    required Widget Function(T data) onSuccess,
    Widget Function()? onLoading,
    Widget Function(String error)? onError,
    Widget Function(String message)? onEmpty,
    bool enabled = true,
    bool useDefaultWidgets = true,
  }) {
    if (!enabled && _data != null) {
      return onSuccess(_data as T);
    }

    return AnimatedBuilder(
      animation: this,
      builder: (BuildContext context, Widget? _) => _buildStateWidget(
        context,
        onSuccess: onSuccess,
        onLoading: onLoading,
        onError: onError,
        onEmpty: onEmpty,
        useDefaultWidgets: useDefaultWidgets,
      ),
    );
  }

  Widget _buildStateWidget(
    BuildContext context, {
    required Widget Function(T data) onSuccess,
    Widget Function()? onLoading,
    Widget Function(String error)? onError,
    Widget Function(String message)? onEmpty,
    bool useDefaultWidgets = true,
  }) {
    switch (_state) {
      case MyDataState.loading:
        return _getLoadingWidget(context, onLoading, useDefaultWidgets);

      case MyDataState.success:
        return _data != null ? onSuccess(_data as T) : const SizedBox.shrink();

      case MyDataState.error:
        return _getErrorWidget(context, onError, useDefaultWidgets);

      case MyDataState.empty:
        return _getEmptyWidget(context, onEmpty, useDefaultWidgets);
    }
  }

  static MyDataHandlerConfig? _defaults(
    BuildContext context,
    bool useDefaultWidgets,
  ) => useDefaultWidgets ? MyUIDefaults.of(context).dataHandler : null;

  /// Local widget, then the scoped default, then a progress indicator.
  Widget _getLoadingWidget(
    BuildContext context,
    Widget Function()? onLoading,
    bool useDefaultWidgets,
  ) {
    if (onLoading != null) {
      return _announced(onLoading());
    }
    final scoped = _defaults(context, useDefaultWidgets)?.loadingWidget;
    if (scoped != null) {
      return _announced(scoped());
    }
    return _announced(
      Center(
        child: CircularProgressIndicator(
          semanticsLabel: MyTranslations.of(context).loading,
        ),
      ),
    );
  }

  /// Marks a loading, error or empty widget as a live region, so screen
  /// readers announce it when it appears or changes.
  static Widget _announced(Widget child) {
    return Semantics(container: true, liveRegion: true, child: child);
  }

  /// Local widget, then the scoped default, then a text.
  Widget _getErrorWidget(
    BuildContext context,
    Widget Function(String error)? onError,
    bool useDefaultWidgets,
  ) {
    if (onError != null) {
      return _announced(onError(_errorMessage));
    }
    final scoped = _defaults(context, useDefaultWidgets)?.errorWidget;
    if (scoped != null) {
      return _announced(scoped(_errorMessage));
    }
    final t = MyTranslations.of(context);
    return _announced(
      Center(
        child: Text(
          _errorMessage.isEmpty
              ? t.error
              : t.errorWithMessage.replaceAll('{message}', _errorMessage),
        ),
      ),
    );
  }

  /// Local widget, then the scoped default, then a text.
  Widget _getEmptyWidget(
    BuildContext context,
    Widget Function(String message)? onEmpty,
    bool useDefaultWidgets,
  ) {
    final message = _errorMessage.isEmpty
        ? MyTranslations.of(context).noData
        : _errorMessage;
    if (onEmpty != null) {
      return _announced(onEmpty(message));
    }
    final scoped = _defaults(context, useDefaultWidgets)?.emptyWidget;
    if (scoped != null) {
      return _announced(scoped(message));
    }
    return _announced(Center(child: Text(message)));
  }

  /// Like [when], but builds a sliver for use in a [CustomScrollView].
  ///
  /// In the success state [itemBuilder] builds a [SliverList] of
  /// [itemCount] items. The other states are wrapped in a
  /// [SliverToBoxAdapter].
  Widget whenSliverList({
    required Widget Function(T data, int index) itemBuilder,
    required int Function(T data) itemCount,
    Widget Function()? onLoading,
    Widget Function(String error)? onError,
    Widget Function(String message)? onEmpty,
    bool enabled = true,
    bool useDefaultWidgets = true,
  }) {
    if (!enabled && _data != null) {
      final int count = itemCount(_data as T);
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) => itemBuilder(_data as T, index),
          childCount: count,
        ),
      );
    }

    return AnimatedBuilder(
      animation: this,
      builder: (BuildContext context, Widget? _) {
        switch (_state) {
          case MyDataState.loading:
            return SliverToBoxAdapter(
              child: _getLoadingWidget(context, onLoading, useDefaultWidgets),
            );

          case MyDataState.success:
            if (_data != null) {
              final int count = itemCount(_data as T);
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) =>
                      itemBuilder(_data as T, index),
                  childCount: count,
                ),
              );
            }
            return const SliverToBoxAdapter(child: SizedBox.shrink());

          case MyDataState.error:
            return SliverToBoxAdapter(
              child: _getErrorWidget(context, onError, useDefaultWidgets),
            );

          case MyDataState.empty:
            return SliverToBoxAdapter(
              child: _getEmptyWidget(context, onEmpty, useDefaultWidgets),
            );
        }
      },
    );
  }

  /// Replaces the data and switches to the success state without going
  /// through the loading state, for example for live updates.
  ///
  /// Listeners are notified only when [newData] differs (by `==`) from the
  /// current data.
  void updateData(T newData) {
    if (_data != newData) {
      _data = newData;
      _state = MyDataState.success;
      notifyListeners();
    }
  }

  /// Loads new data with [dataFetcher], switching to the loading state first
  /// and to the success or error state when it completes.
  ///
  /// When refresh is called again before an earlier call completes, only the
  /// latest call's result is applied. Results that arrive after [dispose] are
  /// ignored.
  ///
  /// Example:
  /// ```dart
  /// await userHandler.refresh(() => userService.getUsers());
  /// ```
  Future<void> refresh(Future<T> Function() dataFetcher) async {
    final generation = ++_refreshGeneration;
    startLoading();
    try {
      final T newData = await dataFetcher();
      if (_disposed || generation != _refreshGeneration) return;
      onSuccess(newData);
    } catch (error) {
      if (_disposed || generation != _refreshGeneration) return;
      onError(error.toString());
    }
  }

  /// Clears the data and error message and switches to the empty state.
  void clear() {
    _state = MyDataState.empty;
    _data = null;
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _data = null;
    super.dispose();
  }
}

/// List helpers for a [MyDataHandler] whose data is a [List].
///
/// Example:
/// ```dart
/// final names = MyDataHandler<List<String>>();
///
/// names.whenList(
///   onSuccess: (list) => ListView(children: [for (final n in list) Text(n)]),
///   onEmptyList: (message) => const Text('No names yet'),
/// );
/// ```
extension MyDataHandlerList<T extends List<R>, R> on MyDataHandler<T> {
  /// Whether the data is `null` or an empty list.
  bool get isListEmpty => _data?.isEmpty ?? true;

  /// The length of the list, or 0 when there is no data.
  int get listLength => _data?.length ?? 0;

  /// Like [MyDataHandler.when], but a successful load of an empty list shows
  /// the empty state too.
  ///
  /// [onEmptyList] builds the empty state (for both an empty list and the
  /// empty state). When it is `null`, the scoped default or a centered text
  /// with the message is shown.
  Widget whenList({
    required Widget Function(T data) onSuccess,
    Widget Function()? onLoading,
    Widget Function(String error)? onError,
    Widget Function(String message)? onEmptyList,
    bool enabled = true,
    bool useDefaultWidgets = true,
  }) {
    return when(
      enabled: enabled,
      useDefaultWidgets: useDefaultWidgets,
      onSuccess: (T data) {
        if (data.isEmpty) {
          // A successful load of an empty list shows the empty state too.
          return Builder(
            builder: (context) =>
                _getEmptyWidget(context, onEmptyList, useDefaultWidgets),
          );
        }
        return onSuccess(data);
      },
      onLoading: onLoading,
      onError: onError,
      onEmpty: onEmptyList,
    );
  }
}
