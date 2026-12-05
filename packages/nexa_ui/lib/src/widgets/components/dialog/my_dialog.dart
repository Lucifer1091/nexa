import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../custom/dismiss_keyboard.dart';
import './my_draggable_dialog.dart';

class MyDialog {
  MyDialog._();

  static const Duration animationDuration = Duration(milliseconds: 150);

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    Duration? duration,
    bool fullscreen = false,
    bool draggable = false,
    bool hideSoftKeyboard = true,
    bool barrierDismissible = true,
    MyDialogAnimation dialogAnimation = MyDialogAnimation.scale,
  }) async {
    if (hideSoftKeyboard) DismissKeyboard.hideKeyboard(context);

    return showGeneralDialog<T>(
      context: context,
      barrierLabel: 'Dismiss',
      fullscreenDialog: fullscreen,
      barrierDismissible: barrierDismissible,
      barrierColor: const Color.fromRGBO(0, 0, 0, 0.8),
      transitionDuration: duration ?? animationDuration,
      transitionBuilder: (context, animation, _, child) {
        Widget? animate;

        if (dialogAnimation != MyDialogAnimation.none) {
          animate = dialogAnimatedWrapperWidget(
            animation: animation,
            dialogAnimation: dialogAnimation,
            child: child,
          );
        }

        return FocusScope(
          canRequestFocus: animation.value == 1,
          child: animate ?? child,
        );
      },
      pageBuilder: (_, _, child) {
        var content = builder.call(context);

        if (draggable) content = MyDraggableDialog(child: content);

        return content;
      },
    );
  }

  /// Converts degrees to radians.
  static const double degrees2Radians = pi / 180.0;

  /// Converts degrees to radians.
  static double radians(double degrees) => degrees * degrees2Radians;

  /// Widget wrapper for animated dialog transitions.
  static Widget dialogAnimatedWrapperWidget({
    required Animation<double> animation,
    required Widget child,
    required MyDialogAnimation dialogAnimation,
    Curve curve = Curves.easeOut,
    Curve reverseCurve = Curves.easeIn,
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

      // Animation for sliding the dialog from left to right.
      case MyDialogAnimation.slideLeftRight:
        return SlideTransition(
          position: Tween(
            begin: Offset(1, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: curve)).animate(animation),
          child: Opacity(
            opacity: animation.value,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );

      // Animation for sliding the dialog from right to left.
      case MyDialogAnimation.slideRightLeft:
        return SlideTransition(
          position: Tween(
            begin: Offset(-1, 0),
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

/// Enum for Dialog Animation
enum MyDialogAnimation {
  none,
  scale,
  fadeIn,
  rotate,
  slideTopBottom,
  slideBottomTop,
  slideLeftRight,
  slideRightLeft,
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
