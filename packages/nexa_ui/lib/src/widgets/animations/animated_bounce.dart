import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../common/a11y.dart';

/// Plays a one-shot scale bounce on [child] when it is first built, when the
/// animation configuration changes, and when [child] is replaced by a widget of
/// a different type or key.
///
/// Rebuilding with an equal child (same type and key) does not replay the
/// bounce; give [child] a new [Key] to replay it.
///
/// The child scales from [beginScale] (or a value derived from [value]) to
/// [endScale] over [duration] using [curve], which defaults to an elastic
/// curve.
///
/// When the platform asks to reduce motion
/// ([MediaQueryData.disableAnimations]) the child is shown at [endScale]
/// without bouncing.
class MyAnimatedBounce extends StatefulWidget {
  /// Creates an [MyAnimatedBounce].
  const MyAnimatedBounce({
    required this.child,
    super.key,
    this.duration = const Duration(milliseconds: 1000),
    this.curve = Curves.elasticOut,
    this.value = 0.2,
    this.beginScale,
    this.endScale = 1.0,
    this.alignment = Alignment.center,
  });

  /// The widget that is scaled.
  final Widget child;

  /// The duration of the bounce.
  final Duration duration;

  /// The curve of the scale animation.
  final Curve curve;

  /// Bounce intensity used to derive the default starting scale.
  ///
  /// When [beginScale] is not provided, the animation starts from
  /// `max(0, endScale - value)` and settles at [endScale].
  final double value;

  /// Optional explicit starting scale.
  ///
  /// If omitted, the widget derives it from [value].
  final double? beginScale;

  /// Final resting scale after the bounce completes.
  final double endScale;

  /// Alignment used by the scale transition.
  final AlignmentGeometry alignment;

  @override
  State<MyAnimatedBounce> createState() => _AnimatedBounceState();
}

class _AnimatedBounceState extends State<MyAnimatedBounce>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late CurvedAnimation _curvedAnimation;
  late Animation<double> _scaleAnimation;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _createAnimation();
    _play();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = myReduceMotionOf(context);
    if (_reduceMotion) _controller.value = 1;
  }

  @override
  void didUpdateWidget(covariant MyAnimatedBounce oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }

    final animationConfigChanged =
        oldWidget.curve != widget.curve ||
        oldWidget.value != widget.value ||
        oldWidget.beginScale != widget.beginScale ||
        oldWidget.endScale != widget.endScale;

    if (animationConfigChanged) {
      _curvedAnimation.dispose();
      _createAnimation();
    }

    if (animationConfigChanged ||
        !Widget.canUpdate(oldWidget.child, widget.child)) {
      _play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      alignment: widget.alignment.resolve(Directionality.maybeOf(context)),
      child: widget.child,
    );
  }

  @override
  void dispose() {
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _createAnimation() {
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );

    _scaleAnimation = Tween<double>(
      begin: _resolvedBeginScale,
      end: _resolvedEndScale,
    ).animate(_curvedAnimation);
  }

  void _play() {
    if (_reduceMotion) {
      _controller.value = 1;
      return;
    }
    unawaited(_controller.forward(from: 0));
  }

  double get _resolvedBeginScale {
    if (widget.beginScale != null) {
      return _normalizedScale(widget.beginScale!);
    }
    return math.max(0, _resolvedEndScale - widget.value).toDouble();
  }

  double get _resolvedEndScale => _normalizedScale(widget.endScale);

  double _normalizedScale(double value) => math.max(0, value).toDouble();
}
