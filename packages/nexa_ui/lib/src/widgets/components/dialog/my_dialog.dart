import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../custom/dismiss_keyboard.dart';
import '../popup/restore_focus.dart';
import './my_draggable_dialog.dart';

/// Shows dialogs on top of the current route.
///
/// The dialog widgets in this folder, such as `MyAlertDialog`, are meant to be
/// the result of the `builder` passed to [show].
///
/// ```dart
/// final result = await MyDialog.show<bool>(
///   context: context,
///   builder: (context) => TextButton(
///     // `context` here belongs to the dialog route, so this pops the dialog.
///     onPressed: () => Navigator.pop(context, true),
///     child: const Text('Hello'),
///   ),
/// );
/// ```
class MyDialog {
  MyDialog._();

  /// The default duration of the dialog transition, 150 milliseconds.
  static const Duration animationDuration = Duration(milliseconds: 150);

  /// Shows a dialog built by [builder] and returns the value it is popped with.
  ///
  /// The future completes with `null` if the dialog is dismissed without a
  /// result. [duration] overrides [animationDuration] and [dialogAnimation]
  /// selects the transition. A [fullscreen] dialog is pushed as a fullscreen
  /// dialog route, and a [draggable] one is wrapped so the user can drag it
  /// around. When [hideSoftKeyboard] is `true` (the default) the keyboard is
  /// closed first, and [barrierDismissible] allows closing by tapping outside.
  ///
  /// [builder] is called with the dialog route's own [BuildContext], so
  /// `Navigator.pop(context)` inside it closes the dialog, and theme and
  /// [MediaQuery] lookups resolve at the dialog's position. The dialog is
  /// pushed onto the root navigator unless [useRootNavigator] is `false`, in
  /// which case it goes on the navigator nearest to [context]. [routeSettings]
  /// is passed to the pushed route.
  ///
  /// The dialog scopes its own semantics and is named by a [MyDialogTitle]
  /// (or the title of the dialog widgets) in it. Keyboard focus stays inside
  /// the dialog and returns to where it was when the dialog closes. Escape
  /// closes the dialog when [barrierDismissible] is `true`. With
  /// [MediaQueryData.disableAnimations] set the transition is skipped.
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    Duration? duration,
    bool fullscreen = false,
    bool draggable = false,
    bool hideSoftKeyboard = true,
    bool barrierDismissible = true,
    MyDialogAnimation dialogAnimation = MyDialogAnimation.scale,
    bool useRootNavigator = true,
    RouteSettings? routeSettings,
  }) async {
    if (hideSoftKeyboard) MyDismissKeyboard.hideKeyboard(context);
    final FocusNode? focusBefore = FocusManager.instance.primaryFocus;

    final T? result = await showGeneralDialog<T>(
      context: context,
      barrierLabel: MyTranslations.of(context).dismiss,
      fullscreenDialog: fullscreen,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      barrierDismissible: barrierDismissible,
      barrierColor: const Color.fromRGBO(0, 0, 0, 0.8),
      transitionDuration: duration ?? animationDuration,
      transitionBuilder: (context, animation, _, child) {
        // With reduced motion the dialog appears without moving.
        if (MediaQuery.disableAnimationsOf(context)) return child;
        Widget? animate;

        if (dialogAnimation != MyDialogAnimation.none) {
          animate = dialogAnimatedWrapperWidget(
            animation: animation,
            dialogAnimation: dialogAnimation,
            textDirection: Directionality.of(context),
            child: child,
          );
        }

        // No FocusScope gated on the animation here: it made the route's own
        // scope take focus on push, so `autofocus` fields (MyInputDialog)
        // never got focus or brought up the keyboard.
        return animate ?? child;
      },
      pageBuilder: (routeContext, _, _) {
        var content = builder(routeContext);

        if (draggable) content = MyDraggableDialog(child: content);

        return content;
      },
    );
    // Focus returns to where it was before the dialog opened.
    restoreFocusAfterPop(focusBefore);
    return result;
  }

  /// Converts degrees to radians.
  static const double degrees2Radians = pi / 180.0;

  /// Converts degrees to radians.
  static double radians(double degrees) => degrees * degrees2Radians;

  /// Widget wrapper for animated dialog transitions.
  ///
  /// [textDirection] decides which physical edge
  /// [MyDialogAnimation.slideStartEnd] and [MyDialogAnimation.slideEndStart]
  /// slide in from; [MyDialog.show] passes the ambient [Directionality].
  static Widget dialogAnimatedWrapperWidget({
    required Animation<double> animation,
    required Widget child,
    required MyDialogAnimation dialogAnimation,
    Curve curve = Curves.easeOut,
    Curve reverseCurve = Curves.easeIn,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    switch (dialogAnimation) {
      // Animation for rotating the dialog.
      case MyDialogAnimation.rotate:
        return Transform.rotate(
          angle: radians(animation.value * 360),
          child: Opacity(
            opacity: animation.value,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );

      // Animation for sliding the dialog from top to bottom.
      case MyDialogAnimation.slideTopBottom:
        final curvedValue = curve.transform(animation.value) - 1.0;

        return Transform(
          transform: Matrix4.translationValues(0, curvedValue * 300, 0),
          child: Opacity(
            opacity: animation.value,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );

      // Animation for scaling the dialog.
      case MyDialogAnimation.scale:
        return _ScaleFadeTransition(
          animation: animation,
          curve: curve,
          reverseCurve: reverseCurve,
          child: child,
        );

      // Animation for sliding the dialog from bottom to top.
      case MyDialogAnimation.slideBottomTop:
        return SlideTransition(
          position: Tween(
            begin: Offset(0, 1),
            end: Offset.zero,
          ).chain(CurveTween(curve: curve)).animate(animation),
          child: Opacity(
            opacity: animation.value,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );

      // Animation for sliding the dialog in from the reading start;
      // SlideTransition mirrors the offset in right-to-left.
      case MyDialogAnimation.slideStartEnd:
        return SlideTransition(
          textDirection: textDirection,
          position: Tween(
            begin: Offset(-1, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: curve)).animate(animation),
          child: Opacity(
            opacity: animation.value,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );

      // Animation for sliding the dialog in from the reading end.
      case MyDialogAnimation.slideEndStart:
        return SlideTransition(
          textDirection: textDirection,
          position: Tween(
            begin: Offset(1, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: curve)).animate(animation),
          child: Opacity(
            opacity: animation.value,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );

      // Default fade animation.
      case MyDialogAnimation.fadeIn:
        return FadeTransition(opacity: animation, child: child);
      case MyDialogAnimation.none:
        return child;
    }
  }
}

/// The transition used when a dialog opens through [MyDialog.show].
enum MyDialogAnimation {
  /// No transition; the dialog appears immediately.
  none,

  /// Scales up from 70% while fading in.
  scale,

  /// Fades in.
  fadeIn,

  /// Rotates a full turn while fading in.
  rotate,

  /// Slides down from above while fading in.
  slideTopBottom,

  /// Slides up from the bottom edge while fading in.
  slideBottomTop,

  /// Slides in from the reading-start edge, moving towards the end, while
  /// fading in (from the left in a left-to-right layout, from the right in
  /// right-to-left).
  slideStartEnd,

  /// Slides in from the reading-end edge, moving towards the start, while
  /// fading in (from the right in a left-to-right layout, from the left in
  /// right-to-left).
  slideEndStart,
}

/// Scales from 70% and fades in. A State owns the [CurvedAnimation]s so they
/// are disposed (a transition builder runs on every frame).
class _ScaleFadeTransition extends StatefulWidget {
  const _ScaleFadeTransition({
    required this.animation,
    required this.curve,
    required this.reverseCurve,
    required this.child,
  });

  final Animation<double> animation;
  final Curve curve;
  final Curve reverseCurve;
  final Widget child;

  @override
  State<_ScaleFadeTransition> createState() => _ScaleFadeTransitionState();
}

class _ScaleFadeTransitionState extends State<_ScaleFadeTransition> {
  late CurvedAnimation _scale;
  late CurvedAnimation _opacity;

  void _create() {
    _scale = CurvedAnimation(
      parent: widget.animation.drive(Tween<double>(begin: 0.7, end: 1)),
      curve: widget.curve,
      reverseCurve: widget.reverseCurve,
    );
    _opacity = CurvedAnimation(parent: widget.animation, curve: widget.curve);
  }

  @override
  void initState() {
    super.initState();
    _create();
  }

  @override
  void didUpdateWidget(_ScaleFadeTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.curve != widget.curve ||
        oldWidget.reverseCurve != widget.reverseCurve) {
      _scale.dispose();
      _opacity.dispose();
      _create();
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: FadeTransition(opacity: _opacity, child: widget.child),
    );
  }
}
