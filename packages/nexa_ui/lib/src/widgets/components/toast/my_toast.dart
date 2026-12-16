import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../overlays/my_overlay_scope.dart';
import '../text/my_text.dart';
import './enums/toast_position.dart';
import './models/sliding_toast_setting.dart';
import './models/toast_controller.dart';
import './models/toast_style.dart';
import './views/toast_slider.dart';

part 'my_toast_impl.dart';

/// App-root-scoped owner for toast configuration and overlay entries.
class MyToastController {
  /// Creates a [MyToastController] with a default [setting] and [style].
  ///
  /// Both default to [MyToast.defaultSetting] and [MyToast.defaultStyle].
  MyToastController({
    this._setting = MyToast.defaultSetting,
    this._style = MyToast.defaultStyle,
  });

  MySlidingToastSetting _setting;
  MyToastStyle _style;
  final Set<MyToastHandle> _ownedToasts = <MyToastHandle>{};
  bool _disposed = false;

  /// The default sliding setting used by toasts shown through this controller.
  MySlidingToastSetting get setting => _setting;

  /// The default style used by toasts shown through this controller.
  MyToastStyle get style => _style;

  /// Replaces the default [setting] and [style] when they are not null.
  ///
  /// Does nothing after the controller is disposed.
  void configure({MySlidingToastSetting? setting, MyToastStyle? style}) {
    if (_disposed) return;
    _setting = setting ?? _setting;
    _style = style ?? _style;
  }

  /// Shows a toast with the given [title] and returns a controller to close it.
  ///
  /// The [leading] and [trailing] widgets are shown at the start and end of the
  /// toast. Without [toastSetting] and [toastStyle] the defaults of this
  /// controller are used. [onTapped] is called when the toast is tapped and
  /// [onDisposed] after it is removed.
  ///
  /// The toast is shown in [overlayState], or in the root overlay found from
  /// [context]. When no overlay is found, or the controller is disposed,
  /// nothing is shown and an empty [MyToastHandle] is returned.
  MyToastHandle show({
    required BuildContext context,
    required Widget title,
    OverlayState? overlayState,
    Widget? leading,
    Widget? trailing,
    MySlidingToastSetting? toastSetting,
    MyToastStyle? toastStyle,
    VoidCallback? onDisposed,
    VoidCallback? onTapped,
  }) {
    if (_disposed) return MyToastHandle.empty();

    late final MyToastHandle controller;
    controller = _MyToastImpl.slide(
      title: title,
      context: context,
      overlayState: overlayState,
      leading: leading,
      trailing: trailing,
      toastSetting: toastSetting ?? _setting,
      toastStyle: toastStyle ?? _style,
      onDisposed: () {
        _ownedToasts.remove(controller);
        onDisposed?.call();
      },
      onTapped: onTapped,
    );
    if (controller.id.isNotEmpty) _ownedToasts.add(controller);
    return controller;
  }

  /// Closes every toast that was shown through this controller.
  void closeAll() {
    for (final toast in _ownedToasts.toList(growable: false)) {
      toast.close();
    }
    _ownedToasts.clear();
  }

  /// Closes all toasts and stops this controller from showing new ones.
  void dispose() {
    if (_disposed) return;
    closeAll();
    _disposed = true;
  }
}

/// Shows toast messages that slide in over the app.
///
/// Use [simple], [success], [info], [warning] and [error] for common messages,
/// or [show] with your own widgets. Call [init] once to change the defaults.
///
/// ```dart
/// MyToast.success(context: context, title: 'Saved')
/// ```
class MyToast {
  MyToast._();

  /// Shows a toast with the given [title] and returns a controller to close it.
  ///
  /// The [leading] and [trailing] widgets are shown at the start and end of the
  /// toast. [onTapped] is called when the toast is tapped and [onDisposed]
  /// after it is removed.
  ///
  /// When [context] belongs to an app that provides a toast controller, the
  /// defaults of that controller are used for [toastSetting] and [toastStyle],
  /// otherwise [defaultSetting] and [defaultStyle]. The toast is shown in
  /// [overlayState], or in the root overlay found from [context]. When no
  /// overlay is found, nothing is shown and an empty [MyToastHandle] is
  /// returned.
  static MyToastHandle show({
    required Widget title,
    BuildContext? context,
    OverlayState? overlayState,
    Widget? leading,
    Widget? trailing,
    MySlidingToastSetting? toastSetting,
    MyToastStyle? toastStyle,
    void Function()? onDisposed,
    void Function()? onTapped,
  }) {
    final scopedController = context == null
        ? null
        : MyOverlayScope.maybeOf(context)?.toast;
    if (scopedController != null) {
      return scopedController.show(
        context: context!,
        title: title,
        overlayState: overlayState,
        leading: leading,
        trailing: trailing,
        toastSetting: toastSetting,
        toastStyle: toastStyle,
        onDisposed: onDisposed,
        onTapped: onTapped,
      );
    }

    return _MyToastImpl.slide(
      title: title,
      context: context,
      overlayState: overlayState,
      leading: leading,
      trailing: trailing,
      toastSetting: toastSetting ?? defaultSetting,
      toastStyle: toastStyle ?? defaultStyle,
      onDisposed: onDisposed,
      onTapped: onTapped,
    );
  }

  /// Shows a toast with a [title] and optional [subtitle], without an icon
  /// or progress bar.
  ///
  /// The toast stays for [duration] (3 seconds by default), [action] is shown
  /// at its end and [toastAlignment] sets where it appears.
  static void simple({
    BuildContext? context,
    String? title,
    String? subtitle,
    Duration? duration,
    Widget? action,
    AlignmentGeometry? toastAlignment,
  }) {
    _default(
      context: context,
      title: title,
      subtitle: subtitle,
      duration: duration,
      action: action,
      showProgressBar: false,
      toastAlignment: toastAlignment,
    );
  }

  /// Shows a toast with a success icon and a [title] and optional [subtitle].
  ///
  /// See [simple] for the parameters.
  static void success({
    BuildContext? context,
    String? title,
    String? subtitle,
    Duration? duration,
    Widget? action,
    AlignmentGeometry? toastAlignment,
  }) {
    _default(
      context: context,
      title: title,
      subtitle: subtitle,
      duration: duration,
      action: action,
      icon: LucideIcons.circleCheckBig,
      color: MyColors.success,
      toastAlignment: toastAlignment,
    );
  }

  /// Shows a toast with an info icon and a [title] and optional [subtitle].
  ///
  /// See [simple] for the parameters.
  static void info({
    BuildContext? context,
    String? title,
    String? subtitle,
    Duration? duration,
    Widget? action,
    AlignmentGeometry? toastAlignment,
  }) {
    _default(
      context: context,
      title: title,
      subtitle: subtitle,
      duration: duration,
      action: action,
      icon: LucideIcons.info,
      color: MyColors.blue,
      toastAlignment: toastAlignment,
    );
  }

  /// Shows a toast with a warning icon and a [title] and optional [subtitle].
  ///
  /// See [simple] for the parameters.
  static void warning({
    BuildContext? context,
    String? title,
    String? subtitle,
    Duration? duration,
    Widget? action,
    AlignmentGeometry? toastAlignment,
  }) {
    _default(
      context: context,
      title: title,
      subtitle: subtitle,
      duration: duration,
      action: action,
      icon: LucideIcons.triangleAlert,
      color: MyColors.warning,
      toastAlignment: toastAlignment,
    );
  }

  /// Shows a toast with an error icon and a [title] and optional [subtitle].
  ///
  /// See [simple] for the parameters.
  static void error({
    BuildContext? context,
    String? title,
    String? subtitle,
    Duration? duration,
    Widget? action,
    AlignmentGeometry? toastAlignment,
  }) {
    _default(
      context: context,
      title: title,
      subtitle: subtitle,
      duration: duration,
      action: action,
      icon: LucideIcons.circleX,
      color: MyColors.error,
      toastAlignment: toastAlignment,
    );
  }

  static void _default({
    BuildContext? context,
    String? title,
    String? subtitle,
    Duration? duration,
    Widget? action,
    IconData? icon,
    Color? color,
    bool showProgressBar = true,
    AlignmentGeometry? toastAlignment,
  }) {
    final controller = context == null
        ? null
        : MyOverlayScope.maybeOf(context)?.toast;
    final setting = controller?.setting ?? defaultSetting;
    final style = controller?.style ?? defaultStyle;
    show(
      context: context,
      leading: icon != null
          ? Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Icon(icon, color: color),
            )
          : null,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            MyText(title, style: context?.textTheme.titleSmall),
          if (subtitle != null)
            MyText(subtitle, style: context?.textTheme.bodySmall),
        ],
      ),
      trailing: action,
      toastSetting: setting.copyWith(
        displayDuration: duration,
        showProgressBar: showProgressBar,
        toastAlignment: toastAlignment,
        toastStartPosition: _getStartPosition(
          toastAlignment,
          context == null
              ? TextDirection.ltr
              : Directionality.maybeOf(context) ?? TextDirection.ltr,
        ),
      ),
      toastStyle: style.copyWith(progressBarColor: color),
    );
  }

  /// Closes all toasts that were shown through the toast controller of the app
  /// that contains [context].
  static void closeAll(BuildContext context) {
    MyOverlayScope.of(context).toast.closeAll();
  }

  /// The number of toasts currently registered on [overlayState].
  ///
  /// Toasts unregister when they close, or once their Overlay is torn down.
  @visibleForTesting
  static int debugActiveToastCount(OverlayState overlayState) =>
      _MyToastImpl._activeToastCount(overlayState);

  /// The sliding setting used when no other setting is given.
  ///
  /// Toasts appear at the top center.
  static const MySlidingToastSetting defaultSetting = MySlidingToastSetting(
    toastAlignment: Alignment.topCenter,
    toastStartPosition: MyToastPosition.top,
  );

  /// The style used when no other style is given.
  static const MyToastStyle defaultStyle = MyToastStyle();

  /// Changes the default [setting] and [style] of the toasts of the app that
  /// contains [context].
  ///
  /// Only the values that are not null are replaced.
  static void init({
    required BuildContext context,
    MySlidingToastSetting? setting,
    MyToastStyle? style,
  }) {
    MyOverlayScope.of(context).toast.configure(setting: setting, style: style);
  }

  static MyToastPosition _getStartPosition(
    AlignmentGeometry? align,
    TextDirection textDirection,
  ) {
    if (align == null) return MyToastPosition.top;
    final Alignment resolved = align.resolve(textDirection);
    if (resolved.y > 0) return MyToastPosition.bottom;
    if (resolved.y < 0 || resolved.x == 0) return MyToastPosition.top;
    // A toast centered on a side slides in from that side.
    final bool fromLeft = resolved.x < 0;
    final bool ltr = textDirection == TextDirection.ltr;
    return fromLeft == ltr ? MyToastPosition.start : MyToastPosition.end;
  }
}
