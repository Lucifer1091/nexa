import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../../overlays/my_overlay_scope.dart';
import './indicators/my_loader_icon.dart';
import './indicators/my_loader_options.dart';
import './my_loader.dart';

/// App-root-scoped controller for loading overlays.
class MyLoadingController {
  OverlayEntry? _entry;
  bool _disposed = false;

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
    _entry = OverlayEntry(
      builder: (context) {
        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: blurBackground
                      ? ImageFilter.blur(sigmaX: 1, sigmaY: 1)
                      : ImageFilter.blur(),
                  child: ColoredBox(
                    color: opacityColor.withValues(alpha: opacity),
                  ),
                ),
              ),
              Center(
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
            ],
          ),
        );
      },
    );
    overlay.insert(_entry!);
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
    final entry = _entry;
    _entry = null;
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
    );
  }
}
