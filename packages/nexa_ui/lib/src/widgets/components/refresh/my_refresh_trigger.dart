import 'dart:async';
import 'dart:math';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/gestures.dart'
    show GestureVelocityTrackerBuilder, MultitouchDragStrategy;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../themes/index.dart';
import '../../index.dart';

/// Builder function for custom refresh indicators.
///
/// Parameters:
/// - [context]: The build context
/// - [stage]: Current refresh trigger stage with progress information
///
/// Returns a widget that visualizes the refresh state.
typedef MyRefreshIndicatorBuilder = Widget Function(
  BuildContext context,
  MyRefreshTriggerStage stage,
);

/// Callback for async refresh operations.
///
/// Returns a Future that completes when the refresh operation finishes.
typedef MyFutureVoidCallback = Future<void> Function();

/// A widget that provides pull-to-refresh functionality.
///
/// The [MyRefreshTrigger] wraps a scrollable widget and provides pull-to-refresh
/// functionality. When the user pulls the content beyond the [minExtent],
/// the [onRefresh] callback is triggered.
///
/// Pull-to-refresh gesture handler with customizable visual indicators.
///
/// Wraps scrollable content to provide pull-to-refresh functionality similar to
/// native mobile applications. Supports both vertical and horizontal refresh
/// gestures with fully customizable visual indicators and animation behavior.
///
/// Key Features:
/// - **Pull Gesture Detection**: Recognizes pull gestures beyond scroll boundaries
/// - **Visual Feedback**: Customizable refresh indicators with progress animation
/// - **Flexible Direction**: Supports vertical and horizontal refresh directions
/// - **Reverse Mode**: Can trigger from opposite direction (e.g., bottom-up)
/// - **Theme Integration**: Full theme support with customizable appearance
/// - **Async Support**: Handles async refresh operations with loading states
/// - **Physics Integration**: Works with any ScrollPhysics implementation
///
/// Operation Flow:
/// 1. User pulls scrollable content beyond normal bounds
/// 2. Visual indicator appears and updates based on pull distance
/// 3. When minimum threshold reached, indicator shows "ready to refresh" state
/// 4. On release, onRefresh callback is triggered
/// 5. Loading indicator shows during async refresh operation
/// 6. Completion animation plays when refresh finishes
/// 7. Content returns to normal scroll position
///
/// The component integrates seamlessly with ListView, GridView, CustomScrollView,
/// and other scrollable widgets without requiring changes to existing scroll behavior.
///
/// Example:
/// ```dart
/// RefreshTrigger(
///   minExtent: 80.0,
///   maxExtent: 150.0,
///   onRefresh: () async {
///     await Future.delayed(Duration(seconds: 2));
///     // Refresh data here
///   },
///   child: ListView.builder(
///     itemCount: items.length,
///     itemBuilder: (context, index) => ListTile(
///       title: Text(items[index]),
///     ),
///   ),
/// )
/// ```
class MyRefreshTrigger extends StatefulWidget {
  /// Default indicator builder that creates a spinning progress indicator.
  ///
  /// Displays a platform-appropriate circular progress indicator that rotates
  /// based on pull extent and animates during refresh.
  static Widget defaultIndicatorBuilder(
    BuildContext context,
    MyRefreshTriggerStage stage,
  ) {
    return MyDefaultRefreshIndicator(stage: stage);
  }

  /// Minimum pull extent required to trigger refresh.
  ///
  /// Pull distance must exceed this value to activate the refresh callback.
  /// If null, uses theme or default value.
  final double? minExtent;

  /// Maximum pull extent allowed.
  ///
  /// Limits how far the user can pull to prevent excessive stretching.
  /// If null, uses theme or default value.
  final double? maxExtent;

  /// Callback invoked when refresh is triggered.
  ///
  /// Should return a Future that completes when the refresh operation finishes.
  /// While the Future is pending, the refresh indicator shows loading state.
  final MyFutureVoidCallback? onRefresh;

  /// The scrollable child widget being refreshed.
  final Widget child;

  /// Direction of the pull gesture.
  ///
  /// Defaults to [Axis.vertical] for standard top-down pull-to-refresh.
  final Axis direction;

  /// Whether to reverse the pull direction.
  ///
  /// If true, pull gesture is inverted (e.g., pull down instead of up).
  ///
  /// With [Axis.horizontal] the edges follow the reading direction, as a
  /// horizontal scrollable's do: by default the indicator sits at the
  /// reading start (the left edge in a left-to-right layout, the right edge
  /// in right-to-left), and with [reverse] at the reading end.
  final bool reverse;

  /// Custom builder for the refresh indicator.
  ///
  /// If null, uses [defaultIndicatorBuilder].
  final MyRefreshIndicatorBuilder? indicatorBuilder;

  /// Animation curve for extent changes.
  ///
  /// Controls how the pull extent animates during interactions.
  final Curve? curve;

  /// Duration for the completion animation.
  ///
  /// Time to display the completion state before hiding the indicator.
  final Duration? completeDuration;

  /// Scroll physics applied through [ScrollConfiguration] when the child
  /// scrollable does not provide explicit physics.
  final ScrollPhysics? physics;

  /// Pointer devices that can drag the wrapped scrollable.
  final Set<PointerDeviceKind>? dragDevices;

  /// The name of the accessibility action that refreshes without pulling;
  /// defaults to "Refresh".
  ///
  /// When [onRefresh] is set, screen reader users run the refresh from the
  /// content's actions menu (a custom accessibility action), and the
  /// default indicator announces "refreshing" and "refresh complete".
  final String? refreshSemanticsLabel;

  /// Creates a [MyRefreshTrigger] with pull-to-refresh functionality.
  ///
  /// Wraps the provided child widget with refresh gesture detection and
  /// visual indicator management.
  ///
  /// Parameters:
  /// - [child] (Widget, required): Scrollable content to wrap with refresh capability
  /// - [onRefresh] (MyFutureVoidCallback?, optional): Async callback triggered on refresh
  /// - [direction] (Axis, default: Axis.vertical): Pull gesture direction
  /// - [reverse] (bool, default: false): Whether to trigger from opposite direction
  /// - [minExtent] (double?, optional): Minimum pull distance to trigger refresh
  /// - [maxExtent] (double?, optional): Maximum allowed pull distance
  /// - [indicatorBuilder] (MyRefreshIndicatorBuilder?, optional): Custom indicator widget builder
  /// - [curve] (Curve?, optional): Animation curve for refresh transitions
  /// - [completeDuration] (Duration?, optional): Duration of completion animation
  /// - [physics] (ScrollPhysics?, optional): Default physics for child scrollables
  /// - [dragDevices] (`Set<PointerDeviceKind>?`, optional): Devices that can drag
  ///
  /// The [onRefresh] callback should return a Future that completes when the
  /// refresh operation is finished. During this time, a loading indicator will be shown.
  ///
  /// Example:
  /// ```dart
  /// RefreshTrigger(
  ///   onRefresh: () async {
  ///     final newData = await fetchDataFromAPI();
  ///     setState(() => items = newData);
  ///   },
  ///   minExtent: 60,
  ///   direction: Axis.vertical,
  ///   child: ListView(children: widgets),
  /// )
  /// ```
  const MyRefreshTrigger({
    super.key,
    this.minExtent,
    this.maxExtent,
    this.onRefresh,
    this.direction = Axis.vertical,
    this.reverse = false,
    this.indicatorBuilder,
    this.curve,
    this.completeDuration,
    this.physics,
    this.dragDevices,
    this.refreshSemanticsLabel,
    required this.child,
  });

  @override
  State<MyRefreshTrigger> createState() => MyRefreshTriggerState();
}

/// Default refresh indicator widget with platform-appropriate styling.
///
/// Displays a circular progress indicator that responds to pull gestures
/// and animates during the refresh lifecycle stages.
class MyDefaultRefreshIndicator extends StatefulWidget {
  /// Current refresh trigger stage.
  final MyRefreshTriggerStage stage;

  /// Creates a default refresh indicator.
  const MyDefaultRefreshIndicator({super.key, required this.stage});

  @override
  State<MyDefaultRefreshIndicator> createState() =>
      _DefaultRefreshIndicatorState();
}

class _DefaultRefreshIndicatorState extends State<MyDefaultRefreshIndicator> {
  Widget buildRefreshingContent(BuildContext context) {
    final densityGap = 8.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: densityGap,
      children: [
        Flexible(child: MyText(MyTranslations.of(context).refreshing)),
        const MyLoader(
          options: MyLoaderOptions(strokeWidth: 2, size: MyLoaderSize.small),
          icon: MyLoaderIcon.activity,
        ),
      ],
    );
  }

  Widget buildCompletedContent(BuildContext context) {
    final densityGap = 8.0;
    return Row(
      spacing: densityGap,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: MyText(MyTranslations.of(context).refreshComplete)),
        Icon(LucideIcons.check, color: context.colorScheme.success),
      ],
    );
  }

  Widget buildPullingContent(BuildContext context) {
    final densityGap = 8.0;
    return AnimatedBuilder(
      animation: widget.stage.extent,
      builder: (context, child) {
        double angle;
        if (widget.stage.direction == Axis.vertical) {
          // 0 -> 1 (0 -> 180)
          angle = -pi * widget.stage.extentValue.clamp(0, 1);
        } else {
          // 0 -> 1 (90 -> 270), mirrored when the pull starts at the
          // right edge in right-to-left.
          angle = -pi / 2 + -pi * widget.stage.extentValue.clamp(0, 1);
          if (Directionality.of(context) == TextDirection.rtl) angle = -angle;
        }
        return Row(
          spacing: densityGap,
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: angle,
              child: const Icon(LucideIcons.arrowDown),
            ),
            Flexible(
              child: MyText(
                widget.stage.extentValue < 1
                    ? MyTranslations.of(context).pullToRefresh
                    : MyTranslations.of(context).releaseToRefresh,
              ),
            ),
            Transform.rotate(
              angle: angle,
              child: const Icon(LucideIcons.arrowDown),
            ),
          ],
        );
      },
    );
  }

  Widget buildIdleContent(BuildContext context) {
    final densityGap = 8.0;
    return Row(
      spacing: densityGap,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: MyText(MyTranslations.of(context).pullToRefresh)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    switch (widget.stage.stage) {
      case MyTriggerStage.refreshing:
        child = buildRefreshingContent(context);
        break;
      case MyTriggerStage.completed:
        child = buildCompletedContent(context);
        break;
      case MyTriggerStage.pulling:
        child = buildPullingContent(context);
        break;
      case MyTriggerStage.idle:
        child = buildIdleContent(context);
        break;
    }
    final densityGap = 8.0;
    return Center(
      child: Container(
        padding: widget.stage.stage == MyTriggerStage.pulling
            ? EdgeInsets.all(densityGap * 0.5)
            : EdgeInsets.symmetric(
                horizontal: densityGap * 1.5,
                vertical: densityGap * 0.5,
              ),
        decoration: BoxDecoration(
          color: context.colorScheme.card,
          borderRadius: MyBorderRadius.round,
        ),
        child: CrossFadedTransition(
          child: KeyedSubtree(
            key: ValueKey(widget.stage.stage),
            // The refreshing and completed states are announced.
            child: Semantics(
              container: true,
              liveRegion:
                  widget.stage.stage == MyTriggerStage.refreshing ||
                  widget.stage.stage == MyTriggerStage.completed,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _RefreshTriggerTween extends Animatable<double> {
  final double minExtent;

  const _RefreshTriggerTween(this.minExtent);

  @override
  double transform(double t) {
    return t / minExtent;
  }
}

/// State for the refresh trigger widget.
///
/// Manages the refresh lifecycle, gesture detection, and animation coordination
/// for pull-to-refresh functionality.
class MyRefreshTriggerState extends State<MyRefreshTrigger>
    with SingleTickerProviderStateMixin {
  double _currentExtent = 0;
  bool _scrolling = false;
  MyTriggerStage _stage = MyTriggerStage.idle;
  Future<void>? _currentFuture;
  int _currentFutureCount = 0;
  Timer? _completeTimer;

  // Computed theme values
  late double _minExtent;
  late double _maxExtent;
  late MyRefreshIndicatorBuilder _indicatorBuilder;
  late Curve _curve;
  late Duration _completeDuration;
  late ScrollPhysics _physics;
  late Set<PointerDeviceKind> _dragDevices;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateThemeValues();
  }

  @override
  void didUpdateWidget(MyRefreshTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateThemeValues();
  }

  void _updateThemeValues() {
    final densityContainerPadding = 8.0;

    _minExtent = widget.minExtent ?? densityContainerPadding * 4.6875;
    _maxExtent = widget.maxExtent ?? densityContainerPadding * 9.375;
    _indicatorBuilder =
        widget.indicatorBuilder ?? MyRefreshTrigger.defaultIndicatorBuilder;
    _curve = widget.curve ?? Curves.easeOutSine;
    _completeDuration =
        widget.completeDuration ?? const Duration(milliseconds: 500);
    _physics = widget.physics ?? const MyRefreshTriggerPhysics();
    _dragDevices =
        widget.dragDevices ??
        const <PointerDeviceKind>{
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.unknown,
        };
  }

  double _calculateSafeExtent(double extent) {
    if (extent > _minExtent) {
      final double relativeExtent = extent - _minExtent;
      final double maxExtent = _maxExtent;
      final double diff = (maxExtent - _minExtent) - relativeExtent;
      final double diffNormalized = diff / (maxExtent - _minExtent);
      extent = maxExtent - _decelerateCurve(diffNormalized.clamp(0, 1)) * diff;
    }
    return _physicalReverse ? -extent : extent;
  }

  /// Whether the indicator sits at the bottom or right edge.
  ///
  /// A horizontal trigger starts at the reading start, which is the right
  /// edge in right-to-left.
  bool get _physicalReverse {
    if (widget.direction == Axis.horizontal &&
        Directionality.of(context) == TextDirection.rtl) {
      return !widget.reverse;
    }
    return widget.reverse;
  }

  double _decelerateCurve(double value) {
    return Curves.decelerate.transform(value);
  }

  Widget _wrapPositioned(Widget child) {
    if (widget.direction == Axis.vertical) {
      return Positioned(
        top: !widget.reverse ? 0 : null,
        bottom: !widget.reverse ? null : 0,
        left: 0,
        right: 0,
        child: child,
      );
    } else {
      return Positioned(
        top: 0,
        bottom: 0,
        left: _physicalReverse ? null : 0,
        right: _physicalReverse ? 0 : null,
        child: child,
      );
    }
  }

  Offset get _offset {
    if (widget.direction == Axis.vertical) {
      return Offset(0, widget.reverse ? 1 : -1);
    } else {
      return Offset(_physicalReverse ? 1 : -1, 0);
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != widget.direction) {
      return false;
    }

    if (notification is ScrollEndNotification && _scrolling) {
      final bool shouldRefresh = _currentExtent >= _minExtent;
      setState(() {
        _scrolling = false;
        if (!shouldRefresh) {
          _stage = MyTriggerStage.idle;
          _currentExtent = 0;
        }
      });
      if (shouldRefresh) {
        unawaited(refresh());
      }
    } else if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta;
      if (delta != null) {
        final pullDelta = _pullDeltaForNotification(
          notification.metrics,
          delta,
          notification.dragDetails,
        );
        if (_stage == MyTriggerStage.pulling) {
          _handlePullingDelta(pullDelta, notification.dragDetails);
        } else if (_stage == MyTriggerStage.idle &&
            _isAtRefreshEdge(notification.metrics) &&
            pullDelta > 0) {
          _applyPullDelta(pullDelta);
        }
      }
    } else if (notification is OverscrollNotification) {
      final pullDelta = _pullDeltaForNotification(
        notification.metrics,
        notification.overscroll,
        notification.dragDetails,
      );
      if (_stage == MyTriggerStage.pulling) {
        _handlePullingDelta(pullDelta, notification.dragDetails);
      } else if (_stage == MyTriggerStage.idle && pullDelta > 0) {
        _applyPullDelta(pullDelta);
      }
    }
    return false;
  }

  /// Handles a pull update while pulling: release-to-refresh.
  ///
  /// While the user's finger is down ([dragDetails] is not null) the pull
  /// only moves the indicator, past the threshold or back below it, which
  /// cancels the refresh. Once released, the scrollable springs back
  /// (updates without drag details): if the pull was still past
  /// [MyRefreshTrigger.minExtent] at that moment, the refresh starts.
  void _handlePullingDelta(double pullDelta, DragUpdateDetails? dragDetails) {
    if (dragDetails == null && pullDelta < 0 && _currentExtent >= _minExtent) {
      setState(() {
        _scrolling = false;
      });
      unawaited(refresh());
    } else {
      _applyPullDelta(pullDelta);
    }
  }

  bool _isAtRefreshEdge(ScrollMetrics metrics) {
    return widget.reverse
        ? metrics.extentAfter <= 0.0
        : metrics.extentBefore <= 0.0;
  }

  double _pullDeltaForNotification(
    ScrollMetrics metrics,
    double delta,
    DragUpdateDetails? dragDetails,
  ) {
    if (dragDetails != null) {
      final dragDelta = widget.direction == Axis.vertical
          ? dragDetails.delta.dy
          : dragDetails.delta.dx;
      return _physicalReverse ? -dragDelta : dragDelta;
    }

    final axisDirection = metrics.axisDirection;
    final normalizedDelta =
        (axisDirection == AxisDirection.down ||
            axisDirection == AxisDirection.right)
        ? -delta
        : delta;
    return _physicalReverse ? -normalizedDelta : normalizedDelta;
  }

  void _applyPullDelta(double pullDelta) {
    if (_stage == MyTriggerStage.refreshing ||
        _stage == MyTriggerStage.completed ||
        pullDelta == 0) {
      return;
    }

    setState(() {
      _currentExtent = max(0.0, _currentExtent + pullDelta);
      if (_currentExtent == 0) {
        _scrolling = false;
        _stage = MyTriggerStage.idle;
      } else {
        _scrolling = true;
        _stage = MyTriggerStage.pulling;
      }
    });
  }

  /// Triggers a refresh programmatically.
  ///
  /// Initiates the refresh animation and invokes the provided callback or
  /// widget's [MyRefreshTrigger.onRefresh] callback. Can be called from parent widgets to
  /// trigger refresh without user gesture.
  ///
  /// Parameters:
  /// - [refreshCallback]: Optional callback to use instead of
  ///   [MyRefreshTrigger.onRefresh].
  ///
  /// Returns a Future that completes when refresh finishes. Errors thrown by
  /// the callback are reported through [FlutterError.reportError] rather
  /// than rethrown, and end the refresh without the completed stage.
  ///
  /// Overlapping calls run one after another.
  Future<void> refresh([MyFutureVoidCallback? refreshCallback]) async {
    _scrolling = false;
    final int count = ++_currentFutureCount;
    _completeTimer?.cancel();
    // Wait for the refreshes started before this one. _currentFuture never
    // completes with an error.
    while (true) {
      final Future<void>? pending = _currentFuture;
      if (pending == null) break;
      await pending;
      if (!mounted) return;
      if (identical(_currentFuture, pending)) break;
    }
    if (!mounted) {
      return;
    }
    _setRefreshing();
    final Future<bool> future = _refresh(refreshCallback);
    setState(() {
      _currentFuture = future;
    });
    final bool succeeded = await future;
    if (!mounted || count != _currentFutureCount) {
      // A later call is queued behind this one and finishes the refresh.
      return;
    }
    setState(() {
      _currentFuture = null;
      if (!succeeded) {
        _stage = MyTriggerStage.idle;
        _currentExtent = 0;
        return;
      }
      _stage = MyTriggerStage.completed;
      _completeTimer = Timer(_completeDuration, () {
        if (!mounted) {
          return;
        }
        setState(() {
          _stage = MyTriggerStage.idle;
          _currentExtent = 0;
        });
      });
    });
  }

  void _setRefreshing() {
    if (_stage == MyTriggerStage.refreshing) {
      return;
    }
    setState(() {
      _stage = MyTriggerStage.refreshing;
    });
  }

  /// Runs the refresh callback; completes with whether it succeeded.
  Future<bool> _refresh([MyFutureVoidCallback? refresh]) async {
    refresh ??= widget.onRefresh;
    try {
      await refresh?.call();
      return true;
    } catch (exception, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: exception,
          stack: stack,
          library: 'nexa_ui',
          context: ErrorDescription('while running MyRefreshTrigger.onRefresh'),
        ),
      );
      return false;
    }
  }

  @override
  void dispose() {
    _completeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tween = _RefreshTriggerTween(_minExtent);
    return NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: MyAnimatedValueBuilder.animation(
        value:
            _stage == MyTriggerStage.refreshing ||
                _stage == MyTriggerStage.completed
            ? _minExtent
            : _currentExtent,
        duration: _scrolling ? Duration.zero : kDefaultDuration,
        curve: _curve,
        builder: (context, animation) {
          return Stack(
            fit: StackFit.passthrough,
            children: [
              ScrollConfiguration(
                behavior: _RefreshTriggerScrollBehavior(
                  parent: ScrollConfiguration.of(context),
                  trigger: this,
                  physics: _physics,
                  dragDevices: _dragDevices,
                ),
                child: widget.onRefresh == null
                    ? widget.child
                    : Semantics(
                        container: true,
                        customSemanticsActions:
                            <CustomSemanticsAction, VoidCallback>{
                              CustomSemanticsAction(
                                label:
                                    widget.refreshSemanticsLabel ?? 'Refresh',
                              ): () =>
                                  unawaited(refresh()),
                            },
                        child: widget.child,
                      ),
              ),
              AnimatedBuilder(
                animation: animation,
                child: _indicatorBuilder(
                  context,
                  MyRefreshTriggerStage(
                    _stage,
                    tween.animate(animation),
                    widget.direction,
                    widget.reverse,
                  ),
                ),
                builder: (context, child) {
                  return Positioned.fill(
                    child: ClipRect(
                      child: Stack(
                        children: [
                          _wrapPositioned(
                            FractionalTranslation(
                              translation: _offset,
                              child: Transform.translate(
                                offset: widget.direction == Axis.vertical
                                    ? Offset(
                                        0,
                                        _calculateSafeExtent(animation.value),
                                      )
                                    : Offset(
                                        _calculateSafeExtent(animation.value),
                                        0,
                                      ),
                                child: child,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The scroll behavior below a [MyRefreshTrigger].
///
/// Only the primary scrollable of the trigger, the first [Scrollable] below it
/// that scrolls along [MyRefreshTrigger.direction], gets the refresh
/// [physics]. Every other descendant scrollable (nested lists, horizontal
/// carousels, ...) keeps the physics of the [parent] behavior.
class _RefreshTriggerScrollBehavior extends ScrollBehavior {
  const _RefreshTriggerScrollBehavior({
    required this.parent,
    required this.trigger,
    required this.physics,
    required this._dragDevices,
  });

  final ScrollBehavior parent;
  final MyRefreshTriggerState trigger;
  final ScrollPhysics physics;
  final Set<PointerDeviceKind> _dragDevices;

  /// Whether [context] belongs to the primary scrollable of [trigger].
  bool _isPrimaryScrollable(BuildContext context) {
    final Widget scrollable = context.widget;
    if (scrollable is! Scrollable ||
        axisDirectionToAxis(scrollable.axisDirection) !=
            trigger.widget.direction) {
      return false;
    }
    var isPrimary = false;
    context.visitAncestorElements((element) {
      if (element is! StatefulElement) return true;
      if (element.state is ScrollableState) return false;
      if (identical(element.state, trigger)) {
        isPrimary = true;
        return false;
      }
      return true;
    });
    return isPrimary;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return _isPrimaryScrollable(context)
        ? physics
        : parent.getScrollPhysics(context);
  }

  @override
  Set<PointerDeviceKind> get dragDevices => _dragDevices;

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      parent.getPlatform(context);

  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      parent.getMultitouchDragStrategy(context);

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers =>
      parent.pointerAxisModifiers;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => parent.buildScrollbar(context, child, details);

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => parent.buildOverscrollIndicator(context, child, details);

  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      parent.velocityTrackerBuilder(context);

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => parent.getKeyboardDismissBehavior(context);

  @override
  bool shouldNotify(_RefreshTriggerScrollBehavior oldDelegate) {
    return oldDelegate.parent.runtimeType != parent.runtimeType ||
        parent.shouldNotify(oldDelegate.parent) ||
        oldDelegate.physics != physics ||
        !identical(oldDelegate.trigger, trigger) ||
        !setEquals(oldDelegate._dragDevices, _dragDevices);
  }
}

/// Lifecycle stages of a refresh trigger.
///
/// Represents the different states a refresh indicator can be in:
/// - [idle]: No refresh in progress, waiting for user interaction
/// - [pulling]: User is pulling but hasn't reached min extent
/// - [refreshing]: Refresh callback is executing
/// - [completed]: Refresh completed, showing completion state
enum MyTriggerStage {
  /// Idle state, no refresh in progress.
  idle,

  /// Pulling state, user is dragging the indicator.
  pulling,

  /// Refreshing state, async refresh operation is executing.
  refreshing,

  /// Completed state, refresh finished successfully.
  completed,
}

/// Immutable snapshot of refresh trigger state.
///
/// Provides information about the current refresh stage and pull extent
/// to indicator builders for rendering appropriate UI.
class MyRefreshTriggerStage {
  /// Current stage of the refresh lifecycle.
  final MyTriggerStage stage;

  /// Animated pull extent value.
  ///
  /// Range depends on min/max extent configuration. Use [extentValue] for
  /// current numeric value.
  final Animation<double> extent;

  /// Direction of the pull gesture.
  final Axis direction;

  /// Whether the pull direction is reversed.
  final bool reverse;

  /// Creates a refresh trigger stage snapshot.
  const MyRefreshTriggerStage(
    this.stage,
    this.extent,
    this.direction,
    this.reverse,
  );

  /// Current numeric value of the pull extent.
  ///
  /// Convenience getter for `extent.value`.
  double get extentValue => extent.value;
}

/// Custom scroll physics for refresh trigger behavior.
///
/// Enables over-scroll to allow pulling beyond content bounds for refresh.
/// Applied automatically by [MyRefreshTrigger] to its child scrollable.
class MyRefreshTriggerPhysics extends BouncingScrollPhysics {
  /// Creates scroll physics that bounce and always accept user offset.
  const MyRefreshTriggerPhysics({super.parent});

  @override
  MyRefreshTriggerPhysics applyTo(ScrollPhysics? ancestor) {
    return MyRefreshTriggerPhysics(parent: buildParent(ancestor));
  }

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;
}

/// A widget that provides a cross-fade transition between two child widgets.
///
/// This widget is a [StatefulWidget] that manages the animation state and
/// allows for smooth transitions between two widgets. It is useful for
/// scenarios where you want to visually transition between two different
/// UI elements with a fade effect.
///
/// When [child] is replaced by a widget with a different runtime type or key
/// (see [Widget.canUpdate]), the old and new children are cross-faded with
/// [lerp] over [duration]. Otherwise, as with unkeyed children of the same
/// type, the new child replaces the old one in place without a fade: give the
/// children distinct keys to animate between them.
class CrossFadedTransition extends StatefulWidget {
  /// Linearly interpolates the opacity of a widget between two values.
  ///
  /// This method is typically used in animations to create a smooth transition
  /// effect by blending the opacity of a widget over time.
  ///
  /// Returns a [Widget] with the interpolated opacity.
  static Widget lerpOpacity(
    Widget a,
    Widget b,
    double t, {
    AlignmentGeometry alignment = Alignment.center,
  }) {
    if (t == 0) {
      return a;
    } else if (t == 1) {
      return b;
    }
    final double startOpacity = 1 - (t.clamp(0, 0.5) * 2);
    final double endOpacity = t.clamp(0.5, 1) * 2 - 1;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: startOpacity,
            child: Align(alignment: alignment, child: a),
          ),
        ),
        Opacity(opacity: endOpacity, child: b),
      ],
    );
  }

  /// Creates a widget that interpolates between two widgets in a stepwise manner.
  ///
  /// This method is typically used to create a crossfade effect where the transition
  /// between two widgets occurs in discrete steps rather than a smooth animation.
  ///
  /// The interpolation logic and the specific behavior of the step transition
  /// should be defined within the implementation of this method.
  static Widget lerpStep(
    Widget a,
    Widget b,
    double t, {
    AlignmentGeometry alignment = Alignment.center,
  }) {
    if (t == 0) {
      return a;
    } else if (t == 1) {
      return b;
    }
    return Stack(fit: StackFit.passthrough, children: [a, b]);
  }

  /// The widget to be displayed as the child of this widget.
  ///
  /// This is the primary content that will be rendered. A new child with a
  /// different runtime type or key is cross-faded in; any other new child is
  /// shown at once.
  final Widget child;

  /// The duration of the crossfade animation.
  ///
  /// This defines how long the animation should take to transition
  /// between states.
  final Duration duration;

  /// The alignment of the child within the parent widget.
  ///
  /// This property determines how the child widget is aligned within its
  /// parent. For example, you can use [Alignment.center] to center the child,
  /// or [Alignment.topLeft] to align it to the top-left corner.
  ///
  /// Defaults to [Alignment.center] if not specified.
  final AlignmentGeometry alignment;

  /// A builder function that returns a [Widget].
  ///
  /// This function is typically used to create a widget dynamically
  /// based on certain conditions or input parameters.
  final Widget Function(
    Widget a,
    Widget b,
    double t, {
    AlignmentGeometry alignment,
  })
  lerp;

  /// Creates a cross-faded transition widget.
  ///
  /// This widget allows for a smooth transition between two child widgets
  /// by cross-fading them over a specified duration. It is commonly used
  /// to animate changes in the UI where one widget replaces another.
  ///
  /// The transition can be customized by providing parameters such as
  /// animation duration, curve, and alignment.
  const CrossFadedTransition({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.alignment = Alignment.center,
    this.lerp = lerpOpacity,
  });

  @override
  State<CrossFadedTransition> createState() => _CrossFadedTransitionState();
}

class _CrossFadedTransitionState extends State<CrossFadedTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  )..addListener(_onTick);

  /// The child being faded out, or null when no fade is running.
  Widget? _previous;

  /// The child being shown (or faded in).
  late Widget _current = widget.child;

  @override
  void didUpdateWidget(covariant CrossFadedTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    if (Widget.canUpdate(_current, widget.child)) {
      // Same type and key: the child is updated in place, and a running fade
      // keeps going with the updated child.
      _current = widget.child;
      return;
    }
    // A different child: fade from the shown child to the new one.
    _previous = _current;
    _current = widget.child;
    _controller.forward(from: 0).whenCompleteOrCancel(() {
      if (mounted && _controller.isCompleted) {
        setState(() => _previous = null);
      }
    });
  }

  void _onTick() => setState(() {});

  @override
  void dispose() {
    _controller
      ..removeListener(_onTick)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final previous = _previous;
    return AnimatedSize(
      alignment: widget.alignment,
      duration: widget.duration,
      child: previous == null || _controller.isCompleted
          ? _current
          : widget.lerp(
              previous,
              _current,
              _controller.value,
              alignment: widget.alignment,
            ),
    );
  }
}
