import 'dart:async';

import 'package:flutter/widgets.dart';

/// Animates a child replacement by fading the old child out, swapping content,
/// then fading and sliding the new child in.
class MyAnimatedFadeSlide extends StatefulWidget {
  /// Creates an [MyAnimatedFadeSlide].
  const MyAnimatedFadeSlide({
    required this.child,
    super.key,
    this.duration = const Duration(milliseconds: 350),
    this.fadeCurve = Curves.easeOut,
    this.slideCurve = Curves.easeOutCubic,
    this.initialSlideOffset = const Offset(0.05, 0),
    this.transitionKey,
    this.animateOnInitialBuild = true,
    this.onTransitionComplete,
  });

  /// The widget to display.
  final Widget child;

  /// The duration of the fade and slide of the incoming child.
  final Duration duration;

  /// The curve of the fade, applied over the first 60% of [duration].
  final Curve fadeCurve;

  /// The curve of the slide animation.
  final Curve slideCurve;

  /// The starting offset of the incoming child, as a fraction of its size.
  ///
  /// The x component follows the reading direction: a positive `dx` starts
  /// the child towards the end side (the right in left-to-right text, the
  /// left in right-to-left text), so the child slides in towards the start.
  final Offset initialSlideOffset;

  /// Identity that forces a transition when it changes.
  final Object? transitionKey;

  /// Whether the first child also fades and slides in when first built.
  ///
  /// When false, the first child is shown immediately.
  final bool animateOnInitialBuild;

  /// Called after the incoming child has finished animating in.
  final VoidCallback? onTransitionComplete;

  /// Creates an [MyAnimatedFadeSlide] with a short (200 ms) [duration].
  static MyAnimatedFadeSlide fast({
    required Widget child,
    Key? key,
    Object? transitionKey,
  }) {
    return MyAnimatedFadeSlide(
      key: key,
      transitionKey: transitionKey,
      duration: const Duration(milliseconds: 200),
      child: child,
    );
  }

  /// Creates an [MyAnimatedFadeSlide] with a long (500 ms) [duration].
  static MyAnimatedFadeSlide slow({
    required Widget child,
    Key? key,
    Object? transitionKey,
  }) {
    return MyAnimatedFadeSlide(
      key: key,
      transitionKey: transitionKey,
      duration: const Duration(milliseconds: 500),
      child: child,
    );
  }

  @override
  State<MyAnimatedFadeSlide> createState() => _AnimatedFadeSlideState();
}

class _AnimatedFadeSlideState extends State<MyAnimatedFadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _fadeAnimation;
  late CurvedAnimation _slideCurve;
  late Animation<Offset> _slideAnimation;

  late Widget _displayedChild;
  Object? _previousTransitionKey;
  Widget? _pendingChild;
  bool _isTransitioning = false;

  @override
  void initState() {
    super.initState();
    _displayedChild = widget.child;
    _previousTransitionKey = widget.transitionKey;
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _configureAnimations();

    if (widget.animateOnInitialBuild) {
      unawaited(_controller.forward());
    } else {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant MyAnimatedFadeSlide oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }

    final animationConfigChanged =
        widget.duration != oldWidget.duration ||
        widget.fadeCurve != oldWidget.fadeCurve ||
        widget.slideCurve != oldWidget.slideCurve ||
        widget.initialSlideOffset != oldWidget.initialSlideOffset;

    if (animationConfigChanged) {
      _disposeAnimations();
      _configureAnimations();
    }

    _handleContentUpdate();
  }

  @override
  void dispose() {
    _disposeAnimations();
    _controller.dispose();
    super.dispose();
  }

  void _disposeAnimations() {
    _fadeAnimation.dispose();
    _slideCurve.dispose();
  }

  void _configureAnimations() {
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Interval(0, 0.6, curve: widget.fadeCurve),
    );

    _slideAnimation =
        Tween<Offset>(
          begin: widget.initialSlideOffset,
          end: Offset.zero,
        ).animate(
          _slideCurve = CurvedAnimation(
            parent: _controller,
            curve: widget.slideCurve,
          ),
        );
  }

  void _handleContentUpdate() {
    if (_shouldTriggerTransition()) {
      _previousTransitionKey = widget.transitionKey;
      _pendingChild = widget.child;
      _startTransitionIfNeeded();
      return;
    }

    if (_isTransitioning) {
      if (_pendingChild != null) {
        _pendingChild = widget.child;
      } else if (!identical(_displayedChild, widget.child)) {
        setState(() {
          _displayedChild = widget.child;
        });
      }
      return;
    }

    if (!identical(_displayedChild, widget.child)) {
      setState(() {
        _displayedChild = widget.child;
      });
    }
  }

  bool _shouldTriggerTransition() {
    if (widget.transitionKey != null || _previousTransitionKey != null) {
      return widget.transitionKey != _previousTransitionKey;
    }

    return !Widget.canUpdate(_displayedChild, widget.child);
  }

  void _startTransitionIfNeeded() {
    if (_isTransitioning || !mounted) {
      return;
    }

    unawaited(_runTransitionLoop());
  }

  Future<void> _runTransitionLoop() async {
    if (!mounted || _isTransitioning) {
      return;
    }

    _isTransitioning = true;

    try {
      while (mounted && _pendingChild != null) {
        await _controller.reverse();

        if (!mounted) {
          return;
        }

        final nextChild = _pendingChild;
        _pendingChild = null;

        if (nextChild == null) {
          break;
        }

        setState(() {
          _displayedChild = nextChild;
        });

        await _controller.forward(from: 0);

        if (!mounted) {
          return;
        }

        widget.onTransitionComplete?.call();
      }
    } on TickerCanceled {
      // The controller was disposed while a transition was in flight.
    } finally {
      _isTransitioning = false;

      if (mounted && _pendingChild != null) {
        _startTransitionIfNeeded();
      }
    }
  }

  Future<void> triggerTransition() async {
    _pendingChild = widget.child;
    _startTransitionIfNeeded();
  }

  bool get isTransitioning => _isTransitioning;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        textDirection: Directionality.maybeOf(context),
        child: _displayedChild,
      ),
    );
  }
}
