// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'my_page_transform.dart';
import 'my_swiper_controller.dart';
import 'my_swiper_plugin.dart';
import 'src/transformer_page_view.dart';

part 'src/custom_layout.dart';

/// Signature of a function that builds the slide for [data] at [index].
typedef MySwiperDataBuilder<T> = Widget Function(
  BuildContext context,
  T data,
  int index,
);

/// The default delay between automatic slide changes, in milliseconds.
const int _kDefaultAutoplayDelayMs = 3000;

/// The default duration of a slide transition, in milliseconds.
const int _kDefaultDurationMs = 300;

String _defaultSlideSemanticsLabel(int index, int itemCount) =>
    'Slide ${index + 1} of $itemCount';

/// A swiper that shows slides one after another with optional autoplay,
/// pagination and controls.
///
/// The slides are built by [itemBuilder]. Use [MySwiper.children] for a list
/// of widgets and [MySwiper.list] for a list of data.
///
/// ```dart
/// MySwiper(
///   itemCount: 3,
///   itemBuilder: (context, index) => Center(child: Text('Slide \$index')),
///   pagination: const MySwiperPagination(),
///   autoplay: true,
/// )
/// ```
///
/// Each slide is announced to screen readers as "Slide 2 of 5"; see
/// [slideSemanticsLabel].
class MySwiper extends StatefulWidget {
  /// Creates a swiper of [itemCount] slides built by [itemBuilder].
  const MySwiper({
    required this.itemBuilder,
    required this.itemCount,
    this.indicatorLayout = MyPageIndicatorLayout.none,
    this.transformer,
    this.autoplay = false,
    this.layout = MySwiperLayout.defaultLayout,
    this.autoplayDelay = _kDefaultAutoplayDelayMs,
    this.autoplayDisableOnInteraction = true,
    this.duration = _kDefaultDurationMs,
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
    this.customLayout,
    this.containerHeight,
    this.containerWidth,
    this.viewportFraction = 1.0,
    this.itemHeight = double.infinity,
    this.itemWidth = double.infinity,
    this.outer = false,
    this.scale,
    this.fade,
    this.slideSemanticsLabel,
  }) : assert(
         !loop ||
             layout != MySwiperLayout.defaultLayout ||
             indicatorLayout == MyPageIndicatorLayout.scale ||
             indicatorLayout == MyPageIndicatorLayout.color ||
             indicatorLayout == MyPageIndicatorLayout.none,
         'A looping MySwiper in the default layout only supports the none, '
         'scale and color indicator layouts.',
       );

  /// Creates a swiper that shows the given [children].
  factory MySwiper.children({
    required List<Widget> children,
    bool autoplay = false,
    MyPageTransformerBase? transformer,
    int autoplayDelay = _kDefaultAutoplayDelayMs,
    bool autoplayDisableOnInteraction = true,
    int duration = _kDefaultDurationMs,
    ValueChanged<int>? onIndexChanged,
    int index = 0,
    ValueChanged<int>? onTap,
    bool loop = true,
    Curve curve = Curves.ease,
    Axis scrollDirection = Axis.horizontal,
    MySwiperPlugin? pagination,
    MySwiperPlugin? control,
    List<MySwiperPlugin>? plugins,
    MySwiperController? controller,
    Key? key,
    MySwiperCustomLayout? customLayout,
    ScrollPhysics? physics,
    double? containerHeight,
    double? containerWidth,
    double viewportFraction = 1.0,
    double itemHeight = double.infinity,
    double itemWidth = double.infinity,
    bool outer = false,
    double? scale,
    double? fade,
    String Function(int index, int itemCount)? slideSemanticsLabel,
  }) {
    return MySwiper(
      transformer: transformer,
      customLayout: customLayout,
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
      slideSemanticsLabel: slideSemanticsLabel,
      key: key,
      itemBuilder: (BuildContext context, int index) => children[index],
      itemCount: children.length,
    );
  }

  /// Creates a swiper that shows one slide for each item of [list], built by
  /// [builder].
  ///
  /// ```dart
  /// MySwiper.list(
  ///   list: const ['a', 'b', 'c'],
  ///   builder: (context, String item, index) => Center(child: Text(item)),
  /// )
  /// ```
  static MySwiper list<T>({
    required List<T> list,
    required MySwiperDataBuilder<T> builder,
    MyPageTransformerBase? transformer,
    MySwiperCustomLayout? customLayout,
    bool autoplay = false,
    int autoplayDelay = _kDefaultAutoplayDelayMs,
    bool autoplayDisableOnInteraction = true,
    int duration = _kDefaultDurationMs,
    ValueChanged<int>? onIndexChanged,
    int index = 0,
    ValueChanged<int>? onTap,
    bool loop = true,
    Curve curve = Curves.ease,
    Axis scrollDirection = Axis.horizontal,
    MySwiperPlugin? pagination,
    MySwiperPlugin? control,
    List<MySwiperPlugin>? plugins,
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
    String Function(int index, int itemCount)? slideSemanticsLabel,
  }) {
    return MySwiper(
      transformer: transformer,
      customLayout: customLayout,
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
      slideSemanticsLabel: slideSemanticsLabel,
      itemBuilder: (BuildContext context, int index) =>
          builder(context, list[index], index),
      itemCount: list.length,
    );
  }

  /// Whether the pagination is placed outside of the swiper, not over it.
  final bool outer;

  /// The height of each slide.
  ///
  /// Only used when [layout] is [MySwiperLayout.stack],
  /// [MySwiperLayout.tinder] or [MySwiperLayout.custom].
  final double itemHeight;

  /// The width of each slide.
  ///
  /// Only used when [layout] is [MySwiperLayout.stack],
  /// [MySwiperLayout.tinder] or [MySwiperLayout.custom].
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

  /// Transforms the slides while they scroll, in the
  /// [MySwiperLayout.defaultLayout] layout.
  ///
  /// When set, it is used as is and [scale] and [fade] are ignored.
  final MyPageTransformerBase? transformer;

  /// The number of slides.
  final int itemCount;

  /// Called with the new index when the active slide changes.
  final ValueChanged<int>? onIndexChanged;

  /// Whether the swiper changes slides automatically.
  ///
  /// Autoplay pauses while the swiper cannot be seen: when its [TickerMode]
  /// is disabled (an offstage tab or a route covered by another), and while
  /// the app is not resumed, and while keyboard focus is inside the swiper
  /// or a mouse pointer is over it. It does not run at all when
  /// [MediaQueryData.disableAnimations] or
  /// [MediaQueryData.accessibleNavigation] is set. A
  /// [MySwiperController.startAutoplay] or [MySwiperController.stopAutoplay]
  /// call overrides this value.
  final bool autoplay;

  /// The delay between automatic slide changes, in milliseconds.
  final int autoplayDelay;

  /// Whether autoplay pauses while the user drags the swiper.
  final bool autoplayDisableOnInteraction;

  /// The duration of a slide transition, in milliseconds.
  ///
  /// When [MediaQueryData.disableAnimations] is set, slides change without
  /// animating.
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
  final ValueChanged<int>? onTap;

  /// The plugin that builds the pagination, for example
  /// `MySwiperPagination`.
  final MySwiperPlugin? pagination;

  /// The plugin that builds the previous and next controls, for example
  /// `MySwiperControl`.
  final MySwiperPlugin? control;

  /// Additional plugins that are drawn over the swiper.
  final List<MySwiperPlugin>? plugins;

  /// The controller used to move the swiper and to start or stop autoplay.
  ///
  /// When null the swiper creates its own.
  final MySwiperController? controller;

  /// The scroll physics of the underlying page view.
  final ScrollPhysics? physics;

  /// The fraction of the viewport that each slide occupies.
  final double viewportFraction;

  /// The layout of the slides.
  final MySwiperLayout? layout;

  /// The layout description used when [layout] is [MySwiperLayout.custom].
  final MySwiperCustomLayout? customLayout;

  /// The scale of slides that are not centered.
  ///
  /// When [scale] or [fade] is not null and no [transformer] is given, the
  /// slides are transformed by a [MyPageTransformer] with these values.
  final double? scale;

  /// The opacity of slides that are not centered.
  ///
  /// Only used when no [transformer] is given; see [scale].
  final double? fade;

  /// The animation of the dot pagination in the default layout.
  ///
  /// Only [MyPageIndicatorLayout.scale], [MyPageIndicatorLayout.color] and
  /// [MyPageIndicatorLayout.none] are supported when [loop] is true.
  final MyPageIndicatorLayout indicatorLayout;

  /// Returns the label screen readers announce for the slide at the
  /// zero-based `index` out of `itemCount` slides.
  ///
  /// Defaults to `Slide 2 of 5` style English labels; pass a function to
  /// localize them.
  final String Function(int index, int itemCount)? slideSemanticsLabel;

  @override
  State<StatefulWidget> createState() {
    return _MySwiperState();
  }
}

/// Runs the autoplay timer, pausing it while the swiper cannot be seen.
abstract class _SwiperAutoplayState extends State<MySwiper>
    with WidgetsBindingObserver {
  Timer? _timer;

  /// Whether a user drag paused a running autoplay, so the end of the scroll
  /// may resume it. Stops requested through the controller or the widget are
  /// not resumed by scrolling.
  bool _pausedByInteraction = false;

  late MySwiperController _controller;

  /// The controller this state created because none was passed in.
  MySwiperController? _ownedController;

  /// Whether the enclosing [TickerMode] is enabled.
  bool _tickerEnabled = true;

  /// Whether the app is in the [AppLifecycleState.resumed] state.
  bool _appResumed = true;

  /// Whether the platform asked to reduce or remove animations.
  bool _disableAnimations = false;

  /// Whether an accessibility service drives navigation.
  bool _accessibleNavigation = false;

  /// Whether keyboard focus is inside the swiper (on an arrow, a pagination
  /// dot or a focusable slide).
  bool _focusWithin = false;

  /// Whether a mouse pointer is over the swiper.
  bool _hovered = false;

  /// Pauses autoplay while focus is inside the swiper and resumes it after.
  void _handleFocusWithin(bool focused) {
    if (_focusWithin == focused) return;
    _focusWithin = focused;
    _handleAutoplay();
  }

  /// Pauses autoplay while a mouse pointer is over the swiper.
  void _handleHover(bool hovered) {
    if (_hovered == hovered) return;
    _hovered = hovered;
    _handleAutoplay();
  }

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ?? (_ownedController = MySwiperController());
    _controller.addListener(_onController);
    WidgetsBinding.instance.addObserver(this);
    final AppLifecycleState? state = WidgetsBinding.instance.lifecycleState;
    _appResumed = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    _accessibleNavigation = MediaQuery.accessibleNavigationOf(context);
    _handleAutoplay();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    _handleAutoplay();
  }

  void _onController() {
    switch (swiperRequestOf(_controller)?.command) {
      case SwiperCommand.startAutoplay:
        _pausedByInteraction = false;
        _handleAutoplay();
      case SwiperCommand.stopAutoplay:
        _pausedByInteraction = false;
        _stopAutoplay();
      case SwiperCommand.move:
      case SwiperCommand.next:
      case SwiperCommand.previous:
      case null:
        break;
    }
  }

  @override
  void didUpdateWidget(MySwiper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _controller.removeListener(_onController);
      _ownedController?.dispose();
      _ownedController = null;
      _controller =
          widget.controller ?? (_ownedController = MySwiperController());
      _controller.addListener(_onController);
    }
    _handleAutoplay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_onController);
    _ownedController?.dispose();
    _stopAutoplay();
    super.dispose();
  }

  /// Whether autoplay is requested and the swiper can be seen.
  bool _autoplayEnabled() {
    return (_controller.autoplay ?? widget.autoplay) &&
        _tickerEnabled &&
        _appResumed &&
        !_disableAnimations &&
        !_accessibleNavigation &&
        !_focusWithin &&
        !_hovered;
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
    await _controller.next();
  }

  void _stopAutoplay() {
    _timer?.cancel();
    _timer = null;
  }
}

class _MySwiperState extends _SwiperAutoplayState {
  int _activeIndex = 0;

  TransformerPageController? _pageController;

  /// The duration of slide transitions, zero when animations are disabled.
  int get _durationMs => _disableAnimations ? 0 : widget.duration;

  /// Builds the slide at [index] with its tap handler and semantics.
  Widget _buildItem(BuildContext context, int index) {
    Widget child = widget.itemBuilder(context, index);
    final ValueChanged<int>? onTap = widget.onTap;
    if (onTap != null) {
      child = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: child,
      );
    }
    final label = (widget.slideSemanticsLabel ?? _defaultSlideSemanticsLabel)(
      index,
      widget.itemCount,
    );
    return Semantics(container: true, label: label, child: child);
  }

  @override
  void initState() {
    _activeIndex = widget.index ?? 0;
    if (_isPageViewLayout()) {
      _pageController = TransformerPageController(
        initialPage: widget.index ?? 0,
        loop: widget.loop,
        itemCount: widget.itemCount,
        reverse: _getReverse(widget),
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
    return widget.layout == null ||
        widget.layout == MySwiperLayout.defaultLayout;
  }

  bool _getReverse(MySwiper widget) => widget.transformer?.reverse ?? false;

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
        _pageController?.dispose();
        _pageController = null;
      });
    }
  }

  void _onIndexChanged(int index) {
    setState(() => _activeIndex = index);
    widget.onIndexChanged?.call(index);
  }

  Widget _buildSwiper() {
    switch (widget.layout) {
      case MySwiperLayout.stack:
        return _StackSwiper(
          loop: widget.loop,
          itemWidth: widget.itemWidth,
          itemHeight: widget.itemHeight,
          itemCount: widget.itemCount,
          itemBuilder: _buildItem,
          index: _activeIndex,
          curve: widget.curve,
          duration: _durationMs,
          onIndexChanged: _onIndexChanged,
          controller: _controller,
          scrollDirection: widget.scrollDirection,
        );
      case MySwiperLayout.tinder:
        return _TinderSwiper(
          loop: widget.loop,
          itemWidth: widget.itemWidth,
          itemHeight: widget.itemHeight,
          itemCount: widget.itemCount,
          itemBuilder: _buildItem,
          index: _activeIndex,
          curve: widget.curve,
          duration: _durationMs,
          onIndexChanged: _onIndexChanged,
          controller: _controller,
          scrollDirection: widget.scrollDirection,
        );
      case MySwiperLayout.custom:
        return _CustomLayoutSwiper(
          loop: widget.loop,
          option: widget.customLayout,
          itemWidth: widget.itemWidth,
          itemHeight: widget.itemHeight,
          itemCount: widget.itemCount,
          itemBuilder: _buildItem,
          index: _activeIndex,
          curve: widget.curve,
          duration: _durationMs,
          onIndexChanged: _onIndexChanged,
          controller: _controller,
          scrollDirection: widget.scrollDirection,
        );
      case MySwiperLayout.defaultLayout:
      case null:
        return _buildPageView();
    }
  }

  Widget _buildPageView() {
    MyPageTransformerBase? transformer = widget.transformer;
    if (transformer == null && (widget.scale != null || widget.fade != null)) {
      transformer = MyPageTransformer(scale: widget.scale, fade: widget.fade);
    }

    final Widget child = TransformerPageView(
      pageController: _pageController,
      loop: widget.loop,
      itemCount: widget.itemCount,
      itemBuilder: _buildItem,
      transformer: transformer,
      viewportFraction: widget.viewportFraction,
      index: _activeIndex,
      duration: Duration(milliseconds: _durationMs),
      scrollDirection: widget.scrollDirection,
      onPageChanged: _onIndexChanged,
      curve: widget.curve,
      physics: widget.physics,
      controller: _controller,
    );

    if (!widget.autoplayDisableOnInteraction || !widget.autoplay) return child;

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification.depth != 0) return false;
        if (notification is ScrollStartNotification) {
          // Only a drag by the user pauses autoplay.
          if (notification.dragDetails != null) _pauseForInteraction();
        } else if (notification is ScrollEndNotification) {
          _resumeAfterInteraction();
        }
        return false;
      },
      child: child,
    );
  }

  MySwiperPluginConfig _buildConfig() {
    return MySwiperPluginConfig(
      outer: widget.outer,
      itemCount: widget.itemCount,
      layout: widget.layout,
      indicatorLayout: widget.indicatorLayout,
      pageController: _pageController,
      activeIndex: _activeIndex,
      scrollDirection: widget.scrollDirection,
      controller: _controller,
      loop: widget.loop,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Autoplay pauses while the user is on the swiper with the keyboard or
    // the mouse, so moving content never runs under them (WCAG 2.2.2).
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _handleFocusWithin,
      child: MouseRegion(
        onEnter: (_) => _handleHover(true),
        onExit: (_) => _handleHover(false),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final Widget swiper = _buildSwiper();
    final MySwiperPlugin? control = widget.control;
    final List<MySwiperPlugin> plugins = widget.plugins ?? const [];
    final MySwiperPlugin? pagination = widget.pagination;
    if (control == null && plugins.isEmpty && pagination == null) {
      return swiper;
    }

    final MySwiperPluginConfig config = _buildConfig();
    final List<Widget> overlays = [
      if (control != null) control.build(context, config),
      for (final MySwiperPlugin plugin in plugins)
        plugin.build(context, config),
      if (pagination != null && !widget.outer)
        pagination.build(context, config),
    ];
    final Widget body = overlays.isEmpty
        ? swiper
        : Stack(children: [swiper, ...overlays]);

    if (pagination != null && widget.outer) {
      return _buildOuterPagination(pagination, body, config);
    }
    return body;
  }

  /// Places [pagination] below [swiper].
  Widget _buildOuterPagination(
    MySwiperPlugin pagination,
    Widget swiper,
    MySwiperPluginConfig config,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.containerHeight != null || widget.containerWidth != null)
          swiper
        else
          Expanded(child: swiper),
        Align(child: pagination.build(context, config)),
      ],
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
    // Cards leave towards the reading end, so mirror in right-to-left.
    final double sign = _mirrored ? -1 : 1;

    return Opacity(
      opacity: o,
      child: Transform.rotate(
        // The rotation values are in degrees.
        angle: sign * a * math.pi / 180.0,
        child: Transform.translate(
          key: ValueKey<int>(_currentIndex + i),
          offset: Offset(sign * f, fy),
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

    // The number of laid out items, the length of the value lists below.
    _animationCount = 5;
    // The first laid out item is three before the current one, so the
    // current item is at index 3 of the value lists.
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

    // Earlier items stack towards the reading start, so mirror the offset
    // and the scale origin in right-to-left.
    final Offset offset = widget.scrollDirection == Axis.horizontal
        ? Offset(_mirrored ? -f : f, 0)
        : Offset(0, f);

    final Alignment alignment = widget.scrollDirection == Axis.horizontal
        ? (_mirrored ? Alignment.centerRight : Alignment.centerLeft)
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
