import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Implicitly animates a backdrop blur applied behind [child].
///
/// Whenever [blur] changes, the blur sigma is tweened over [duration] using
/// [curve]. While [enabled] is false, or the animated sigma is close to zero,
/// the child is returned without any filter.
class AnimatedBlur extends ImplicitlyAnimatedWidget {
  /// Creates an [AnimatedBlur].
  const AnimatedBlur({
    this.enabled = true,
    this.blur = 8,
    this.child,
    super.duration = const Duration(milliseconds: 200),
    super.key,
    this.blendMode = BlendMode.srcOver,
    this.clipToBounds = false,
    super.curve,
    super.onEnd,
  });

  /// The blur sigma applied on both axes, in logical pixels.
  final double blur;

  /// The widget that is blurred, or an empty box when null.
  final Widget? child;

  /// Whether the blur is applied.
  final bool enabled;

  /// The blend mode used to composite the blurred backdrop.
  final BlendMode blendMode;

  /// Clips the backdrop filter to this widget's paint bounds.
  ///
  /// Keeping this enabled avoids blurring more of the scene than necessary,
  /// which is usually both visually correct and better for performance.
  final bool clipToBounds;

  @override
  AnimatedWidgetBaseState<AnimatedBlur> createState() => _AnimatedBlurState();
}

class _AnimatedBlurState extends AnimatedWidgetBaseState<AnimatedBlur> {
  Tween<double>? _blurTween;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _blurTween = visitor(
      _blurTween,
      widget.blur,
      (value) => Tween<double>(begin: value as double),
    ) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    final blur = (_blurTween?.evaluate(animation) ?? 0).clamp(
      0.0,
      double.infinity,
    );
    final child = widget.child ?? const SizedBox.shrink();

    if (!widget.enabled || blur <= 0.001) return child;

    Widget filteredChild = BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      blendMode: widget.blendMode,
      child: child,
    );

    if (widget.clipToBounds) filteredChild = ClipRect(child: filteredChild);

    return filteredChild;
  }
}
