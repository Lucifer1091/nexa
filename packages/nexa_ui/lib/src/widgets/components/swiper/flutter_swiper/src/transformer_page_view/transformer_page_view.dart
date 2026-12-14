import 'dart:async';

import 'package:flutter/widgets.dart';

import 'index_controller.dart';

/// The number of extra pages added to the item count in loop mode.
const int kMaxValue = 2000000000;

/// The real page index that item zero maps to in loop mode, so the view can
/// be scrolled backwards as well as forwards.
const int kMiddleValue = 1000000000;

/// The default duration of page transitions, in milliseconds.
const int kDefaultTransactionDuration = 300;

/// Describes the position and state of one page, passed to
/// [PageTransformer.transform].
class TransformInfo {
  /// Creates a [TransformInfo].
  TransformInfo({
    this.index = 0,
    this.position = 0,
    this.width = double.infinity,
    this.height = double.infinity,
    this.activeIndex = 0,
    this.fromIndex = 0,
    this.forward = false,
    this.done = false,
    this.viewportFraction = 0,
    this.scrollDirection,
  });

  /// The `width` of the `TransformerPageView`
  final double? width;

  /// The `height` of the `TransformerPageView`
  final double? height;

  /// How visible the page is, clamped to the range -1 to 1.
  ///
  /// A page that is fully visible in the center has a position of 0. Pages to
  /// the left (or above) have a negative position, reaching -1 when they are
  /// out of view. Pages to the right (or below) are positive, reaching 1 when
  /// out of view.
  final double position;

  /// The `index` of the widget pass to [PageTransformer.transform]
  final int index;

  /// The `activeIndex` of the PageView
  final int activeIndex;

  /// The `activeIndex` of the PageView, from user start to swipe
  /// It will change when user end drag
  final int fromIndex;

  /// Next `index` is greater than this `index`
  final bool forward;

  /// User drag is done.
  final bool done;

  /// Same as [TransformerPageView.viewportFraction]
  final double viewportFraction;

  /// Copy from [TransformerPageView.scrollDirection]
  final Axis? scrollDirection;
}

/// Transforms pages of a [TransformerPageView] as they scroll.
///
/// Implement [transform] to wrap each page in the widgets that produce the
/// desired effect, using the page position in [TransformInfo.position].
abstract class PageTransformer {
  /// Creates a [PageTransformer].
  ///
  /// Set [reverse] when the page view scrolls in reverse.
  PageTransformer({this.reverse = false});

  /// Whether the position of the pages is computed in reverse.
  final bool reverse;

  /// Returns [child] wrapped in the transform described by [info].
  Widget transform(Widget child, TransformInfo info);
}

/// Signature of a function that transforms [child] using [info].
typedef PageTransformerBuilderCallback = Widget Function(
  Widget child,
  TransformInfo info,
);

/// A [PageTransformer] that delegates to a [builder] function.
class PageTransformerBuilder extends PageTransformer {
  /// Creates a [PageTransformerBuilder] that transforms with [builder].
  PageTransformerBuilder({required this.builder, super.reverse});

  /// The function called to transform each page.
  final PageTransformerBuilderCallback builder;

  @override
  Widget transform(Widget child, TransformInfo info) {
    return builder(child, info);
  }
}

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

    return loop ? itemCount + kMaxValue : itemCount;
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
      renderIndex = index - kMiddleValue;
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
      renderPage = (page ?? 0) - kMiddleValue;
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
      result += kMiddleValue;
    }
    return result;
  }
}

/// A page view that lets a [PageTransformer] transform each page while it
/// scrolls.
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
  TransformerPageView({
    required this.transformer,
    required this.itemBuilder,
    required this.itemCount,
    super.key,
    this.index = 0,
    Duration? duration,
    this.curve = Curves.ease,
    this.viewportFraction = 1.0,
    this.loop = false,
    this.scrollDirection = Axis.horizontal,
    this.physics,
    this.pageSnapping = true,
    this.onPageChanged,
    this.controller,
    this.pageController,
  }) : duration =
           duration ?? Duration(milliseconds: kDefaultTransactionDuration);

  /// Creates a [TransformerPageView] from a list of [children].
  factory TransformerPageView.children({
    required PageTransformer transformer,
    required List<Widget> children,
    Key? key,
    int index = 0,
    Duration? duration,
    Curve curve = Curves.ease,
    double viewportFraction = 1.0,
    bool loop = false,
    Axis scrollDirection = Axis.horizontal,
    ScrollPhysics? physics,
    bool pageSnapping = true,
    ValueChanged<int>? onPageChanged,
    IndexController? controller,
    TransformerPageController? pageController,
  }) {
    return TransformerPageView(
      itemCount: children.length,
      itemBuilder: (BuildContext context, int index) {
        return children[index];
      },
      loop: loop,
      pageController: pageController,
      transformer: transformer,
      pageSnapping: pageSnapping,
      key: key,
      index: index,
      duration: duration,
      curve: curve,
      viewportFraction: viewportFraction,
      scrollDirection: scrollDirection,
      physics: physics,
      onPageChanged: onPageChanged,
      controller: controller,
    );
  }

  /// Transforms each page while it scrolls.
  ///
  /// See [PageTransformer] and [TransformInfo].
  final PageTransformer? transformer;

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
  final IndexController? controller;

  /// Animation duration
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

  /// Returns the real page index for the render index [index].
  ///
  /// The result accounts for [reverse] and, in [loop] mode, for the offset of
  /// `kMiddleValue`.
  static int getRealIndexFromRenderIndex({
    bool reverse = false,
    int index = 0,
    int itemCount = 0,
    bool loop = false,
  }) {
    int initPage = reverse ? (itemCount - index - 1) : index;
    if (loop) {
      initPage += kMiddleValue;
    }
    return initPage;
  }

  /// Creates a [PageController] that starts at the real index of [index].
  static PageController createPageController({
    bool reverse = false,
    int index = 0,
    int itemCount = 0,
    bool loop = false,
    double viewportFraction = 0,
  }) {
    return PageController(
      initialPage: getRealIndexFromRenderIndex(
        reverse: reverse,
        index: index,
        itemCount: itemCount,
        loop: loop,
      ),
      viewportFraction: viewportFraction,
    );
  }
}

class _TransformerPageViewState extends State<TransformerPageView> {
  Size? _size;
  int _activeIndex = 0;
  double _currentPixels = 0;
  bool _done = false;

  ///This value will not change until user end drag.
  int _fromIndex = 0;

  PageTransformer? _transformer;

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

        final TransformInfo info = TransformInfo(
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
      onGetSize(size);
    }
  }

  void onGetSize(Size? size) {
    if (mounted) setState(() => _size = size);
  }

  @override
  void initState() {
    _transformer = widget.transformer;
    //  int index = widget.index ?? 0;

    _pageController = widget.pageController ?? _createPageController();
    // int initPage = _getRealIndexFromRenderIndex(index);
    // _pageController = new PageController(initialPage: initPage,viewportFraction: widget.viewportFraction);
    _fromIndex = _activeIndex = _pageController.initialPage;

    _controller = getNotifier();

    if (_controller != null) _controller?.addListener(onChangeNotifier);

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
      unawaited(
        _pageController.animateToPage(
          target,
          duration: widget.duration,
          curve: widget.curve,
        ),
      );
    }
    if (_transformer != null) {
      WidgetsBinding.instance.addPostFrameCallback(_onGetSize);
    }

    if (_controller != getNotifier()) {
      if (_controller != null) {
        _controller!.removeListener(onChangeNotifier);
      }
      _controller = getNotifier();
      if (_controller != null) {
        _controller!.addListener(onChangeNotifier);
      }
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

  ChangeNotifier? getNotifier() {
    return widget.controller;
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

  void onChangeNotifier() {
    final int? event = widget.controller?.event;
    int index;
    switch (event) {
      case IndexController.MOVE:
        {
          index = _pageController.getRealIndexFromRenderIndex(
            widget.controller?.index ?? 0,
          );
        }
      case IndexController.PREVIOUS:
      case IndexController.NEXT:
        {
          index = _calcNextIndex(event == IndexController.NEXT);
        }
      default:
        return;
    }
    if (widget.controller != null && widget.controller!.animation) {
      unawaited(
        _pageController
            .animateToPage(
              index,
              duration: widget.duration,
              curve: widget.curve,
            )
            .whenComplete(widget.controller!.complete),
      );
    } else {
      _pageController.jumpToPage(index);
      widget.controller?.complete();
    }
  }

  ChangeNotifier? _controller;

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
    _controller?.removeListener(onChangeNotifier);
    _ownedPageController?.dispose();
    super.dispose();
  }
}
