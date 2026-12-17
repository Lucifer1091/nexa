import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../common/a11y.dart';

/// How [MyMarqueeWidget] returns to the start after reaching the end.
enum MyMarqueeDirection {
  /// Jumps back to the start immediately after reaching the end.
  oneDirection,

  /// Scrolls back to the start after reaching the end.
  twoDirection,
}

/// Scrolls [child] back and forth automatically when it overflows.
///
/// Nothing moves when the child fits in the available space, or when the
/// platform asks to reduce motion ([MediaQueryData.disableAnimations]): the
/// content then stays at its start and the user can scroll it by hand.
///
/// The scroll loop restarts when the configuration changes, when the content
/// or viewport size changes, or when [child] is replaced by a widget of a
/// different type or key. Rebuilding with an equal child does not restart it.
class MyMarqueeWidget extends StatefulWidget {
  /// Creates a [MyMarqueeWidget].
  const MyMarqueeWidget({
    required this.child,
    super.key,
    this.direction = Axis.horizontal,
    this.textDirection,
    this.marqueedirection = MyMarqueeDirection.twoDirection,
    this.animationDuration = const Duration(milliseconds: 3000),
    this.backDuration = const Duration(milliseconds: 3000),
    this.pauseDuration = const Duration(milliseconds: 1200),
  });

  /// The widget that scrolls.
  final Widget child;

  /// The scroll axis.
  final Axis direction;

  /// The text direction of the scroll view.
  ///
  /// A horizontal marquee starts at the reading start (the left in
  /// left-to-right text, the right in right-to-left text) and scrolls towards
  /// the end. Defaults to the ambient [Directionality].
  final TextDirection? textDirection;

  /// Whether the content scrolls back after reaching the end or jumps to the
  /// start.
  final MyMarqueeDirection marqueedirection;

  /// The durations of the animation.
  ///
  /// [animationDuration] is the time to scroll to the end, [backDuration] the
  /// time to scroll back for [MyMarqueeDirection.twoDirection], and
  /// [pauseDuration] the pause before and after each scroll.
  final Duration animationDuration, backDuration, pauseDuration;

  @override
  State<MyMarqueeWidget> createState() => _MyMarqueeWidgetState();
}

class _MyMarqueeWidgetState extends State<MyMarqueeWidget> {
  late final ScrollController _controller;
  int _scrollSession = 0;
  double? _lastMaxScrollExtent;
  double? _lastViewportDimension;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
    _scheduleScrollRestart();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = myReduceMotionOf(context);
    if (reduceMotion != _reduceMotion) {
      _reduceMotion = reduceMotion;
      _scheduleScrollRestart();
    }
  }

  @override
  void didUpdateWidget(covariant MyMarqueeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!Widget.canUpdate(oldWidget.child, widget.child) ||
        oldWidget.direction != widget.direction ||
        oldWidget.textDirection != widget.textDirection ||
        oldWidget.marqueedirection != widget.marqueedirection ||
        oldWidget.animationDuration != widget.animationDuration ||
        oldWidget.backDuration != widget.backDuration ||
        oldWidget.pauseDuration != widget.pauseDuration) {
      _scheduleScrollRestart();
    }
  }

  bool _isSessionActive(int session) {
    return mounted && _controller.hasClients && _scrollSession == session;
  }

  void _scheduleScrollRestart() {
    final session = ++_scrollSession;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(_startScrollLoop(session));
    });
  }

  bool _shouldRestartForMetrics(ScrollMetrics metrics) {
    final maxScrollExtent = metrics.maxScrollExtent;
    final viewportDimension = metrics.viewportDimension;
    final hasChanged =
        _lastMaxScrollExtent != maxScrollExtent ||
        _lastViewportDimension != viewportDimension;

    _lastMaxScrollExtent = maxScrollExtent;
    _lastViewportDimension = viewportDimension;
    return hasChanged;
  }

  Future<void> _startScrollLoop(int session) async {
    if (!_isSessionActive(session)) return;

    if (_reduceMotion) {
      if (_controller.offset != 0) _controller.jumpTo(0);
      return;
    }

    final initialMaxScrollExtent = _controller.position.maxScrollExtent;
    if (initialMaxScrollExtent <= 0) return;

    while (_isSessionActive(session)) {
      final maxScrollExtent = _controller.position.maxScrollExtent;
      if (maxScrollExtent <= 0) return;

      await Future<void>.delayed(widget.pauseDuration);
      if (!_isSessionActive(session)) return;

      if (_controller.offset != maxScrollExtent) {
        await _controller.animateTo(
          maxScrollExtent,
          duration: widget.animationDuration,
          curve: Curves.linear,
        );
        if (!_isSessionActive(session)) return;
      }

      await Future<void>.delayed(widget.pauseDuration);
      if (!_isSessionActive(session)) return;

      switch (widget.marqueedirection) {
        case MyMarqueeDirection.oneDirection:
          _controller.jumpTo(0);
        case MyMarqueeDirection.twoDirection:
          if (_controller.offset != 0) {
            await _controller.animateTo(
              0,
              duration: widget.backDuration,
              curve: Curves.linear,
            );
          }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
          widget.textDirection ??
          Directionality.maybeOf(context) ??
          TextDirection.ltr,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) {
          if (_shouldRestartForMetrics(notification.metrics)) {
            _scheduleScrollRestart();
          }
          return false;
        },
        child: SingleChildScrollView(
          scrollDirection: widget.direction,
          controller: _controller,
          child: widget.child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollSession++;
    _controller.dispose();
    super.dispose();
  }
}
