import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../flutter_swiper.dart';
import 'transformer_page_view/transformer_page_view.dart';

part 'custom_layout.dart';

/// Signature of a callback that is called with the [index] of a tapped slide.
typedef SwiperOnTap = void Function(int index);

/// Signature of a function that builds the slide for [data] at [index].
typedef SwiperDataBuilder<T> = Widget Function(
  BuildContext context,
  T data,
  int index,
);

/// The default delay between automatic slide changes, in milliseconds.
const int kDefaultAutoplayDelayMs = 3000;

/// The default duration of a slide transition, in milliseconds.
const int kDefaultAutoplayTransactionDuration = 300;

/// The number of extra slides a looping swiper adds to the item count.
const int kMaxValue = 2000000000;

/// The index a looping swiper starts counting from, so it can scroll in both
/// directions.
const int kMiddleValue = 1000000000;

/// The built-in layouts of a [MySwiper].
enum SwiperLayout {
  /// Slides are laid out side by side in a page view.
  DEFAULT,

  /// Slides are stacked on top of each other.
  STACK,

  /// Slides are stacked like cards that can be swiped away.
  TINDER,

  /// Slides are laid out by a [CustomLayoutOption].
  CUSTOM,
}

/// A swiper that shows slides one after another with optional autoplay,
/// pagination and controls.
///
/// The slides are built by [itemBuilder]. Use the [MySwiper.children] and
/// [MySwiper.list] factories for static widgets or data lists.
///
/// ```dart
/// MySwiper(
///   itemCount: 3,
///   itemBuilder: (context, index) => Center(child: Text('Slide \$index')),
///   pagination: const SwiperPagination(),
///   autoplay: true,
/// )
/// ```
class MySwiper extends StatefulWidget {
  /// Creates a swiper of [itemCount] slides built by [itemBuilder].
  const MySwiper({
    required this.itemBuilder,
    required this.itemCount,
    this.indicatorLayout = PageIndicatorLayout.NONE,

    this.transformer,
    this.autoplay = false,
    this.layout = SwiperLayout.DEFAULT,
    this.autoplayDelay = kDefaultAutoplayDelayMs,
    this.autoplayDisableOnInteraction = true,
    this.duration = kDefaultAutoplayTransactionDuration,
    this.onIndexChanged,
    this.index,
    this.onTap,
    this.control,
    this.loop = true,
    this.curve = Curves.ease,
    this.scrollDirection = Axis.horizontal,
    this.pagination,
    this.plugins,
    this.physics,
    super.key,
    this.controller,
    this.customLayoutOption,

    this.containerHeight,
    this.containerWidth,
    this.viewportFraction = 1.0,
    this.itemHeight = double.infinity,
    this.itemWidth = double.infinity,
    this.outer = false,
    this.scale,
    this.fade,
  }) : assert(
         !loop ||
             ((loop &&
                     layout == SwiperLayout.DEFAULT &&
                     (indicatorLayout == PageIndicatorLayout.SCALE ||
                         indicatorLayout == PageIndicatorLayout.COLOR ||
                         indicatorLayout == PageIndicatorLayout.NONE)) ||
                 (loop && layout != SwiperLayout.DEFAULT)),
         'Only support `PageIndicatorLayout.SCALE` and `PageIndicatorLayout.COLOR`when layout==SwiperLayout.DEFAULT in loop mode',
       );

  /// Creates a swiper that shows the given [children].
  factory MySwiper.children({
    required List<Widget> children,
    bool autoplay = false,
    PageTransformer? transformer,
    int autoplayDelay = kDefaultAutoplayDelayMs,
    bool autoplayDisableOnInteraction = true,
    int duration = kDefaultAutoplayTransactionDuration,
    ValueChanged<int>? onIndexChanged,
    int index = 0,
    SwiperOnTap? onTap,
    bool loop = true,
    Curve curve = Curves.ease,
    Axis scrollDirection = Axis.horizontal,
    SwiperPlugin? pagination,
    SwiperPlugin? control,
    List<SwiperPlugin>? plugins,
    MySwiperController? controller,
    Key? key,
    CustomLayoutOption? customLayoutOption,
    ScrollPhysics? physics,
    double? containerHeight,
    double? containerWidth,
    double viewportFraction = 1.0,
    double itemHeight = double.infinity,
    double itemWidth = double.infinity,
    bool outer = false,
    double? scale,
    double? fade,
  }) {
    return MySwiper(
      transformer: transformer,
      customLayoutOption: customLayoutOption,
      containerHeight: containerHeight,
      containerWidth: containerWidth,
      viewportFraction: viewportFraction,
      itemHeight: itemHeight,
      itemWidth: itemWidth,
      outer: outer,
      scale: scale,
      fade: fade,
      autoplay: autoplay,
      autoplayDelay: autoplayDelay,
      autoplayDisableOnInteraction: autoplayDisableOnInteraction,
      duration: duration,
      onIndexChanged: onIndexChanged,
      index: index,
      onTap: onTap,
      curve: curve,
      scrollDirection: scrollDirection,
      pagination: pagination,
      control: control,
      controller: controller,
      loop: loop,
      plugins: plugins,
      physics: physics,
      key: key,
      itemBuilder: (BuildContext context, int index) {
        return children[index];
      },
      itemCount: children.length,
    );
  }

  /// Creates a swiper that shows one slide for each item of [list], built by
  /// [builder].
  factory MySwiper.list({
    required List<dynamic> list,
    required SwiperDataBuilder<dynamic> builder,
    PageTransformer? transformer,
    CustomLayoutOption? customLayoutOption,
    bool autoplay = false,
    int autoplayDelay = kDefaultAutoplayDelayMs,
    bool autoplayDisableOnInteraction = true,
    int duration = kDefaultAutoplayTransactionDuration,
    ValueChanged<int>? onIndexChanged,
    int index = 0,
    SwiperOnTap? onTap,
    bool loop = true,
    Curve curve = Curves.ease,
    Axis scrollDirection = Axis.horizontal,
    SwiperPlugin? pagination,
    SwiperPlugin? control,
    List<SwiperPlugin>? plugins,
    MySwiperController? controller,
    Key? key,
    ScrollPhysics? physics,
    double? containerHeight,
    double? containerWidth,
    double viewportFraction = 1.0,
    double itemHeight = double.infinity,
    double itemWidth = double.infinity,
    bool outer = false,
    double? scale,
    double? fade,
  }) {
    return MySwiper(
      transformer: transformer,
      customLayoutOption: customLayoutOption,
      containerHeight: containerHeight,
      containerWidth: containerWidth,
      viewportFraction: viewportFraction,
      itemHeight: itemHeight,
      itemWidth: itemWidth,
      outer: outer,
      scale: scale,
      fade: fade,
      autoplay: autoplay,
      autoplayDelay: autoplayDelay,
      autoplayDisableOnInteraction: autoplayDisableOnInteraction,
      duration: duration,
      onIndexChanged: onIndexChanged,
      index: index,
      onTap: onTap,
      curve: curve,
      key: key,
      scrollDirection: scrollDirection,
      pagination: pagination,
      control: control,
      controller: controller,
      loop: loop,
      plugins: plugins,
      physics: physics,
      itemBuilder: (BuildContext context, int index) {
        return builder(context, list[index], index);
      },
      itemCount: list.length,
    );
  }

  /// Whether the pagination is placed outside of the swiper, not over it.
  final bool outer;

  /// The height of each slide.
  ///
  /// Only used when [layout] is [SwiperLayout.STACK], [SwiperLayout.TINDER] or
  /// [SwiperLayout.CUSTOM].
  final double itemHeight;

  /// The width of each slide.
  ///
  /// Only used when [layout] is [SwiperLayout.STACK], [SwiperLayout.TINDER] or
  /// [SwiperLayout.CUSTOM].
  final double itemWidth;

  /// The height of the container around the swiper and outer pagination.
  ///
  /// When [containerHeight] or [containerWidth] is set, the swiper is not
  /// expanded to fill the space left by an [outer] pagination.
  final double? containerHeight;

  /// The width of the container around the swiper and outer pagination.
  ///
  /// See [containerHeight].
  final double? containerWidth;

  /// Builds the slide at an index.
  final IndexedWidgetBuilder itemBuilder;

  /// Transforms the slides while they scroll, like a page transformer.
  ///
  /// When set, it is used as is and [scale] and [fade] are ignored.
  final PageTransformer? transformer;

  /// The number of slides.
  final int itemCount;

  /// Called with the new index when the active slide changes.
  final ValueChanged<int>? onIndexChanged;

  /// Whether the swiper changes slides automatically.
  final bool autoplay;

  /// The delay between automatic slide changes, in milliseconds.
  final int autoplayDelay;

  /// Whether autoplay is turned off when the user interacts with the swiper.
  final bool autoplayDisableOnInteraction;

  /// The duration of a slide transition, in milliseconds.
  final int duration;

  /// The axis along which the slides scroll.
  final Axis scrollDirection;

  /// The curve of slide transitions.
  final Curve curve;

  /// Whether the swiper scrolls endlessly, wrapping from the last slide to
  /// the first.
  final bool loop;

  /// The index of the active slide.
  ///
  /// When null the swiper manages the index itself. When set, the swiper shows
  /// this index whenever it differs from the current one.
  final int? index;

  /// Called with the index of a slide when it is tapped.
  final SwiperOnTap? onTap;

  /// The plugin that builds the pagination, for example [SwiperPagination].
  final SwiperPlugin? pagination;

  /// The plugin that builds the previous and next controls, for example
  /// [MySwiperControl].
  final SwiperPlugin? control;

  /// Additional plugins that are drawn over the swiper.
  final List<SwiperPlugin>? plugins;

  /// The controller used to move the swiper and to start or stop autoplay.
  ///
  /// When null the swiper creates its own.
  final MySwiperController? controller;

  /// The scroll physics of the underlying page view.
  final ScrollPhysics? physics;

  /// The fraction of the viewport that each slide occupies.
  final double viewportFraction;

  /// The layout of the slides.
  final SwiperLayout? layout;

  /// The layout description used when [layout] is [SwiperLayout.CUSTOM].
  final CustomLayoutOption? customLayoutOption;

  /// The scale of slides that are not centered.
  ///
  /// When [scale] or [fade] is not null and no [transformer] is given, the
  /// slides are transformed by a [ScaleAndFadeTransformer].
  final double? scale;

  /// The opacity of slides that are not centered.
  ///
  /// Only used when no [transformer] is given; see [scale].
  final double? fade;

  /// The animation of the dot indicator in the default layout.
  ///
  /// Only [PageIndicatorLayout.SCALE], [PageIndicatorLayout.COLOR] and
  /// [PageIndicatorLayout.NONE] are supported when [loop] is true.
  final PageIndicatorLayout indicatorLayout;

  @override
  State<StatefulWidget> createState() {
    return _MySwiperState();
  }
}

abstract class _SwiperTimerMixin extends State<MySwiper> {
  Timer? _timer;

  /// Whether a user drag paused a running autoplay, so the end of the scroll
  /// may resume it. Stops requested through the controller or the widget are
  /// not resumed by scrolling.
  bool _pausedByInteraction = false;

  MySwiperController? _controller;

  /// The controller this state created because none was passed in.
  MySwiperController? _ownedController;

  @override
  void initState() {
    _controller =
        widget.controller ?? (_ownedController = MySwiperController());

    _controller?.addListener(_onController);
    _handleAutoplay();
    super.initState();
  }

  void _onController() {
    switch (_controller?.event) {
      case MySwiperController.START_AUTOPLAY:
        _pausedByInteraction = false;
        if (_timer == null) _startAutoplay();

      case MySwiperController.STOP_AUTOPLAY:
        _pausedByInteraction = false;
        if (_timer != null) _stopAutoplay();
    }
  }

  @override
  void didUpdateWidget(MySwiper oldWidget) {
    if (widget.controller != oldWidget.controller) {
      _controller?.removeListener(_onController);
      if (widget.controller != null) {
        _ownedController?.dispose();
        _ownedController = null;
        _controller = widget.controller;
      } else {
        _controller = _ownedController = MySwiperController();
      }
      _controller?.addListener(_onController);
    }
    _handleAutoplay();
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _controller?.removeListener(_onController);
    _ownedController?.dispose();

    _stopAutoplay();
    super.dispose();
  }

  bool _autoplayEnabled() {
    return _controller?.autoplay ?? widget.autoplay;
  }

  void _handleAutoplay() {
    if (!_autoplayEnabled()) {
      _pausedByInteraction = false;
      _stopAutoplay();
      return;
    }
    // A drag in progress resumes autoplay when it ends.
    if (_timer != null || _pausedByInteraction) return;
    _startAutoplay();
  }

  /// Pauses a running autoplay because the user started dragging.
  void _pauseForInteraction() {
    if (_timer == null) return;
    _stopAutoplay();
    _pausedByInteraction = true;
  }

  /// Resumes autoplay paused by [_pauseForInteraction].
  void _resumeAfterInteraction() {
    if (!_pausedByInteraction) return;
    _pausedByInteraction = false;
    if (_timer == null && _autoplayEnabled()) _startAutoplay();
  }

  void _startAutoplay() {
    assert(_timer == null, 'Timer must be stopped before start!');
    _timer = Timer.periodic(
      Duration(milliseconds: widget.autoplayDelay),
      _onTimer,
    );
  }

  Future<void> _onTimer(Timer timer) async {
    await _controller?.next();
  }

  void _stopAutoplay() {
    if (_timer != null) {
      _timer?.cancel();
      _timer = null;
    }
  }
}

class _MySwiperState extends _SwiperTimerMixin {
  int _activeIndex = 0;

  TransformerPageController? _pageController;

  Widget _wrapTap(BuildContext context, int index) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        widget.onTap?.call(index);
      },
      child: widget.itemBuilder(context, index),
    );
  }

  @override
  void initState() {
    _activeIndex = widget.index ?? 0;
    if (_isPageViewLayout()) {
      _pageController = TransformerPageController(
        initialPage: widget.index ?? 0,
        loop: widget.loop,
        itemCount: widget.itemCount,
        reverse: widget.transformer != null && widget.transformer!.reverse,
        viewportFraction: widget.viewportFraction,
      );
    }
    super.initState();
  }

  @override
  void dispose() {
    // Children (the page view) are unmounted first, so it is detached here.
    _pageController?.dispose();
    _pageController = null;
    super.dispose();
  }

  bool _isPageViewLayout() {
    return widget.layout == null || widget.layout == SwiperLayout.DEFAULT;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  bool _getReverse(MySwiper widget) =>
      widget.transformer != null && widget.transformer!.reverse;

  @override
  void didUpdateWidget(MySwiper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only a changed index moves the swiper; an unchanged one (including the
    // index the swiper itself reported through onIndexChanged) keeps the
    // current slide.
    final int? index = widget.index;
    if (index != null && index != oldWidget.index) {
      _activeIndex = index;
    }
    if (_activeIndex >= widget.itemCount) {
      _activeIndex = math.max(0, widget.itemCount - 1);
    }
    if (_isPageViewLayout()) {
      // The page controller is rebuilt only when its configuration changes,
      // starting at the current slide. Index changes are animated by the page
      // view itself, so they do not interrupt a drag.
      if (_pageController == null ||
          (widget.loop != oldWidget.loop ||
              widget.itemCount != oldWidget.itemCount ||
              widget.viewportFraction != oldWidget.viewportFraction ||
              _getReverse(widget) != _getReverse(oldWidget))) {
        final TransformerPageController? old = _pageController;
        _pageController = TransformerPageController(
          initialPage: _activeIndex,
          loop: widget.loop,
          itemCount: widget.itemCount,
          reverse: _getReverse(widget),
          viewportFraction: widget.viewportFraction,
        );
        // The page view detaches from the old controller in this build.
        if (old != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
        }
      }
    } else {
      scheduleMicrotask(() {
        // So that we have a chance to do `removeListener` in child widgets.
        if (_pageController != null) {
          _pageController?.dispose();
          _pageController = null;
        }
      });
    }
  }

  void _onIndexChanged(int index) {
    setState(() => _activeIndex = index);
    widget.onIndexChanged?.call(index);
  }

  Widget _buildSwiper() {
    IndexedWidgetBuilder itemBuilder;
    if (widget.onTap != null) {
      itemBuilder = _wrapTap;
    } else {
      itemBuilder = widget.itemBuilder;
    }

    if (widget.layout == SwiperLayout.STACK) {
      return _StackSwiper(
        loop: widget.loop,
        itemWidth: widget.itemWidth,
        itemHeight: widget.itemHeight,
        itemCount: widget.itemCount,
        itemBuilder: itemBuilder,
        index: _activeIndex,
        curve: widget.curve,
        duration: widget.duration,
        onIndexChanged: _onIndexChanged,
        controller: _controller!,
        scrollDirection: widget.scrollDirection,
      );
    } else if (_isPageViewLayout()) {
      PageTransformer? transformer = widget.transformer;
      if (transformer == null &&
          (widget.scale != null || widget.fade != null)) {
        transformer = ScaleAndFadeTransformer(
          scale: widget.scale,
          fade: widget.fade,
        );
      }

      final Widget child = TransformerPageView(
        pageController: _pageController,
        loop: widget.loop,
        itemCount: widget.itemCount,
        itemBuilder: itemBuilder,
        transformer: transformer,
        viewportFraction: widget.viewportFraction,
        index: _activeIndex,
        duration: Duration(milliseconds: widget.duration),
        scrollDirection: widget.scrollDirection,
        onPageChanged: _onIndexChanged,
        curve: widget.curve,
        physics: widget.physics,
        controller: _controller,
      );

      if (widget.autoplayDisableOnInteraction && widget.autoplay) {
        return NotificationListener(
          child: child,
          onNotification: (ScrollNotification notification) {
            if (notification.depth != 0) return false;
            if (notification is ScrollStartNotification) {
              if (notification.dragDetails != null) {
                // by human
                _pauseForInteraction();
              }
            } else if (notification is ScrollEndNotification) {
              _resumeAfterInteraction();
            }

            return false;
          },
        );
      }

      return child;
    } else if (widget.layout == SwiperLayout.TINDER) {
      return _TinderSwiper(
        loop: widget.loop,
        itemWidth: widget.itemWidth,
        itemHeight: widget.itemHeight,
        itemCount: widget.itemCount,
        itemBuilder: itemBuilder,
        index: _activeIndex,
        curve: widget.curve,
        duration: widget.duration,
        onIndexChanged: _onIndexChanged,
        controller: _controller!,
        scrollDirection: widget.scrollDirection,
      );
    } else if (widget.layout == SwiperLayout.CUSTOM) {
      return _CustomLayoutSwiper(
        loop: widget.loop,
        option: widget.customLayoutOption,
        itemWidth: widget.itemWidth,
        itemHeight: widget.itemHeight,
        itemCount: widget.itemCount,
        itemBuilder: itemBuilder,
        index: _activeIndex,
        curve: widget.curve,
        duration: widget.duration,
        onIndexChanged: _onIndexChanged,
        controller: _controller!,
        scrollDirection: widget.scrollDirection,
      );
    } else {
      return Container();
    }
  }

  SwiperPluginConfig _ensureConfig(SwiperPluginConfig? config) {
    return config ??= SwiperPluginConfig(
      outer: widget.outer,
      itemCount: widget.itemCount,
      layout: widget.layout,
      indicatorLayout: widget.indicatorLayout,
      pageController: _pageController,
      activeIndex: _activeIndex,
      scrollDirection: widget.scrollDirection,
      controller: _controller!,
      loop: widget.loop,
    );
  }

  List<Widget> _ensureListForStack(
    Widget swiper,
    List<Widget>? listForStack,
    Widget widget,
  ) {
    if (listForStack == null) {
      listForStack = [swiper, widget];
    } else {
      listForStack.add(widget);
    }
    return listForStack;
  }

  @override
  Widget build(BuildContext context) {
    final Widget swiper = _buildSwiper();
    List<Widget>? listForStack;
    SwiperPluginConfig? config;
    if (widget.control != null) {
      // Stack
      config = _ensureConfig(config);
      listForStack = _ensureListForStack(
        swiper,
        listForStack,
        widget.control!.build(context, config),
      );
    }

    if (widget.plugins != null) {
      config = _ensureConfig(config);
      for (final SwiperPlugin plugin in widget.plugins!) {
        listForStack = _ensureListForStack(
          swiper,
          listForStack,
          plugin.build(context, config),
        );
      }
    }
    if (widget.pagination != null) {
      config = _ensureConfig(config);
      if (widget.outer) {
        return _buildOuterPagination(
          widget.pagination!,
          listForStack == null ? swiper : Stack(children: listForStack),
          config,
        );
      } else {
        listForStack = _ensureListForStack(
          swiper,
          listForStack,
          widget.pagination!.build(context, config),
        );
      }
    }

    if (listForStack != null) return Stack(children: listForStack);

    return swiper;
  }

  Widget _buildOuterPagination(
    SwiperPlugin pagination,
    Widget swiper,
    SwiperPluginConfig config,
  ) {
    final List<Widget> list = [];
    //Only support bottom yet!
    if (widget.containerHeight != null || widget.containerWidth != null) {
      list.add(swiper);
    } else {
      list.add(Expanded(child: swiper));
    }

    list.add(Align(child: pagination.build(context, config)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: list,
    );
  }
}

abstract class _SubSwiper extends StatefulWidget {
  const _SubSwiper({
    required this.itemBuilder,
    required this.controller,
    this.loop = false,
    this.itemHeight = double.infinity,
    this.itemWidth = double.infinity,
    this.duration = 0,
    this.curve = Curves.linear,
    this.index,
    this.itemCount = 0,
    this.scrollDirection = Axis.horizontal,
    this.onIndexChanged,
  });

  final IndexedWidgetBuilder itemBuilder;
  final int itemCount;
  final int? index;
  final ValueChanged<int>? onIndexChanged;
  final MySwiperController controller;
  final int duration;
  final Curve curve;
  final double itemWidth;
  final double itemHeight;
  final bool loop;
  final Axis? scrollDirection;

  @override
  State<StatefulWidget> createState();

  int getCorrectIndex(int indexNeedsFix) {
    if (itemCount == 0) return 0;
    int value = indexNeedsFix % itemCount;
    if (value < 0) {
      value += itemCount;
    }
    return value;
  }
}

class _TinderSwiper extends _SubSwiper {
  const _TinderSwiper({
    required super.controller,
    required super.itemBuilder,
    super.curve,
    super.duration,
    super.onIndexChanged,
    super.itemHeight,
    super.itemWidth,
    int super.index = 0,
    super.loop,
    super.itemCount,
    super.scrollDirection = null,
  });

  @override
  State<StatefulWidget> createState() {
    return _TinderState();
  }
}

class _StackSwiper extends _SubSwiper {
  const _StackSwiper({
    required super.controller,
    required super.itemBuilder,
    super.curve,
    super.duration,
    super.onIndexChanged,
    super.itemHeight = 0,
    super.itemWidth = 0,
    int super.index = 0,
    super.loop,
    super.itemCount,
    super.scrollDirection = null,
  });

  @override
  State<StatefulWidget> createState() {
    return _StackViewState();
  }
}

class _TinderState extends _CustomLayoutStateBase<_TinderSwiper> {
  late List<double> scales;
  late List<double> offsetsX;
  late List<double> offsetsY;
  late List<double> opacity;
  late List<double> rotates;

  double getOffsetY(double scale) {
    return widget.itemHeight - widget.itemHeight * scale;
  }

  @override
  void didUpdateWidget(_TinderSwiper oldWidget) {
    _updateValues();
    super.didUpdateWidget(oldWidget);
  }

  @override
  void afterRender() {
    super.afterRender();

    _startIndex = -3;
    _animationCount = 5;
    opacity = [0.0, 0.9, 0.9, 1.0, 0.0, 0.0];
    scales = [0.80, 0.80, 0.85, 0.90, 1.0, 1.0, 1.0];
    rotates = [0.0, 0.0, 0.0, 0.0, 20.0, 25.0];
    _updateValues();
  }

  void _updateValues() {
    if (widget.scrollDirection == Axis.horizontal) {
      offsetsX = [0.0, 0.0, 0.0, 0.0, _swiperWidth, _swiperWidth];
      offsetsY = [0.0, 0.0, -5.0, -10.0, -15.0, -20.0];
    } else {
      offsetsX = [0.0, 0.0, 5.0, 10.0, 15.0, 20.0];

      offsetsY = [0.0, 0.0, 0.0, 0.0, _swiperHeight, _swiperHeight];
    }
  }

  @override
  Widget _buildItem(int i, int realIndex, double animationValue) {
    final double s = _getValue(scales, animationValue, i);
    final double f = _getValue(offsetsX, animationValue, i);
    final double fy = _getValue(offsetsY, animationValue, i);
    final double o = _getValue(opacity, animationValue, i);
    final double a = _getValue(rotates, animationValue, i);

    final Alignment alignment = widget.scrollDirection == Axis.horizontal
        ? Alignment.bottomCenter
        : Alignment.centerLeft;

    return Opacity(
      opacity: o,
      child: Transform.rotate(
        // The rotation values are in degrees.
        angle: a * math.pi / 180.0,
        child: Transform.translate(
          key: ValueKey<int>(_currentIndex + i),
          offset: Offset(f, fy),
          child: Transform.scale(
            scale: s,
            alignment: alignment,
            child: SizedBox(
              width: widget.itemWidth,
              height: widget.itemHeight,
              child: widget.itemBuilder(context, realIndex),
            ),
          ),
        ),
      ),
    );
  }
}

class _StackViewState extends _CustomLayoutStateBase<_StackSwiper> {
  late List<double> scales;
  late List<double> offsets;
  late List<double> opacity;

  void _updateValues() {
    if (widget.scrollDirection == Axis.horizontal) {
      final double space = (_swiperWidth - widget.itemWidth) / 2;
      offsets = [-space, -space / 3 * 2, -space / 3, 0.0, _swiperWidth];
    } else {
      final double space = (_swiperHeight - widget.itemHeight) / 2;
      offsets = [-space, -space / 3 * 2, -space / 3, 0.0, _swiperHeight];
    }
  }

  @override
  void didUpdateWidget(_StackSwiper oldWidget) {
    _updateValues();
    super.didUpdateWidget(oldWidget);
  }

  @override
  void afterRender() {
    super.afterRender();

    //length of the values array below
    _animationCount = 5;

    //Array below this line, '0' index is 1.0 ,witch is the first item show in swiper.
    _startIndex = -3;
    scales = [0.7, 0.8, 0.9, 1.0, 1.0];
    opacity = [0.0, 0.5, 1.0, 1.0, 1.0];

    _updateValues();
  }

  @override
  Widget _buildItem(int i, int realIndex, double animationValue) {
    final double s = _getValue(scales, animationValue, i);
    final double f = _getValue(offsets, animationValue, i);
    final double o = _getValue(opacity, animationValue, i);

    final Offset offset = widget.scrollDirection == Axis.horizontal
        ? Offset(f, 0)
        : Offset(0, f);

    final Alignment alignment = widget.scrollDirection == Axis.horizontal
        ? Alignment.centerLeft
        : Alignment.topCenter;

    return Opacity(
      opacity: o,
      child: Transform.translate(
        key: ValueKey<int>(_currentIndex + i),
        offset: offset,
        child: Transform.scale(
          scale: s,
          alignment: alignment,
          child: SizedBox(
            width: widget.itemWidth,
            height: widget.itemHeight,
            child: widget.itemBuilder(context, realIndex),
          ),
        ),
      ),
    );
  }
}

/// A page transformer that scales and fades the pages that are off-center.
class ScaleAndFadeTransformer extends PageTransformer {
  /// Creates a [ScaleAndFadeTransformer].
  ///
  /// Pages that are fully off-center get the given scale (default 0.8) and
  /// fade, an opacity (default 0.3).
  ScaleAndFadeTransformer({this._fade = 0.3, this._scale = 0.8});

  final double? _scale;
  final double? _fade;

  @override
  Widget transform(Widget item, TransformInfo info) {
    final double position = info.position;
    Widget child = item;
    if (_scale != null) {
      final double scaleFactor = (1 - position.abs()) * (1 - _scale);
      final double scale = _scale + scaleFactor;

      child = Transform.scale(scale: scale, child: item);
    }

    if (_fade != null) {
      final double fadeFactor = (1 - position.abs()) * (1 - _fade);
      final double opacity = _fade + fadeFactor;
      child = Opacity(opacity: opacity, child: child);
    }

    return child;
  }
}
