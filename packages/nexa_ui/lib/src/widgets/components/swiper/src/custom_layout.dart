// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

part of '../my_swiper.dart';

abstract class _CustomLayoutStateBase<T extends _SubSwiper> extends State<T>
    with SingleTickerProviderStateMixin {
  double _swiperWidth = double.infinity;
  double _swiperHeight = double.infinity;
  Animation<double>? _animation;
  late AnimationController _animationController;
  int? _startIndex;
  int? _animationCount;

  @override
  void initState() {
    _currentIndex = widget.index ?? 0;
    _createAnimationController();
    widget.controller.addListener(_onController);
    super.initState();
  }

  void _createAnimationController() {
    _animationController = AnimationController(vsync: this, value: 0.5);
    final Tween<double> tween = Tween(begin: 0, end: 1);
    _animation = tween.animate(_animationController);
  }

  @override
  void didChangeDependencies() {
    WidgetsBinding.instance.addPostFrameCallback(_getSize);
    super.didChangeDependencies();
  }

  void _getSize(_) {
    afterRender();
  }

  @mustCallSuper
  void afterRender() {
    final RenderObject? renderObject = context.findRenderObject();
    final Size? size = renderObject?.paintBounds.size;
    if (size != null) {
      _swiperWidth = size.width;
      _swiperHeight = size.height;
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(T oldWidget) {
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onController);
      widget.controller.addListener(_onController);
    }

    if (widget.loop != oldWidget.loop) {
      if (!widget.loop) {
        _currentIndex = _ensureIndex(_currentIndex);
      }
    }

    // Follow a new index from the parent. The index this state reports
    // through onIndexChanged comes back here too, but by then it already
    // matches the current item.
    final int? index = widget.index;
    if (index != null &&
        index != oldWidget.index &&
        index != widget.getCorrectIndex(_currentIndex)) {
      _currentIndex = index;
    }

    super.didUpdateWidget(oldWidget);
  }

  int _ensureIndex(int index) {
    if (widget.itemCount == 0) return 0;
    index = index % widget.itemCount;
    if (index < 0) {
      index += widget.itemCount;
    }
    return index;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onController);
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildItem(int i, int realIndex, double animationValue);

  /// Whether a horizontal layout is mirrored for a right-to-left reading
  /// direction: items laid out after the current one move to the left, and
  /// swiping towards the left shows the previous item.
  bool get _mirrored =>
      widget.scrollDirection == Axis.horizontal &&
      Directionality.maybeOf(context) == TextDirection.rtl;

  /// Converts a physical drag distance into one measured from the reading
  /// start, so dragging towards the reading end is positive.
  double _readingDelta(double delta) => _mirrored ? -delta : delta;

  Widget _buildContainer(List<Widget> list) {
    return Stack(children: list);
  }

  Widget _buildAnimation(BuildContext context, Widget? w) {
    final List<Widget> list = [];

    if (_animationCount != null && widget.itemCount > 0) {
      final double? animationValue = _animation?.value;
      for (int i = 0; i < _animationCount!; ++i) {
        int realIndex = _currentIndex + i + (_startIndex ?? 0);
        realIndex = realIndex % widget.itemCount;
        if (realIndex < 0) {
          realIndex += widget.itemCount;
        }
        if (animationValue != null) {
          list.add(_buildItem(i, realIndex, animationValue));
        }
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: _onPanStart,
      onPanEnd: _onPanEnd,
      onPanUpdate: _onPanUpdate,
      child: ClipRect(child: Center(child: _buildContainer(list))),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_animationCount == null) {
      return Container();
    }
    return AnimatedBuilder(
      animation: _animationController,
      builder: _buildAnimation,
    );
  }

  double? _currentValue;
  double? _currentPos;

  bool _lockScroll = false;

  Future<void> _move(double position, {int? nextIndex}) async {
    if (_lockScroll) return;
    try {
      _lockScroll = true;
      await _animationController.animateTo(
        position,
        duration: Duration(milliseconds: widget.duration),
        curve: widget.curve,
      );
      if (nextIndex != null && widget.onIndexChanged != null) {
        widget.onIndexChanged!(widget.getCorrectIndex(nextIndex));
      }
    } catch (exception, stack) {
      _reportSwiperError(exception, stack);
    } finally {
      if (nextIndex != null) {
        try {
          _animationController.value = 0.5;
        } catch (exception, stack) {
          _reportSwiperError(exception, stack);
        }

        _currentIndex = nextIndex;
      }
      _lockScroll = false;
    }
  }

  int _nextIndex() {
    final int index = _currentIndex + 1;
    if (!widget.loop && index >= widget.itemCount - 1) {
      return widget.itemCount - 1;
    }
    return index;
  }

  int _prevIndex() {
    final int index = _currentIndex - 1;
    if (!widget.loop && index < 0) {
      return 0;
    }
    return index;
  }

  void _onController() {
    final MySwiperController controller = widget.controller;
    final SwiperRequest? request = swiperRequestOf(controller);
    if (request == null) return;
    switch (request.command) {
      case SwiperCommand.startAutoplay:
      case SwiperCommand.stopAutoplay:
        return;
      case SwiperCommand.move:
        if (widget.itemCount > 0) _jumpTo(request.index);
        completeSwiperRequest(controller);
      case SwiperCommand.previous:
      case SwiperCommand.next:
        final int target = request.command == SwiperCommand.next
            ? _nextIndex()
            : _prevIndex();
        if (widget.itemCount == 0 || target == _currentIndex) {
          completeSwiperRequest(controller);
          return;
        }
        final double position = request.command == SwiperCommand.next ? 0 : 1;
        unawaited(
          _move(
            position,
            nextIndex: target,
          ).whenComplete(() => completeSwiperRequest(controller)),
        );
    }
  }

  /// Shows the item at [index] without animating.
  void _jumpTo(int index) {
    if (_lockScroll) return;
    final int target = widget.loop
        ? index
        : index.clamp(0, widget.itemCount - 1);
    if (widget.getCorrectIndex(target) ==
        widget.getCorrectIndex(_currentIndex)) {
      return;
    }
    setState(() => _currentIndex = target);
    widget.onIndexChanged?.call(widget.getCorrectIndex(target));
  }

  void _onPanEnd(DragEndDetails details) {
    if (_lockScroll || widget.itemCount == 0) return;

    final double velocity = widget.scrollDirection == Axis.horizontal
        ? _readingDelta(details.velocity.pixelsPerSecond.dx)
        : details.velocity.pixelsPerSecond.dy;

    if ((_animationController.value >= 0.75) || velocity > 500.0) {
      if (_currentIndex <= 0 && !widget.loop) {
        return;
      }
      unawaited(_move(1, nextIndex: _currentIndex - 1));
    } else if ((_animationController.value < 0.25) || velocity < -500.0) {
      if (_currentIndex >= widget.itemCount - 1 && !widget.loop) {
        return;
      }
      unawaited(_move(0, nextIndex: _currentIndex + 1));
    } else {
      unawaited(_move(0.5));
    }
  }

  void _onPanStart(DragStartDetails details) {
    if (_lockScroll || widget.itemCount == 0) return;
    _currentValue = _animationController.value;
    _currentPos = widget.scrollDirection == Axis.horizontal
        ? details.globalPosition.dx
        : details.globalPosition.dy;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_lockScroll || widget.itemCount == 0) return;
    final bool horizontal = widget.scrollDirection == Axis.horizontal;
    final double position = horizontal
        ? details.globalPosition.dx
        : details.globalPosition.dy;
    final double extent = horizontal ? _swiperWidth : _swiperHeight;
    final double delta = position - (_currentPos ?? position);
    double value =
        (_currentValue ?? 0.5) +
        (horizontal ? _readingDelta(delta) : delta) / extent / 2;
    // Without loop, the first and last items cannot be dragged past.
    if (!widget.loop) {
      if (_currentIndex >= widget.itemCount - 1) {
        if (value < 0.5) {
          value = 0.5;
        }
      } else if (_currentIndex <= 0) {
        if (value > 0.5) {
          value = 0.5;
        }
      }
    }

    _animationController.value = value;
  }

  int _currentIndex = 0;
}

double _getValue(List<double> values, double animationValue, int index) {
  double s = values[index];
  if (animationValue >= 0.5) {
    if (index < values.length - 1) {
      s = s + (values[index + 1] - s) * (animationValue - 0.5) * 2.0;
    }
  } else {
    if (index != 0) {
      s = s - (s - values[index - 1]) * (0.5 - animationValue) * 2.0;
    }
  }
  return s;
}

Offset _getOffsetValue(List<Offset> values, double animationValue, int index) {
  final Offset s = values[index];
  double dx = s.dx;
  double dy = s.dy;
  if (animationValue >= 0.5) {
    if (index < values.length - 1) {
      dx = dx + (values[index + 1].dx - dx) * (animationValue - 0.5) * 2.0;
      dy = dy + (values[index + 1].dy - dy) * (animationValue - 0.5) * 2.0;
    }
  } else {
    if (index != 0) {
      dx = dx - (dx - values[index - 1].dx) * (0.5 - animationValue) * 2.0;
      dy = dy - (dy - values[index - 1].dy) * (0.5 - animationValue) * 2.0;
    }
  }
  return Offset(dx, dy);
}

/// Builds a transform around a swiper item from a list of keyframe [values].
///
/// Internal to [MySwiperCustomLayout]; not exported.
///
/// The item at position `i` interpolates between neighbouring entries of
/// [values] as the swipe animation progresses.
abstract class TransformBuilder<T> {
  /// Creates a [TransformBuilder] that interpolates through [values].
  TransformBuilder({required this.values});

  /// The keyframe values, one per item position in the layout.
  List<T> values;

  /// Wraps [widget] in a transform for item position [i].
  ///
  /// [animationValue] is the swipe progress in the range 0 to 1, where 0.5 is
  /// the resting state. When [mirrored] is true (a horizontal swiper in a
  /// right-to-left layout) horizontal geometry is mirrored.
  Widget build(
    int i,
    double animationValue,
    Widget widget, {
    bool mirrored = false,
  });
}

/// A [TransformBuilder] that scales items.
class ScaleTransformBuilder extends TransformBuilder<double> {
  /// Creates a [ScaleTransformBuilder] with scale [values].
  ScaleTransformBuilder({
    required super.values,
    this.alignment = Alignment.center,
  });

  /// The point the items are scaled around; defaults to [Alignment.center].
  final Alignment alignment;

  @override
  Widget build(
    int i,
    double animationValue,
    Widget widget, {
    bool mirrored = false,
  }) {
    final double s = _getValue(values, animationValue, i);
    return Transform.scale(
      scale: s,
      alignment: mirrored ? Alignment(-alignment.x, alignment.y) : alignment,
      child: widget,
    );
  }
}

/// A [TransformBuilder] that changes the opacity of items.
class OpacityTransformBuilder extends TransformBuilder<double> {
  /// Creates an [OpacityTransformBuilder] with opacity [values].
  OpacityTransformBuilder({required super.values});

  @override
  Widget build(
    int i,
    double animationValue,
    Widget widget, {
    bool mirrored = false,
  }) {
    final double v = _getValue(values, animationValue, i);
    return Opacity(opacity: v, child: widget);
  }
}

/// A [TransformBuilder] that rotates items.
class RotateTransformBuilder extends TransformBuilder<double> {
  /// Creates a [RotateTransformBuilder] with rotation angles in radians.
  RotateTransformBuilder({required super.values});

  @override
  Widget build(
    int i,
    double animationValue,
    Widget widget, {
    bool mirrored = false,
  }) {
    final double v = _getValue(values, animationValue, i);
    return Transform.rotate(angle: mirrored ? -v : v, child: widget);
  }
}

/// A [TransformBuilder] that translates items.
class TranslateTransformBuilder extends TransformBuilder<Offset> {
  /// Creates a [TranslateTransformBuilder] with offset [values].
  TranslateTransformBuilder({required super.values});

  @override
  Widget build(
    int i,
    double animationValue,
    Widget widget, {
    bool mirrored = false,
  }) {
    final Offset s = _getOffsetValue(values, animationValue, i);
    return Transform.translate(
      offset: mirrored ? Offset(-s.dx, s.dy) : s,
      child: widget,
    );
  }
}

/// Describes how the [MySwiperLayout.custom] layout of a [MySwiper]
/// transforms its visible items.
///
/// [stateCount] items are laid out at the same time, starting [startIndex]
/// items from the current one. Each `add*` method takes one value per laid
/// out item, and the values are interpolated while the user swipes.
/// Transforms are applied in the order they were added.
///
/// Give the values for a left-to-right layout. In a horizontal swiper under a
/// right-to-left [Directionality] they are mirrored: translations and scale
/// alignments flip horizontally and rotations reverse, matching the swipe
/// direction, which also follows the reading direction.
///
/// ```dart
/// MySwiper(
///   layout: MySwiperLayout.custom,
///   itemWidth: 300,
///   itemHeight: 200,
///   itemCount: 5,
///   itemBuilder: (context, index) => Text('\$index'),
///   customLayout: MySwiperCustomLayout(startIndex: -1, stateCount: 3)
///       .addTranslate([const Offset(-300, 0), Offset.zero, const Offset(300, 0)])
///       .addOpacity([0.5, 1, 0.5]),
/// )
/// ```
class MySwiperCustomLayout {
  /// Creates a [MySwiperCustomLayout].
  MySwiperCustomLayout({required this.stateCount, required this.startIndex});

  /// The registered transforms.
  final List<TransformBuilder<Object>> _builders = [];

  /// The index offset, relative to the current item, of the first laid out
  /// item.
  final int startIndex;

  /// The number of items laid out at the same time.
  final int stateCount;

  /// Adds an opacity transform with the given [values] and returns this.
  MySwiperCustomLayout addOpacity(List<double> values) {
    _builders.add(OpacityTransformBuilder(values: values));
    return this;
  }

  /// Adds a translate transform with the given offset [values] and returns
  /// this.
  MySwiperCustomLayout addTranslate(List<Offset> values) {
    _builders.add(TranslateTransformBuilder(values: values));
    return this;
  }

  /// Adds a scale transform with the given [values] around [alignment] and
  /// returns this.
  MySwiperCustomLayout addScale(List<double> values, Alignment alignment) {
    _builders.add(ScaleTransformBuilder(values: values, alignment: alignment));
    return this;
  }

  /// Adds a rotate transform with the given angles in radians and returns
  /// this.
  MySwiperCustomLayout addRotate(List<double> values) {
    _builders.add(RotateTransformBuilder(values: values));
    return this;
  }
}

class _CustomLayoutSwiper extends _SubSwiper {
  const _CustomLayoutSwiper({
    required super.itemBuilder,
    required super.controller,
    this.option,
    super.itemWidth,
    super.loop,
    super.itemHeight,
    super.onIndexChanged,
    super.curve,
    super.duration,
    super.index,
    super.itemCount,
    super.scrollDirection = null,
  });

  final MySwiperCustomLayout? option;

  @override
  State<StatefulWidget> createState() {
    return _CustomLayoutState();
  }
}

class _CustomLayoutState extends _CustomLayoutStateBase<_CustomLayoutSwiper> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startIndex = widget.option?.startIndex;
    _animationCount = widget.option?.stateCount;
  }

  @override
  void didUpdateWidget(_CustomLayoutSwiper oldWidget) {
    _startIndex = widget.option?.startIndex;
    _animationCount = widget.option?.stateCount;
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget _buildItem(int index, int realIndex, double animationValue) {
    final List<TransformBuilder<Object>>? builders = widget.option?._builders;

    Widget child = SizedBox(
      width: widget.itemWidth,
      height: widget.itemHeight,
      child: widget.itemBuilder(context, realIndex),
    );
    if (builders != null) {
      for (int i = builders.length - 1; i >= 0; --i) {
        final TransformBuilder<Object> builder = builders[i];
        child = builder.build(
          index,
          animationValue,
          child,
          mirrored: _mirrored,
        );
      }
    }

    return child;
  }
}

void _reportSwiperError(Object exception, StackTrace stack) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: exception,
      stack: stack,
      library: 'nexa_ui',
      context: ErrorDescription('while animating MySwiper'),
    ),
  );
}
