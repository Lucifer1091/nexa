import 'dart:async';

import 'package:flutter/widgets.dart';

import '../common/a11y.dart';

/// Scales [child] down while it is pressed and calls [onTap] on release.
///
/// The press animation also runs when the widget is activated with the
/// keyboard (Enter or Space), and a focus ring is painted around [child] while
/// it has keyboard focus. Nothing happens while [enabled] is false.
///
/// The scale animation is skipped when the platform asks to reduce motion
/// ([MediaQueryData.disableAnimations]); [onTap] is still called.
///
/// The widget does not describe itself to screen readers: wrap it in
/// [Semantics] with `button: true` and a label when [child] does not.
class MyAnimatedOnTap extends StatefulWidget {
  /// Creates an [MyAnimatedOnTap].
  ///
  /// [scale] must be greater than zero.
  const MyAnimatedOnTap({
    required this.onTap,
    required this.child,
    super.key,
    this.scale = 0.95,
    this.duration = const Duration(milliseconds: 125),
    this.curve = Curves.easeOutSine,
    this.reverseCurve,
    this.alignment = Alignment.center,
    this.cursor = SystemMouseCursors.click,
    this.enabled = true,
    this.behavior = HitTestBehavior.deferToChild,
    this.focusRingBorderRadius,
  }) : assert(scale > 0, 'scale must be greater than zero');

  /// Called when the widget is tapped or activated.
  final VoidCallback onTap;

  /// The widget that is scaled while pressed.
  final Widget child;

  /// The scale of [child] while it is pressed.
  final double scale;

  /// The duration of the press animation.
  final Duration duration;

  /// The curve of the press animation.
  final Curve curve;

  /// The curve of the release animation.
  ///
  /// Defaults to the flipped [curve].
  final Curve? reverseCurve;

  /// The point around which [child] is scaled.
  final AlignmentGeometry alignment;

  /// The mouse cursor shown over the widget while it is [enabled].
  final MouseCursor cursor;

  /// Whether taps and the press animation are active.
  final bool enabled;

  /// How the gesture detector behaves during hit testing.
  final HitTestBehavior behavior;

  /// The corner radius of the keyboard focus ring. Defaults to a small
  /// rounding.
  final BorderRadiusGeometry? focusRingBorderRadius;

  @override
  State<MyAnimatedOnTap> createState() => _AnimatedOnTapState();
}

class _AnimatedOnTapState extends State<MyAnimatedOnTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late CurvedAnimation _curvedAnimation;
  late Animation<double> _scaleAnimation;
  bool _showFocusRing = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _configureAnimation();
  }

  @override
  void didUpdateWidget(covariant MyAnimatedOnTap oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }

    final animationConfigChanged =
        widget.scale != oldWidget.scale ||
        widget.curve != oldWidget.curve ||
        widget.reverseCurve != oldWidget.reverseCurve;

    if (animationConfigChanged) {
      _curvedAnimation.dispose();
      _configureAnimation();
    }

    if (!widget.enabled && oldWidget.enabled) {
      unawaited(_pressOut());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _curvedAnimation.dispose();
    super.dispose();
  }

  void _configureAnimation() {
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
      reverseCurve: widget.reverseCurve ?? widget.curve.flipped,
    );

    _scaleAnimation = Tween<double>(
      begin: 1,
      end: widget.scale,
    ).animate(_curvedAnimation);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = myReduceMotionOf(context);
    if (_reduceMotion) _controller.value = 0;
  }

  Future<void> _pressIn() async {
    if (!widget.enabled || _reduceMotion || _controller.isCompleted) {
      return;
    }

    try {
      await _controller.forward();
    } on TickerCanceled {
      // The controller was disposed while the press animation was active.
    }
  }

  Future<void> _pressOut() async {
    if (_controller.isDismissed) {
      return;
    }

    try {
      await _controller.reverse();
    } on TickerCanceled {
      // The controller was disposed while the release animation was active.
    }
  }

  Future<void> _handleTap() async {
    if (!widget.enabled) {
      return;
    }

    if (!_controller.isCompleted) {
      await _pressIn();
    }

    try {
      widget.onTap();
    } finally {
      if (mounted) {
        await _pressOut();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      enabled: widget.enabled,
      mouseCursor: widget.enabled ? widget.cursor : MouseCursor.defer,
      onShowFocusHighlight: (value) {
        if (value != _showFocusRing) setState(() => _showFocusRing = value);
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            unawaited(_handleTap());
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: widget.behavior,
        onTap: widget.enabled ? () => unawaited(_handleTap()) : null,
        onTapDown: widget.enabled ? (_) => unawaited(_pressIn()) : null,
        onTapCancel: widget.enabled ? () => unawaited(_pressOut()) : null,
        child: MyFocusRing(
          visible: _showFocusRing && widget.enabled,
          borderRadius: widget.focusRingBorderRadius,
          child: RepaintBoundary(
            child: ScaleTransition(
              alignment: widget.alignment.resolve(
                Directionality.maybeOf(context),
              ),
              scale: _scaleAnimation,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
