// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../my_page_transform.dart';
import '../my_swiper_controller.dart';

/// The number of extra pages added to the item count in loop mode.
const int _kMaxValue = 2000000000;

/// The real page index that item zero maps to in loop mode, so the view can
/// be scrolled backwards as well as forwards.
const int _kMiddleValue = 1000000000;

/// A [PageController] that maps real page indices to render indices.
///
/// In loop mode the real index is offset by a large value so the view can be
/// scrolled in both directions endlessly.
class TransformerPageController extends PageController {
  /// Creates a [TransformerPageController].
  ///
  /// The [initialPage] is a render index, it is converted to a real index
  /// considering [loop], [itemCount] and [reverse].
  TransformerPageController({
    int initialPage = 0,
    super.keepPage,
    super.viewportFraction,
    this.loop = false,
    this.itemCount = 0,
    this.reverse = false,
  }) : super(
         initialPage: TransformerPageController._getRealIndexFromRenderIndex(
           initialPage,
           loop,
           itemCount,
           reverse,
         ),
       );

  /// Whether the pages loop endlessly.
  final bool loop;

  /// The number of pages.
  final int itemCount;

  /// Whether the page order is reversed.
  final bool reverse;

  /// Returns the render index (the index of the item) for real page [index].
  int getRenderIndexFromRealIndex(int index) {
    return _getRenderIndexFromRealIndex(index, loop, itemCount, reverse);
  }

  /// Returns the real number of pages, which is much larger than [itemCount] in
  /// loop mode.
  int getRealItemCount() {
    if (itemCount == 0) return 0;

    return loop ? itemCount + _kMaxValue : itemCount;
  }

  static int _getRenderIndexFromRealIndex(
    int index,
    bool loop,
    int itemCount,
    bool reverse,
  ) {
    if (itemCount == 0) return 0;
    int renderIndex;
    if (loop) {
      renderIndex = index - _kMiddleValue;
      renderIndex = renderIndex % itemCount;
      if (renderIndex < 0) {
        renderIndex += itemCount;
      }
    } else {
      renderIndex = index;
    }
    if (reverse) {
      renderIndex = itemCount - renderIndex - 1;
    }

    return renderIndex;
  }

  /// The real page, without the loop and reverse mapping applied.
  double? get realPage {
    return super.page;
  }

  static double? _getRenderPageFromRealPage(
    double? page,
    bool loop,
    int itemCount,
    bool reverse,
  ) {
    double? renderPage;

    if (loop) {
      renderPage = (page ?? 0) - _kMiddleValue;
      renderPage = renderPage % itemCount;
      if (renderPage < 0) {
        renderPage += itemCount;
      }
    } else {
      renderPage = page;
    }
    if (reverse) {
      renderPage = itemCount - (renderPage ?? 0) - 1;
    }

    return renderPage;
  }

  @override
  double? get page {
    return loop
        ? _getRenderPageFromRealPage(realPage, loop, itemCount, reverse)
        : realPage;
  }

  /// Returns the real page index for the render index [index].
  int getRealIndexFromRenderIndex(int index) {
    return _getRealIndexFromRenderIndex(index, loop, itemCount, reverse);
  }

  static int _getRealIndexFromRenderIndex(
    int index,
    bool loop,
    int itemCount,
    bool reverse,
  ) {
    int result = reverse ? (itemCount - index - 1) : index;
    if (loop) {
      result += _kMiddleValue;
    }
    return result;
  }
}

/// A page view that lets a [MyPageTransformerBase] transform each page while
/// it scrolls.
///
/// Internal to `MySwiper`; not exported.
class TransformerPageView extends StatefulWidget {
  /// Creates a scrollable list that works page by page using widgets that are
  /// created on demand.
  ///
  /// This constructor is appropriate for page views with a large (or infinite)
  /// number of children because the builder is called only for those children
  /// that are actually visible.
  ///
  /// Providing a non-null [itemCount] lets the [PageView] compute the maximum
  /// scroll extent.
  ///
  /// [itemBuilder] will be called only with indices greater than or equal to
  /// zero and less than [itemCount].
  const TransformerPageView({
    required this.transformer,
    required this.itemBuilder,
    required this.itemCount,
    super.key,
    this.index = 0,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.ease,
    this.viewportFraction = 1.0,
    this.loop = false,
    this.scrollDirection = Axis.horizontal,
    this.physics,
    this.pageSnapping = true,
    this.onPageChanged,
    this.controller,
    this.pageController,
  });

  /// Transforms each page while it scrolls.
  ///
  /// See [MyPageTransformerBase] and [MyPageTransformInfo].
  final MyPageTransformerBase? transformer;

  /// Same as [PageView.scrollDirection]
  ///
  /// Defaults to [Axis.horizontal].
  final Axis scrollDirection;

  /// Same as [PageView.physics]
  final ScrollPhysics? physics;

  /// Set to false to disable page snapping, useful for custom scroll behavior.
  /// Same as [PageView.pageSnapping]
  final bool pageSnapping;

  /// Called whenever the page in the center of the viewport changes.
  /// Same as [PageView.onPageChanged]
  final ValueChanged<int>? onPageChanged;

  /// Builds the page for a render index between zero and [itemCount].
  final IndexedWidgetBuilder itemBuilder;

  /// The controller used to move to another page programmatically.
  final MySwiperController? controller;

  /// The duration of programmatic page changes.
  ///
  /// [Duration.zero] jumps to the page instead of animating.
  final Duration duration;

  /// Animation curve
  final Curve curve;

  /// The page controller used by the underlying page view.
  ///
  /// When null a controller is created from [index], [loop], [itemCount] and
  /// [viewportFraction].
  final TransformerPageController? pageController;

  /// Set true to open infinity loop mode.
  final bool loop;

  /// The number of pages.
  ///
  /// Only used when [pageController] is not set.
  final int itemCount;

  /// The fraction of the viewport that each page occupies.
  ///
  /// Only used when [pageController] is not set.
  final double viewportFraction;

  /// The index of the initially shown page.
  final int index;

  @override
  State<StatefulWidget> createState() {
    return _TransformerPageViewState();
  }
}

class _TransformerPageViewState extends State<TransformerPageView> {
  Size? _size;
  int _activeIndex = 0;
  double _currentPixels = 0;
  bool _done = false;

  /// The active index when the current drag started.
  int _fromIndex = 0;

  MyPageTransformerBase? _transformer;

  late TransformerPageController _pageController;

  Widget _buildItemNormal(BuildContext context, int index) {
    final int renderIndex = _pageController.getRenderIndexFromRealIndex(index);
    final Widget child = widget.itemBuilder(context, renderIndex);
    return child;
  }

  Widget _buildItem(BuildContext context, int index) {
    return AnimatedBuilder(
      animation: _pageController,
      builder: (BuildContext c, Widget? w) {
        final int renderIndex = _pageController.getRenderIndexFromRealIndex(
          index,
        );
        Widget child;
        child = widget.itemBuilder(context, renderIndex);

        if (_size == null) return child;

        double position = 0;

        final double page = _pageController.realPage ?? 0;

        if (_transformer != null && _transformer!.reverse) {
          position = page - index;
        } else if (_transformer != null) {
          position = index - page;
        }
        position *= widget.viewportFraction;

        final info = MyPageTransformInfo(
          index: renderIndex,
          width: _size?.width,
          height: _size?.height,
          position: position.clamp(-1.0, 1.0),
          activeIndex: _pageController.getRenderIndexFromRealIndex(
            _activeIndex,
          ),
          fromIndex: _fromIndex,
          forward: _pageController.position.pixels - _currentPixels >= 0,
          done: _done,
          scrollDirection: widget.scrollDirection,
          viewportFraction: widget.viewportFraction,
        );
        return _transformer!.transform(child, info);
      },
    );
  }

  double _calcCurrentPixels() {
    return _currentPixels =
        _pageController.getRenderIndexFromRealIndex(_activeIndex) *
        _pageController.position.viewportDimension *
        widget.viewportFraction;
  }

  @override
  Widget build(BuildContext context) {
    final IndexedWidgetBuilder builder = _transformer == null
        ? _buildItemNormal
        : _buildItem;

    final Widget child = PageView.builder(
      itemBuilder: builder,
      itemCount: _pageController.getRealItemCount(),
      onPageChanged: _onIndexChanged,
      controller: _pageController,
      scrollDirection: widget.scrollDirection,
      physics: widget.physics,
      pageSnapping: widget.pageSnapping,
      reverse: _pageController.reverse,
    );

    if (_transformer == null) return child;

    return NotificationListener(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          _calcCurrentPixels();
          _done = false;
          _fromIndex = _activeIndex;
        } else if (notification is ScrollEndNotification) {
          _calcCurrentPixels();
          _fromIndex = _activeIndex;
          _done = true;
        }

        return false;
      },
      child: child,
    );
  }

  void _onIndexChanged(int index) {
    _activeIndex = index;
    widget.onPageChanged?.call(
      _pageController.getRenderIndexFromRealIndex(index),
    );
  }

  void _onGetSize(_) {
    Size? size;
    if (mounted) {
      final RenderObject? renderObject = context.findRenderObject();
      if (renderObject != null) {
        final Rect bounds = renderObject.paintBounds;
        size = bounds.size;
      }
      _calcCurrentPixels();
      setState(() => _size = size);
    }
  }

  @override
  void initState() {
    _transformer = widget.transformer;
    _pageController = widget.pageController ?? _createPageController();
    _fromIndex = _activeIndex = _pageController.initialPage;

    _controller = widget.controller;
    _controller?.addListener(_onController);

    super.initState();
  }

  @override
  void didUpdateWidget(TransformerPageView oldWidget) {
    _transformer = widget.transformer;
    final int index = widget.index;
    // Swap controllers only when the parent passes a different one. A
    // controller this state created is kept across rebuilds and disposed when
    // replaced, after the PageView has detached from it.
    if (widget.pageController != oldWidget.pageController) {
      final TransformerPageController? owned = widget.pageController == null
          ? null
          : _ownedPageController;
      if (widget.pageController != null) {
        _pageController = widget.pageController!;
        _ownedPageController = null;
      } else {
        _pageController = _createPageController();
      }
      _fromIndex = _activeIndex = _pageController.initialPage;
      if (owned != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => owned.dispose());
      }
      // The PageView's new position inherits the old pixels, so move it to
      // the new controller's initial page once it is attached.
      final TransformerPageController current = _pageController;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && current.hasClients) {
          current.jumpToPage(current.initialPage);
        }
      });
    } else if (index != oldWidget.index &&
        _pageController.getRenderIndexFromRealIndex(_activeIndex) != index &&
        _pageController.hasClients) {
      // Animate to the nearest real page that shows [index], so a looping
      // view does not scroll back through every page to its middle.
      final int current = _pageController.getRenderIndexFromRealIndex(
        _activeIndex,
      );
      final int delta = _pageController.reverse
          ? current - index
          : index - current;
      final int target = _activeIndex + delta;
      _fromIndex = _activeIndex;
      if (widget.duration > Duration.zero) {
        unawaited(
          _pageController.animateToPage(
            target,
            duration: widget.duration,
            curve: widget.curve,
          ),
        );
      } else {
        // Jumping changes the page, and so the parent's state, at once, so
        // wait for the end of this build.
        final TransformerPageController controller = _pageController;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && controller.hasClients) controller.jumpToPage(target);
        });
      }
    }
    if (_transformer != null) {
      WidgetsBinding.instance.addPostFrameCallback(_onGetSize);
    }

    if (_controller != widget.controller) {
      _controller?.removeListener(_onController);
      _controller = widget.controller;
      _controller?.addListener(_onController);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void didChangeDependencies() {
    if (_transformer != null) {
      WidgetsBinding.instance.addPostFrameCallback(_onGetSize);
    }
    super.didChangeDependencies();
  }

  int _calcNextIndex(bool next) {
    int currentIndex = _activeIndex;
    if (_pageController.reverse) {
      if (next) {
        currentIndex--;
      } else {
        currentIndex++;
      }
    } else {
      if (next) {
        currentIndex++;
      } else {
        currentIndex--;
      }
    }

    if (!_pageController.loop) {
      if (currentIndex >= _pageController.itemCount) {
        currentIndex = 0;
      } else if (currentIndex < 0) {
        currentIndex = _pageController.itemCount - 1;
      }
    }

    return currentIndex;
  }

  void _onController() {
    final MySwiperController? controller = _controller;
    final SwiperRequest? request = controller == null
        ? null
        : swiperRequestOf(controller);
    if (controller == null || request == null) return;
    final int index;
    switch (request.command) {
      case SwiperCommand.move:
        index = _pageController.getRealIndexFromRenderIndex(request.index);
      case SwiperCommand.previous:
        index = _calcNextIndex(false);
      case SwiperCommand.next:
        index = _calcNextIndex(true);
      case SwiperCommand.startAutoplay:
      case SwiperCommand.stopAutoplay:
        return;
    }
    if (request.animate && widget.duration > Duration.zero) {
      unawaited(
        _pageController
            .animateToPage(
              index,
              duration: widget.duration,
              curve: widget.curve,
            )
            .whenComplete(() => completeSwiperRequest(controller)),
      );
    } else {
      _pageController.jumpToPage(index);
      completeSwiperRequest(controller);
    }
  }

  MySwiperController? _controller;

  /// The controller this state created because none was passed in.
  TransformerPageController? _ownedPageController;

  TransformerPageController _createPageController() {
    return _ownedPageController = TransformerPageController(
      initialPage: widget.index,
      itemCount: widget.itemCount,
      loop: widget.loop,
      reverse: widget.transformer != null && widget.transformer!.reverse,
    );
  }

  @override
  void dispose() {
    _controller?.removeListener(_onController);
    _ownedPageController?.dispose();
    super.dispose();
  }
}
