import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../../overlays/my_overlay_scope.dart';
import './indicators/my_loader_icon.dart';
import './indicators/my_loader_options.dart';
import './my_loader.dart';

/// App-root-scoped controller for loading overlays.
///
/// The overlay is modal while shown: it absorbs pointer events, hides the
/// content below it from screen readers, keeps keyboard focus (so Tab cannot
/// reach the content below and Escape does nothing) and blocks back
/// navigation (Android back, `Navigator.maybePop`) on the route that showed
/// it and on the routes that enclose that route's navigator.
class MyLoadingController {
  OverlayEntry? _entry;
  bool _disposed = false;

  /// Traps focus inside the overlay while it is shown.
  FocusScopeNode? _focusScope;

  /// The focus to restore when the overlay is removed.
  FocusNode? _previousFocus;

  /// Vetoes pops on [_blockedRoutes] while the overlay is shown.
  final _BlockingPopEntry _popEntry = _BlockingPopEntry();

  /// The routes [_popEntry] is registered with.
  final List<ModalRoute<Object?>> _blockedRoutes = [];

  /// The [run] calls currently holding the overlay.
  int _runs = 0;

  /// Whether [show] was called since the last [dismiss].
  bool _shown = false;

  /// Bumped by [dismiss], so [run] calls started before a forced dismiss do
  /// not release a later holder's overlay.
  int _generation = 0;

  /// Whether the overlay is currently shown.
  bool get isShowing => _entry?.mounted ?? false;

  /// Shows a full-screen loading overlay above the root [Overlay].
  ///
  /// Does nothing (apart from keeping the overlay up until [dismiss]) if an
  /// overlay is already showing, and nothing at all if the controller is
  /// disposed. If [child] is null, a [MyLoader] is built from [size], [icon],
  /// [text], [refreshWidget], [textColor] and [axis]; [text] defaults to the
  /// localized "loading" text. The background is dimmed with [opacityColor] at
  /// [opacity] and slightly blurred when [blurBackground] is true.
  /// [semanticsLabel] is announced by screen readers; it defaults to [text]
  /// or the localized "loading" text.
  ///
  /// While shown, back navigation is blocked on the route of [context] and
  /// on the routes enclosing its navigator (see [MyLoadingController]).
  ///
  /// Throws a [FlutterError] if there is no [Overlay] above [context].
  void show(
    BuildContext context, {
    Widget? child,
    MyLoaderSize size = MyLoaderSize.medium,
    MyLoaderIcon? icon,
    String? text,
    Widget? refreshWidget,
    Color? textColor,
    Axis axis = Axis.vertical,
    bool blurBackground = true,
    double opacity = 0.3,
    Color opacityColor = Colors.black,
    String? semanticsLabel,
  }) {
    if (_disposed) return;
    _shown = true;
    _insert(
      context,
      child: child,
      size: size,
      icon: icon,
      text: text,
      refreshWidget: refreshWidget,
      textColor: textColor,
      axis: axis,
      blurBackground: blurBackground,
      opacity: opacity,
      opacityColor: opacityColor,
      semanticsLabel: semanticsLabel,
    );
  }

  void _insert(
    BuildContext context, {
    required Widget? child,
    required MyLoaderSize size,
    required MyLoaderIcon? icon,
    required String? text,
    required Widget? refreshWidget,
    required Color? textColor,
    required Axis axis,
    required bool blurBackground,
    required double opacity,
    required Color opacityColor,
    required String? semanticsLabel,
  }) {
    if (isShowing) return;
    // Drop an entry whose Overlay went away without a dismiss().
    if (_entry != null) _remove();

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      throw FlutterError(
        'MyLoadingController.show requires an Overlay above the context.',
      );
    }

    final translations = MyTranslations.of(context);
    final label = semanticsLabel ?? text ?? translations.loading;
    final focusScope = _focusScope = FocusScopeNode(
      debugLabel: 'MyLoadingOverlay',
    );
    _previousFocus = FocusManager.instance.primaryFocus;
    _entry = OverlayEntry(
      builder: (context) {
        // BlockSemantics is outermost so the routes below this entry drop out
        // of the semantics tree while the overlay is shown.
        return BlockSemantics(
          child: Material(
            type: MaterialType.transparency,
            // Swallow Escape (DismissIntent) so it does not pop the route
            // below.
            child: Actions(
              actions: <Type, Action<Intent>>{DismissIntent: DoNothingAction()},
              child: FocusScope(
                node: focusScope,
                autofocus: true,
                includeSemantics: false,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: blurBackground
                            ? ImageFilter.blur(sigmaX: 1, sigmaY: 1)
                            : ImageFilter.blur(),
                        child: ModalBarrier(
                          dismissible: false,
                          color: opacityColor.withValues(alpha: opacity),
                        ),
                      ),
                    ),
                    Center(
                      child: Semantics(
                        label: label,
                        liveRegion: true,
                        container: true,
                        child: ExcludeSemantics(
                          child:
                              child ??
                              MyLoader(
                                size: size,
                                icon: icon,
                                text: text ?? translations.loading,
                                textColor: textColor,
                                refreshWidget: refreshWidget,
                                axis: axis,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    overlay.insert(_entry!);
    _blockPops(context);
    // Move focus off the content below once the scope is attached.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (identical(_focusScope, focusScope) && focusScope.context != null) {
        focusScope.requestFocus();
      }
    });
  }

  /// Registers [_popEntry] with the route of [context] and with every route
  /// that encloses that route's navigator (nested navigators, e.g. a
  /// go_router ShellRoute), so whichever navigator handles back is blocked.
  void _blockPops(BuildContext context) {
    BuildContext? current = context;
    while (current != null && current.mounted) {
      final route = ModalRoute.of<Object?>(current);
      if (route == null || _blockedRoutes.contains(route)) break;
      route.registerPopEntry(_popEntry);
      _blockedRoutes.add(route);
      current = route.navigator?.context;
    }
  }

  void _unblockPops() {
    for (final route in _blockedRoutes) {
      route.unregisterPopEntry(_popEntry);
    }
    _blockedRoutes.clear();
  }

  /// Removes the overlay if it is showing, also while [run] calls are still
  /// in progress; those then leave it alone when they finish.
  void dismiss() {
    _runs = 0;
    _shown = false;
    _generation++;
    _remove();
  }

  void _remove() {
    _unblockPops();
    final entry = _entry;
    _entry = null;
    final focusScope = _focusScope;
    _focusScope = null;
    final previousFocus = _previousFocus;
    _previousFocus = null;
    if (focusScope != null) {
      final hadFocus = focusScope.hasFocus;
      if (entry?.mounted ?? false) {
        // Dispose once the entry's FocusScope widget has let go of the node.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => focusScope.dispose(),
        );
      } else {
        focusScope.dispose();
      }
      if (hadFocus &&
          previousFocus != null &&
          previousFocus.context != null &&
          previousFocus.canRequestFocus) {
        previousFocus.requestFocus();
      }
    }
    // Remove and dispose even when the entry is no longer mounted (its
    // Overlay was torn down first, e.g. when the app unmounts); otherwise the
    // entry leaks. remove() is safe once the Overlay is gone.
    entry
      ?..remove()
      ..dispose();
  }

  /// Shows the overlay while [future] runs and returns its result.
  ///
  /// The overlay is dismissed when [future] completes, also when it throws,
  /// unless other [run] calls are still in progress or [show] was called; the
  /// last one to finish removes it. If [enabled] is false, no overlay is
  /// shown. The remaining parameters are the
  /// same as for [show].
  Future<T?> run<T>(
    BuildContext context, {
    required Future<T> Function() future,
    bool enabled = true,
    Widget? child,
    MyLoaderSize size = MyLoaderSize.medium,
    MyLoaderIcon? icon,
    String? text,
    Widget? refreshWidget,
    Color? textColor,
    Axis axis = Axis.vertical,
    bool blurBackground = true,
    double opacity = 0.3,
    Color opacityColor = Colors.black,
    String? semanticsLabel,
  }) async {
    final bool holds = enabled && !_disposed;
    final int generation = _generation;
    if (holds) {
      _insert(
        context,
        child: child,
        axis: axis,
        icon: icon,
        refreshWidget: refreshWidget,
        size: size,
        text: text,
        textColor: textColor,
        opacity: opacity,
        opacityColor: opacityColor,
        blurBackground: blurBackground,
        semanticsLabel: semanticsLabel,
      );
      _runs++;
    }

    try {
      return await future();
    } finally {
      if (holds && generation == _generation) {
        _runs--;
        if (_runs == 0 && !_shown) _remove();
      }
    }
  }

  /// Dismisses the overlay and disposes the controller.
  ///
  /// After this, [show] does nothing.
  void dispose() {
    if (_disposed) return;
    dismiss();
    _popEntry.dispose();
    _disposed = true;
  }
}

/// Backwards-friendly facade that resolves the app-scoped controller.
abstract final class MyLoadingOverlay {
  static MyLoadingController _controller(BuildContext context) {
    return MyOverlayScope.of(context).loading;
  }

  /// Shows the loading overlay of the app, see [MyLoadingController.show].
  static void show(
    BuildContext context, {
    Widget? child,
    MyLoaderSize size = MyLoaderSize.medium,
    MyLoaderIcon? icon,
    String? text,
    Widget? refreshWidget,
    Color? textColor,
    Axis axis = Axis.vertical,
    bool blurBackground = true,
    double opacity = 0.3,
    Color opacityColor = Colors.black,
    String? semanticsLabel,
  }) {
    _controller(context).show(
      context,
      child: child,
      size: size,
      icon: icon,
      text: text,
      refreshWidget: refreshWidget,
      textColor: textColor,
      axis: axis,
      blurBackground: blurBackground,
      opacity: opacity,
      opacityColor: opacityColor,
      semanticsLabel: semanticsLabel,
    );
  }

  /// Dismisses the loading overlay of the app, see
  /// [MyLoadingController.dismiss].
  static void dismiss(BuildContext context) {
    _controller(context).dismiss();
  }

  /// Shows the loading overlay while [future] runs and returns its result, see
  /// [MyLoadingController.run].
  static Future<T?> async<T>(
    BuildContext context, {
    required Future<T> Function() future,
    bool enabled = true,
    Widget? child,
    MyLoaderSize size = MyLoaderSize.medium,
    MyLoaderIcon? icon,
    String? text,
    Widget? refreshWidget,
    Color? textColor,
    Axis axis = Axis.vertical,
    bool blurBackground = true,
    double opacity = 0.3,
    Color opacityColor = Colors.black,
    String? semanticsLabel,
  }) {
    return _controller(context).run(
      context,
      future: future,
      enabled: enabled,
      child: child,
      size: size,
      icon: icon,
      text: text,
      refreshWidget: refreshWidget,
      textColor: textColor,
      axis: axis,
      blurBackground: blurBackground,
      opacity: opacity,
      opacityColor: opacityColor,
      semanticsLabel: semanticsLabel,
    );
  }
}

/// A [PopEntry] that refuses every pop while it is registered.
class _BlockingPopEntry extends PopEntry<Object?> {
  final ValueNotifier<bool> _canPop = ValueNotifier<bool>(false);

  @override
  ValueListenable<bool> get canPopNotifier => _canPop;

  void dispose() => _canPop.dispose();
}
