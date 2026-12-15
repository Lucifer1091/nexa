import 'dart:async';

import 'package:flutter/widgets.dart';

/// Interpolates between [a] and [b] at position [t], where [t] is from 0 to 1.
typedef MyValueLerp<T> = T Function(T a, T b, double t);

/// Builds a widget for the current animated [value] and an optional
/// pre-built [child].
typedef MyAnimatedChildBuilder<T> = Widget Function(
  BuildContext context,
  T value,
  Widget? child,
);

/// Builds a widget from the [animation] that drives the value.
typedef MyAnimationBuilder<T> = Widget Function(
  BuildContext context,
  Animation<T> animation,
);

/// Builds a widget from the previous value, the target value and the eased
/// progress [t] of the transition.
typedef MyAnimatedChildValueBuilder<T> = Widget Function(
  BuildContext context,
  T oldValue,
  T newValue,
  double t,
  Widget? child,
);

/// Animates from the current value to [value] whenever [value] changes and
/// rebuilds with the interpolated value.
///
/// Values are interpolated with [lerp], or with a built-in interpolation for
/// `int`, `double`, `Offset`, `Size`, `Rect`, `Radius`, `Color`, alignments and
/// edge insets. Other types need a custom [lerp].
class MyAnimatedValueBuilder<T> extends StatefulWidget {
  /// Creates an [MyAnimatedValueBuilder] that calls [builder] with the
  /// interpolated value.
  const MyAnimatedValueBuilder({
    required this.value,
    required this.duration,
    required MyAnimatedChildBuilder<T> this.builder,
    super.key,
    this.initialValue,
    this.onEnd,
    this.curve = Curves.linear,
    this.lerp,
    this.child,
  }) : animationBuilder = null,
       rawBuilder = null;

  /// Creates an [MyAnimatedValueBuilder] whose [builder] receives the old value,
  /// the new value and the eased progress instead of an interpolated value.
  const MyAnimatedValueBuilder.raw({
    required this.value,
    required this.duration,
    required MyAnimatedChildValueBuilder<T> builder,
    super.key,
    this.initialValue,
    this.onEnd,
    this.curve = Curves.linear,
    this.child,
    this.lerp,
  }) : animationBuilder = null,
       rawBuilder = builder,
       builder = null;

  /// Creates an [MyAnimatedValueBuilder] whose [builder] receives the
  /// [Animation] driving the value.
  ///
  /// No [child] is supported by this constructor.
  const MyAnimatedValueBuilder.animation({
    required this.value,
    required this.duration,
    required MyAnimationBuilder<T> builder,
    super.key,
    this.initialValue,
    this.onEnd,
    this.curve = Curves.linear,
    this.lerp,
  }) : builder = null,
       animationBuilder = builder,
       child = null,
       rawBuilder = null;

  /// The value to animate from when first built.
  ///
  /// When null, the widget starts at [value] without animating.
  final T? initialValue;

  /// The value to animate towards.
  final T value;

  /// The duration of the transition to a new [value].
  final Duration duration;

  /// Builds the content from the interpolated value.
  final MyAnimatedChildBuilder<T>? builder;

  /// Builds the content from the animation, used by the `animation`
  /// constructor.
  final MyAnimationBuilder<T>? animationBuilder;

  /// Builds the content from the old value, new value and progress, used by the
  /// `raw` constructor.
  final MyAnimatedChildValueBuilder<T>? rawBuilder;

  /// Called with the final [value] when a transition completes.
  final void Function(T value)? onEnd;

  /// The curve applied to the transition.
  final Curve curve;

  /// Interpolates between two values.
  ///
  /// When null, [lerpValue] picks a built-in interpolation for the type.
  final MyValueLerp<T>? lerp;

  /// A subtree that does not depend on the animated value and is passed to the
  /// builder unchanged.
  final Widget? child;

  @override
  State<StatefulWidget> createState() => _AnimatedValueBuilderState<T>();
}

class _AnimatedValueBuilderState<T> extends State<MyAnimatedValueBuilder<T>>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late CurvedAnimation _curvedAnimation;
  late Animation<T> _animation;
  late T _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.initialValue ?? widget.value;
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final animateIn =
        widget.initialValue != null && widget.initialValue != widget.value;
    // Start at the end before the status listener is attached, so onEnd is
    // not called (synchronously, during initState) for the initial value.
    if (!animateIn) _controller.value = 1;
    _createCurvedAnimation();
    _rebuildAnimation(start: _currentValue, end: widget.value);

    if (animateIn) unawaited(_controller.forward());
  }

  @override
  void didUpdateWidget(MyAnimatedValueBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    final currentValue = _animation.value;
    _currentValue = currentValue;

    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }

    final curveChanged = widget.curve != oldWidget.curve;
    if (curveChanged) {
      _disposeCurvedAnimation();
      _createCurvedAnimation();
    }

    final shouldRebuildAnimation =
        curveChanged ||
        oldWidget.value != widget.value ||
        oldWidget.lerp != widget.lerp;

    if (!shouldRebuildAnimation) {
      return;
    }

    _rebuildAnimation(start: currentValue, end: widget.value);

    if (currentValue == widget.value) {
      _controller.value = 1;
    } else {
      unawaited(_controller.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _disposeCurvedAnimation();
    _controller.dispose();
    super.dispose();
  }

  void _createCurvedAnimation() {
    _curvedAnimation = CurvedAnimation(parent: _controller, curve: widget.curve)
      ..addStatusListener(_handleStatusChanged);
  }

  void _disposeCurvedAnimation() {
    _curvedAnimation
      ..removeStatusListener(_handleStatusChanged)
      ..dispose();
  }

  void _rebuildAnimation({required T start, required T end}) {
    _animation = _curvedAnimation.drive(
      LerpedAnimatable<T>(
        start: start,
        end: end,
        lerp: (a, b, t) => lerpValue(a, b, t, lerp: widget.lerp),
      ),
    );
  }

  void _handleStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      widget.onEnd?.call(widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.animationBuilder != null) {
      return widget.animationBuilder!(context, _animation);
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: _builder,
      child: widget.child,
    );
  }

  Widget _builder(BuildContext context, Widget? child) {
    if (widget.rawBuilder != null) {
      return widget.rawBuilder!(
        context,
        _currentValue,
        widget.value,
        _curvedAnimation.value,
        child,
      );
    }

    return widget.builder!(context, _animation.value, child);
  }
}

/// An [Animatable] that interpolates from [start] to [end] with [lerp].
class LerpedAnimatable<T> extends Animatable<T> {
  /// Creates a [LerpedAnimatable].
  LerpedAnimatable({
    required this.start,
    required this.end,
    required this.lerp,
  });

  /// The value at the start of the animation.
  final T start;

  /// The value at the end of the animation.
  final T end;

  /// The function used to interpolate between [start] and [end].
  final MyValueLerp<T> lerp;

  @override
  T transform(double t) => lerp(start, end, t);

  @override
  String toString() => 'LerpedAnimatable($start, $end)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LerpedAnimatable<T> &&
        other.start == start &&
        other.end == end &&
        other.lerp == lerp;
  }

  @override
  int get hashCode => Object.hash(start, end, lerp);
}

/// Interpolates between [a] and [b] at position [t].
///
/// Uses [lerp] when given. Otherwise supports `int` (rounded), `double`,
/// `Offset`, `Size`, `Rect`, `Radius`, `Color`, `Alignment`,
/// [AlignmentGeometry], `EdgeInsets` and [EdgeInsetsGeometry], and throws a
/// [FlutterError] for any other type.
T lerpValue<T>(T a, T b, double t, {MyValueLerp<T>? lerp}) {
  if (lerp != null) {
    return lerp(a, b, t);
  }

  if (a is int && b is int) {
    return (a + ((b - a) * t)).round() as T;
  }

  if (a is double && b is double) {
    return (a + ((b - a) * t)) as T;
  }

  if (a is Offset && b is Offset) {
    return Offset.lerp(a, b, t)! as T;
  }

  if (a is Size && b is Size) {
    return Size.lerp(a, b, t)! as T;
  }

  if (a is Rect && b is Rect) {
    return Rect.lerp(a, b, t)! as T;
  }

  if (a is Radius && b is Radius) {
    return Radius.lerp(a, b, t)! as T;
  }

  if (a is Color && b is Color) {
    return Color.lerp(a, b, t)! as T;
  }

  if (a is Alignment && b is Alignment) {
    return Alignment.lerp(a, b, t)! as T;
  }

  if (a is AlignmentGeometry && b is AlignmentGeometry) {
    return AlignmentGeometry.lerp(a, b, t)! as T;
  }

  if (a is EdgeInsets && b is EdgeInsets) {
    return EdgeInsets.lerp(a, b, t)! as T;
  }

  if (a is EdgeInsetsGeometry && b is EdgeInsetsGeometry) {
    return EdgeInsetsGeometry.lerp(a, b, t)! as T;
  }

  throw FlutterError(
    'Could not lerp values of type ${a.runtimeType}. '
    'Provide a custom lerp function for $a and $b.',
  );
}
