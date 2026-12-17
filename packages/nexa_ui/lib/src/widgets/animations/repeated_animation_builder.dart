import 'dart:async';

import 'package:flutter/widgets.dart';

import '../common/a11y.dart';
import './animated_value_builder.dart';

/// How [MyRepeatedAnimationBuilder] loops its animation.
enum MyRepeatMode {
  /// Runs from start to end, then jumps back to start.
  repeat,

  /// Runs from end to start, then jumps back to end.
  reverse,

  /// Runs from start to end and back again.
  pingPong,

  /// Like [pingPong], but beginning at the end value.
  pingPongReverse,
}

/// Repeatedly animates a value from [start] to [end] and rebuilds with the
/// interpolated value.
///
/// How the loop restarts is controlled by [mode]. Playback can be paused with
/// [play]. Values are interpolated like in [MyAnimatedValueBuilder].
///
/// The loop is paused while the platform asks to reduce motion
/// ([MediaQueryData.disableAnimations]) unless [respectReduceMotion] is false,
/// which suits animations that carry meaning, such as a progress spinner.
class MyRepeatedAnimationBuilder<T> extends StatefulWidget {
  /// Creates a [MyRepeatedAnimationBuilder] that calls [builder] with the
  /// interpolated value.
  const MyRepeatedAnimationBuilder({
    required this.start,
    required this.end,
    required this.duration,
    required this.builder,
    super.key,
    this.curve = Curves.linear,
    this.reverseCurve,
    this.mode = MyRepeatMode.repeat,
    this.child,
    this.lerp,
    this.play = true,
    this.reverseDuration,
    this.respectReduceMotion = true,
  }) : animationBuilder = null;

  /// Creates a [MyRepeatedAnimationBuilder] whose [animationBuilder] receives
  /// the [Animation] driving the value.
  const MyRepeatedAnimationBuilder.animation({
    required this.start,
    required this.end,
    required this.duration,
    required this.animationBuilder,
    super.key,
    this.curve = Curves.linear,
    this.reverseCurve,
    this.mode = MyRepeatMode.repeat,
    this.child,
    this.lerp,
    this.play = true,
    this.reverseDuration,
    this.respectReduceMotion = true,
  }) : builder = null;

  /// The value at the start of each cycle.
  final T start;

  /// The value at the end of each cycle.
  final T end;

  /// The duration of one pass from [start] to [end].
  final Duration duration;

  /// The duration of the return pass in the ping-pong modes.
  ///
  /// Defaults to [duration].
  final Duration? reverseDuration;

  /// The curve of the forward pass.
  final Curve curve;

  /// The curve of the return pass.
  ///
  /// Defaults to [curve].
  final Curve? reverseCurve;

  /// How the animation loops.
  final MyRepeatMode mode;

  /// Builds the content from the interpolated value and [child].
  final Widget Function(BuildContext context, T value, Widget? child)? builder;

  /// Builds the content from the animation, used by the `animation`
  /// constructor.
  final Widget Function(BuildContext context, Animation<T> animation)?
  animationBuilder;

  /// A subtree that does not depend on the animated value and is passed to
  /// [builder] unchanged.
  final Widget? child;

  /// Interpolates between [start] and [end].
  ///
  /// When null, [lerpValue] picks a built-in interpolation for the type.
  final MyValueLerp<T>? lerp;

  /// Whether the animation is running.
  ///
  /// Setting this to false pauses the animation at its current value.
  final bool play;

  /// Whether the loop pauses while the platform asks to reduce motion
  /// ([MediaQueryData.disableAnimations]). Defaults to true.
  final bool respectReduceMotion;

  @override
  State<MyRepeatedAnimationBuilder<T>> createState() =>
      _RepeatedAnimationBuilderState<T>();
}

class _RepeatedAnimationBuilderState<T>
    extends State<MyRepeatedAnimationBuilder<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _curvedAnimation;
  late Animation<T> _animation;
  bool _isReversing = false;
  bool _reduceMotion = false;

  bool get _shouldPlay =>
      widget.play && !(widget.respectReduceMotion && _reduceMotion);

  bool get _startsReversed =>
      widget.mode == MyRepeatMode.reverse ||
      widget.mode == MyRepeatMode.pingPongReverse;

  bool get _pingPong =>
      widget.mode == MyRepeatMode.pingPong ||
      widget.mode == MyRepeatMode.pingPongReverse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addStatusListener(_handleStatusChanged);
    _configureAnimation();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = myReduceMotionOf(context);
    _syncPlayback();
  }

  void _syncPlayback() {
    if (_shouldPlay) {
      if (!_controller.isAnimating) _resumePlayback();
    } else {
      _controller.stop();
    }
  }

  @override
  void didUpdateWidget(covariant MyRepeatedAnimationBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    final animationConfigChanged =
        oldWidget.start != widget.start ||
        oldWidget.end != widget.end ||
        oldWidget.duration != widget.duration ||
        oldWidget.reverseDuration != widget.reverseDuration ||
        oldWidget.curve != widget.curve ||
        oldWidget.reverseCurve != widget.reverseCurve ||
        oldWidget.mode != widget.mode ||
        oldWidget.lerp != widget.lerp;

    if (animationConfigChanged) {
      _disposeCurvedAnimation();
      _configureAnimation();
    }

    if (oldWidget.play != widget.play ||
        oldWidget.respectReduceMotion != widget.respectReduceMotion) {
      _syncPlayback();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatusChanged);
    _disposeCurvedAnimation();
    _controller.dispose();
    super.dispose();
  }

  void _configureAnimation() {
    _controller.duration = _startsReversed
        ? widget.reverseDuration ?? widget.duration
        : widget.duration;
    _controller.reverseDuration = _startsReversed
        ? widget.duration
        : widget.reverseDuration;

    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: _startsReversed
          ? widget.reverseCurve ?? widget.curve
          : widget.curve,
      reverseCurve: _startsReversed
          ? widget.curve
          : widget.reverseCurve ?? widget.curve,
    );

    _animation = _curvedAnimation.drive(
      LerpedAnimatable<T>(
        start: _startsReversed ? widget.end : widget.start,
        end: _startsReversed ? widget.start : widget.end,
        lerp: (a, b, t) => lerpValue(a, b, t, lerp: widget.lerp),
      ),
    );
  }

  void _disposeCurvedAnimation() {
    _curvedAnimation.dispose();
  }

  void _resumePlayback() {
    if (_isReversing) {
      final resumeValue = _controller.value == 0 ? 1.0 : _controller.value;
      unawaited(_controller.reverse(from: resumeValue));
      return;
    }

    final resumeValue = _controller.value == 1 ? 0.0 : _controller.value;
    unawaited(_controller.forward(from: resumeValue));
  }

  void _handleStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.forward) {
      _isReversing = false;
      return;
    }

    if (status == AnimationStatus.reverse) {
      _isReversing = true;
      return;
    }

    if (status == AnimationStatus.completed) {
      if (_pingPong) {
        _isReversing = true;
        unawaited(_controller.reverse());
      } else {
        _isReversing = false;
        _controller.reset();
        unawaited(_controller.forward());
      }
    } else if (status == AnimationStatus.dismissed) {
      _isReversing = false;

      if (_pingPong) {
        unawaited(_controller.forward());
      } else {
        _controller.reset();
        unawaited(_controller.forward());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.animationBuilder != null) {
      return widget.animationBuilder!(context, _animation);
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return widget.builder!(context, _animation.value, widget.child);
      },
    );
  }
}
