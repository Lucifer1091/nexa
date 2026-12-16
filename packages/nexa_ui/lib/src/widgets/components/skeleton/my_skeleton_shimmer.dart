import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import './my_skeleton.dart';
import './my_skeleton_rowcol.dart';

/// Shares one shimmer animation among the [MySkeleton]s below it.
///
/// Every skeleton in the subtree reads its highlight position from a single
/// ticker owned by the scope, and the highlight is laid out across the bounds
/// of the scope instead of each placeholder. The bands of all placeholders
/// therefore line up and move together, like one sheet of light passing over
/// the whole loading layout.
///
/// Wrap a loading list or page in a scope:
///
/// ```dart
/// MySkeletonScope(
///   child: ListView(
///     children: [for (var i = 0; i < 20; i++) MySkeleton.lines()],
///   ),
/// )
/// ```
///
/// Skeletons without a scope share an app-wide clock and lay the highlight
/// out across the screen, so they stay in step as well. The ticker only runs
/// while at least one animated skeleton is shown.
class MySkeletonScope extends StatefulWidget {
  /// Creates a [MySkeletonScope] around [child].
  const MySkeletonScope({required this.child, super.key});

  /// The subtree whose skeletons share the animation.
  final Widget child;

  @override
  State<MySkeletonScope> createState() => _MySkeletonScopeState();
}

class _MySkeletonScopeState extends State<MySkeletonScope>
    with SingleTickerProviderStateMixin {
  late final MySkeletonClock _clock = MySkeletonClock(
    vsync: this,
    spaceBox: _spaceBox,
  );

  RenderBox? _spaceBox() {
    if (!mounted) return null;
    final RenderObject? renderObject = context.findRenderObject();
    return renderObject is RenderBox ? renderObject : null;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _MySkeletonScopeData(clock: _clock, child: widget.child);
}

class _MySkeletonScopeData extends InheritedWidget {
  const _MySkeletonScopeData({required this.clock, required super.child});

  final MySkeletonClock clock;

  @override
  bool updateShouldNotify(_MySkeletonScopeData oldWidget) =>
      !identical(clock, oldWidget.clock);
}

// Internal: everything below is not exported from package:nexa_ui.

/// The animation clock shared by skeletons: the time since the shimmer
/// started, driven by one ticker that only runs while a client is active.
///
/// A plain [Listenable] rather than a [ChangeNotifier]: the app-wide [root]
/// clock lives as long as the app and is never disposed.
class MySkeletonClock implements Listenable {
  /// Creates a clock that ticks with a ticker from [vsync], or with a plain
  /// [Ticker] when [vsync] is null. [spaceBox] returns the box across which
  /// the highlight is laid out; when it is null or returns null, the screen
  /// is used.
  MySkeletonClock({this._vsync, this.spaceBox});

  /// The clock of the skeletons that are not inside a [MySkeletonScope].
  static final MySkeletonClock root = MySkeletonClock();

  /// Returns the clock for skeletons at [context]: the one of the nearest
  /// [MySkeletonScope], or [root].
  static MySkeletonClock of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_MySkeletonScopeData>()
          ?.clock ??
      root;

  final TickerProvider? _vsync;

  /// Returns the box across which the highlight is laid out.
  final RenderBox? Function()? spaceBox;

  final Set<Object> _clients = <Object>{};
  final List<VoidCallback> _listeners = <VoidCallback>[];
  Ticker? _ticker;
  Duration _elapsed = Duration.zero;
  Duration _startedAt = Duration.zero;

  /// How long the clock has been running.
  Duration get elapsed => _elapsed;

  /// Whether the ticker of this clock is running.
  @visibleForTesting
  bool get isTicking => _ticker?.isActive ?? false;

  /// Registers [client] as animating when [active] is true, otherwise
  /// unregisters it. The ticker runs while any client is registered.
  void setActive(Object client, {required bool active}) {
    final bool changed = active
        ? _clients.add(client)
        : _clients.remove(client);
    if (!changed) return;
    if (_clients.isEmpty) {
      _stop();
    } else {
      _start();
    }
  }

  void _start() {
    final Ticker ticker = _ticker ??=
        _vsync?.createTicker(_tick) ??
        Ticker(_tick, debugLabel: 'MySkeletonClock');
    if (ticker.isActive) return;
    _startedAt = _elapsed;
    unawaited(ticker.start());
  }

  void _stop() {
    final Ticker? ticker = _ticker;
    if (ticker == null) return;
    ticker.stop();
    // A ticker of a TickerProvider can only be created once; a plain one is
    // released while nothing animates.
    if (_vsync == null) {
      ticker.dispose();
      _ticker = null;
    }
  }

  void _tick(Duration elapsed) {
    _elapsed = _startedAt + elapsed;
    for (final VoidCallback listener in List<VoidCallback>.of(_listeners)) {
      listener();
    }
  }

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  /// Stops and releases the ticker; the clock must not be used afterwards.
  void dispose() {
    _clients.clear();
    _listeners.clear();
    _ticker?.dispose();
    _ticker = null;
  }
}

/// How a skeleton item paints its highlight: the shared [clock] and the
/// [style] of the skeleton.
@immutable
class MySkeletonShimmer {
  /// Creates a [MySkeletonShimmer].
  const MySkeletonShimmer({
    required this.clock,
    required this.style,
    required this.colors,
    required this.screenSize,
    this.textDirection = TextDirection.ltr,
  });

  /// The clock that drives the highlight.
  final MySkeletonClock clock;

  /// The timing, direction and stops of the highlight.
  final MySkeletonStyle style;

  /// The resolved gradient colors.
  final List<Color> colors;

  /// The size of the screen, used when [clock] has no space box.
  final Size screenSize;

  /// The text direction that [MySkeletonDirection.startToEnd] and
  /// [MySkeletonDirection.endToStart] resolve against.
  final TextDirection textDirection;

  /// The position of the highlight, from 0 to 1, after the curve.
  double get progress {
    final int period = style.duration.inMicroseconds;
    if (period <= 0) return 0;
    final double t = (clock.elapsed.inMicroseconds % period) / period;
    return style.curve.transform(t);
  }

  /// Returns the gradient rect, in the coordinates of a space of [space]
  /// size, at [progress].
  ///
  /// The gradient is three times as long as the space and slides by two
  /// space lengths over one period, so the highlight sweeps from half a
  /// length before the space to half a length after it.
  Rect gradientRect(Size space, double progress) {
    final double width = space.width;
    final double height = space.height;
    final bool rtl = textDirection == TextDirection.rtl;
    switch (style.direction) {
      case MySkeletonDirection.startToEnd || MySkeletonDirection.endToStart:
        final bool leftToRight =
            (style.direction == MySkeletonDirection.startToEnd) != rtl;
        final double dx = leftToRight
            ? -width + 2 * width * progress
            : width - 2 * width * progress;
        return Rect.fromLTWH(dx - width, 0, 3 * width, height);
      case MySkeletonDirection.ttb:
        final double dy = -height + 2 * height * progress;
        return Rect.fromLTWH(0, dy - height, width, 3 * height);
      case MySkeletonDirection.btt:
        final double dy = height - 2 * height * progress;
        return Rect.fromLTWH(0, dy - height, width, 3 * height);
    }
  }

  /// The gradient that is laid out over [gradientRect].
  LinearGradient get gradient {
    final bool vertical =
        style.direction == MySkeletonDirection.ttb ||
        style.direction == MySkeletonDirection.btt;
    return LinearGradient(
      begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
      end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
      colors: colors,
      stops: style.stops,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MySkeletonShimmer &&
      identical(other.clock, clock) &&
      other.style == style &&
      listEquals(other.colors, colors) &&
      other.screenSize == screenSize &&
      other.textDirection == textDirection;

  @override
  int get hashCode => Object.hash(
    clock,
    style,
    Object.hashAll(colors),
    screenSize,
    textDirection,
  );
}

/// Paints one skeleton placeholder: a rounded box of [color], or, with a
/// [shimmer], the shared highlight gradient masked by that box.
class MySkeletonItemBox extends SingleChildRenderObjectWidget {
  /// Creates a [MySkeletonItemBox] that paints behind [child].
  const MySkeletonItemBox({
    required this.color,
    required this.borderRadius,
    this.shimmer,
    super.key,
    super.child,
  });

  /// The color of the placeholder; with a [shimmer] only its opacity is used.
  final Color color;

  /// The corner radius of the placeholder.
  final BorderRadius borderRadius;

  /// The highlight, or null for a static placeholder.
  final MySkeletonShimmer? shimmer;

  @override
  MySkeletonItemRenderBox createRenderObject(BuildContext context) =>
      MySkeletonItemRenderBox(
        color: color,
        borderRadius: borderRadius,
        shimmer: shimmer,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    MySkeletonItemRenderBox renderObject,
  ) {
    renderObject
      ..color = color
      ..borderRadius = borderRadius
      ..shimmer = shimmer;
  }
}

/// The render object of a [MySkeletonItemBox].
///
/// It draws the placeholder with a single rounded rect, its shader offset by
/// the position of the box in the shared space, so no layer is pushed.
class MySkeletonItemRenderBox extends RenderProxyBox {
  /// Creates a [MySkeletonItemRenderBox].
  MySkeletonItemRenderBox({
    required this._color,
    required this._borderRadius,
    this._shimmer,
  });

  /// The color of the placeholder.
  Color get color => _color;
  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  /// The corner radius of the placeholder.
  BorderRadius get borderRadius => _borderRadius;
  BorderRadius _borderRadius;
  set borderRadius(BorderRadius value) {
    if (value == _borderRadius) return;
    _borderRadius = value;
    markNeedsPaint();
  }

  /// The highlight, or null for a static placeholder.
  MySkeletonShimmer? get shimmer => _shimmer;
  MySkeletonShimmer? _shimmer;
  set shimmer(MySkeletonShimmer? value) {
    if (value == _shimmer) return;
    if (attached) _shimmer?.clock.removeListener(markNeedsPaint);
    _shimmer = value;
    if (attached) _shimmer?.clock.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  /// The gradient rect of the last paint, in global coordinates, or null when
  /// the last paint had no highlight.
  ///
  /// Placeholders that share a space and a clock report the same rect.
  @visibleForTesting
  Rect? debugGradientRect;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _shimmer?.clock.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _shimmer?.clock.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!size.isEmpty && _color.a > 0) {
      final Rect rect = offset & size;
      final Paint paint = Paint();
      final MySkeletonShimmer? shimmer = _shimmer;
      if (shimmer == null) {
        debugGradientRect = null;
        paint.color = _color;
      } else {
        final Rect gradientRect = _globalGradientRect(shimmer);
        debugGradientRect = gradientRect;
        final Offset globalOrigin = localToGlobal(Offset.zero);
        // Same as masking the gradient with the box (BlendMode.srcIn): the
        // gradient colors, scaled by the opacity of the box color.
        paint
          ..shader = shimmer.gradient.createShader(
            gradientRect.shift(offset - globalOrigin),
          )
          ..color = Color.fromRGBO(0, 0, 0, _color.a);
      }
      context.canvas.drawRRect(_borderRadius.toRRect(rect), paint);
    }
    super.paint(context, offset);
  }

  Rect _globalGradientRect(MySkeletonShimmer shimmer) {
    Offset spaceOrigin = Offset.zero;
    Size spaceSize = shimmer.screenSize;
    final RenderBox? spaceBox = shimmer.clock.spaceBox?.call();
    if (spaceBox != null && spaceBox.attached && spaceBox.hasSize) {
      spaceOrigin = spaceBox.localToGlobal(Offset.zero);
      spaceSize = spaceBox.size;
    }
    if (spaceSize.width <= 0 || spaceSize.height <= 0) {
      spaceOrigin = localToGlobal(Offset.zero);
      spaceSize = size;
    }
    return shimmer.gradientRect(spaceSize, shimmer.progress).shift(spaceOrigin);
  }
}
