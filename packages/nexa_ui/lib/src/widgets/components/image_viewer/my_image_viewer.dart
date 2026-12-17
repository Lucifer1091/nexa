import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../image/my_image.dart';
import '../text/a11y_tappable.dart';

/// The edge of a [MyImageViewer] along which the thumbnails are laid out.
///
/// [start] and [end] follow the ambient [Directionality].
enum MyThumbnailAlignment {
  /// Thumbnails run vertically along the reading-start edge (the left in
  /// left-to-right layouts, the right in right-to-left layouts).
  start,

  /// Thumbnails run vertically along the reading-end edge (the right in
  /// left-to-right layouts, the left in right-to-left layouts).
  end,

  /// Thumbnails run horizontally along the bottom edge.
  bottom,
}

/// The shape of the thumbnails of a [MyImageViewer], set with
/// [MyImageViewer.thumbnailShape].
enum MyThumbnailShape {
  /// Thumbnails, and the border of the selected one, are circular.
  ///
  /// [MyImageViewer.borderRadius] and [MyImageViewer.thumbnailBorderRadius]
  /// are ignored.
  circle,

  /// Thumbnails are rounded rectangles shaped by
  /// [MyImageViewer.borderRadius] and [MyImageViewer.thumbnailBorderRadius].
  custom,
}

/// How the thumbnails of a [MyImageViewer] are positioned relative to the
/// slider.
enum MyThumbnailStyle {
  /// Thumbnails are drawn on top of the image slider.
  overSlider,

  /// Thumbnails are placed beside the image slider.
  nextToSlider,
}

/// An image slider with a strip of selectable thumbnails.
///
/// The images are shown in a swipeable, zoomable page view; the thumbnails
/// scroll along with the current page and jump to an image when tapped.
///
/// ```dart
/// MyImageViewer(
///   images: ['https://example.com/a.jpg', 'https://example.com/b.jpg'],
///   aspectRatio: 4 / 3,
/// )
/// ```
class MyImageViewer extends StatefulWidget {
  /// Creates a [MyImageViewer] showing [images].
  const MyImageViewer({
    required this.images,
    super.key,
    this.initialIndex = 0,
    this.aspectRatio = 16 / 9,
    this.fit,
    this.borderRadius,
    this.thumbnailFit,
    this.thumbnailWidth = 55,
    this.thumbnailHeight = 55,
    this.thumbnailAlignment = MyThumbnailAlignment.bottom,
    this.thumbnailBorderRadius,
    this.thumbnailBorderWidth = 2,
    this.thumbnailBorderColor,
    this.thumbnailShape = MyThumbnailShape.custom,
    this.style = MyThumbnailStyle.nextToSlider,
    this.minZoom = .5,
    this.maxZoom = 10,
    this.reverse = false,
    this.showThumbnails = true,
    this.builder,
    this.semanticLabelBuilder,
  });

  /// The index of the image shown first, defaults to 0.
  final int initialIndex;

  /// The images to show, each in any form accepted by `MyImage.source`.
  final List<Object?> images;

  /// The aspect ratio of the viewer, defaults to 16 / 9.
  final double aspectRatio;

  /// How the images and the thumbnails are fitted in their boxes.
  ///
  /// The images default to [BoxFit.contain] and the thumbnails to
  /// [BoxFit.cover].
  final BoxFit? fit, thumbnailFit;

  /// The width of a thumbnail, defaults to 55.
  final double thumbnailWidth;

  /// The height of a thumbnail, defaults to 55.
  final double thumbnailHeight;

  /// The edge the thumbnails are laid out along, defaults to
  /// [MyThumbnailAlignment.bottom].
  final MyThumbnailAlignment thumbnailAlignment;

  /// The border color of the selected thumbnail.
  final Color? thumbnailBorderColor;

  /// The border width of the selected thumbnail, defaults to 2.
  final double thumbnailBorderWidth;

  /// The corner radii of the thumbnail image and of the thumbnail border.
  ///
  /// They default to the small and the medium theme radius respectively.
  final BorderRadius? borderRadius, thumbnailBorderRadius;

  /// The shape of the thumbnails, defaults to [MyThumbnailShape.custom].
  final MyThumbnailShape thumbnailShape;

  /// Whether the thumbnails are drawn over or next to the slider.
  ///
  /// Defaults to [MyThumbnailStyle.nextToSlider].
  final MyThumbnailStyle style;

  /// The smallest zoom factor of an image, defaults to 0.5.
  final double minZoom;

  /// The largest zoom factor of an image, defaults to 10.
  final double maxZoom;

  /// Whether the pages run in reverse order.
  final bool reverse;

  /// Whether the thumbnails are shown, defaults to `true`.
  final bool showThumbnails;

  /// A builder that lays out the slider and the thumbnails itself.
  ///
  /// When set, [style] is ignored and the thumbnails are always built, so
  /// [showThumbnails] has no effect.
  final Widget Function(BuildContext context, Widget viewer, Widget thumbnails)?
  builder;

  /// Builds the screen reader label of the image at `index` (zero-based) out
  /// of `count`, used for the shown image and its thumbnail.
  ///
  /// Defaults to "Image 2 of 5". Thumbnails are announced as buttons, the
  /// one of the shown image as selected.
  final String Function(int index, int count)? semanticLabelBuilder;

  @override
  State<MyImageViewer> createState() => _MyImageViewerState();
}

class _MyImageViewerState extends State<MyImageViewer> {
  late final PageController _pageController;
  late final ValueNotifier<int> _currentPageNotifier;
  late final ScrollController _thumbnailScrollController;
  static const double _paddingOfBorder = 3;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
    _currentPageNotifier = ValueNotifier(widget.initialIndex);
    _thumbnailScrollController = ScrollController();
    _currentPageNotifier.addListener(_scrollThumbnailToSelected);
  }

  @override
  void didUpdateWidget(covariant MyImageViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _currentPageNotifier.value = widget.initialIndex;
      _pageController.jumpToPage(widget.initialIndex);
      _scrollThumbnailToSelected();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentPageNotifier
      ..removeListener(_scrollThumbnailToSelected)
      ..dispose();
    _thumbnailScrollController.dispose();
    super.dispose();
  }

  void _scrollThumbnailToSelected() {
    if (!_thumbnailScrollController.hasClients) return;

    final selectedIndex = _currentPageNotifier.value;
    // Each thumbnail is its size along the strip's axis plus the border
    // padding. Scrolling by whole items keeps the list's leading padding in
    // front of the selected thumbnail.
    final bool isVertical =
        widget.thumbnailAlignment != MyThumbnailAlignment.bottom;
    final double itemExtent =
        (isVertical ? widget.thumbnailHeight : widget.thumbnailWidth) +
        _paddingOfBorder;
    final ScrollPosition position = _thumbnailScrollController.position;
    double targetOffset = selectedIndex * itemExtent;
    if (position.hasContentDimensions) {
      targetOffset = targetOffset.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
    }

    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _thumbnailScrollController.jumpTo(targetOffset);
      return;
    }
    unawaited(
      _thumbnailScrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      ),
    );
  }

  String _semanticLabel(int index) =>
      widget.semanticLabelBuilder?.call(index, widget.images.length) ??
      'Image ${index + 1} of ${widget.images.length}';

  @override
  Widget build(BuildContext context) {
    if (widget.builder != null) {
      final bool isVertical = switch (widget.thumbnailAlignment) {
        MyThumbnailAlignment.bottom => false,
        MyThumbnailAlignment.start => true,
        MyThumbnailAlignment.end => true,
      };

      return widget.builder!.call(
        context,
        _buildImageSlider(),
        _buildThumbnail(isVertical: isVertical),
      );
    }

    return switch (widget.style) {
      MyThumbnailStyle.overSlider => _buildTheme1(),
      MyThumbnailStyle.nextToSlider => _buildTheme2(),
    };
  }

  Widget _buildTheme1() {
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: Stack(
        children: [
          Positioned.fill(child: _buildImageSlider()),
          if (widget.showThumbnails) _buildThumbnailPosition(),
        ],
      ),
    );
  }

  Widget _buildThumbnailPosition() {
    return switch (widget.thumbnailAlignment) {
      MyThumbnailAlignment.bottom => Positioned(
        left: 0,
        bottom: 5,
        right: 0,
        child: _buildThumbnail(isVertical: false),
      ),
      MyThumbnailAlignment.start => PositionedDirectional(
        top: 5,
        start: 10,
        bottom: 5,
        child: _buildThumbnail(isVertical: true),
      ),
      MyThumbnailAlignment.end => PositionedDirectional(
        top: 5,
        end: 10,
        bottom: 5,
        child: _buildThumbnail(isVertical: true),
      ),
    };
  }

  Widget _buildTheme2() {
    return widget.thumbnailAlignment == MyThumbnailAlignment.bottom
        ? Column(
            children: [
              AspectRatio(
                aspectRatio: widget.aspectRatio,
                child: _buildImageSlider(),
              ),
              if (widget.showThumbnails)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: _buildThumbnail(isVertical: false),
                ),
            ],
          )
        : AspectRatio(
            aspectRatio: widget.aspectRatio,
            // A Row follows the ambient Directionality, so the start strip is
            // on the right in right-to-left layouts, matching overSlider.
            child: Row(
              children: [
                if (widget.showThumbnails &&
                    widget.thumbnailAlignment == MyThumbnailAlignment.start)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: _buildThumbnail(isVertical: true),
                  ),
                Expanded(child: _buildImageSlider()),
                if (widget.showThumbnails &&
                    widget.thumbnailAlignment == MyThumbnailAlignment.end)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: _buildThumbnail(isVertical: true),
                  ),
              ],
            ),
          );
  }

  Widget _buildImageSlider() {
    return PageView.builder(
      reverse: widget.reverse,
      controller: _pageController,
      onPageChanged: (int currentPage) {
        _currentPageNotifier.value = currentPage;
      },
      itemCount: widget.images.length,
      itemBuilder: (context, index) {
        return MyImage(
          fit: widget.fit ?? BoxFit.contain,
          width: double.maxFinite,
          height: double.maxFinite,
          source: widget.images[index],
          type: MyImageType.stretch,
          enableZoom: true,
          minZoom: widget.minZoom,
          maxZoom: widget.maxZoom,
          semanticLabel: _semanticLabel(index),
        );
      },
    );
  }

  Widget _buildThumbnail({required bool isVertical}) {
    return SizedBox(
      width: isVertical
          ? widget.thumbnailWidth + _paddingOfBorder
          : double.infinity,
      height: isVertical
          ? double.infinity
          : widget.thumbnailHeight + _paddingOfBorder,
      child: ValueListenableBuilder<int>(
        valueListenable: _currentPageNotifier,
        builder: (context, currentIndex, _) {
          return DisableScrollbar(
            child: ListView.builder(
              reverse: widget.reverse,
              controller: _thumbnailScrollController,
              scrollDirection: isVertical ? Axis.vertical : Axis.horizontal,
              // Matches the item size used by _scrollThumbnailToSelected and
              // lets the list skip laying out off-screen thumbnails.
              itemExtent:
                  (isVertical
                      ? widget.thumbnailHeight
                      : widget.thumbnailWidth) +
                  _paddingOfBorder,
              itemCount: widget.images.length,
              physics: const ClampingScrollPhysics(),
              padding: isVertical ? null : EdgeInsets.symmetric(horizontal: 4),
              itemBuilder: (context, index) {
                final isSelected = currentIndex == index;
                return _ThumbnailItem(
                  semanticLabel: _semanticLabel(index),
                  isSelected: isSelected,
                  imageUrl: widget.images[index],
                  onTap: () => _onThumbnailTap(index),
                  width: widget.thumbnailWidth,
                  height: widget.thumbnailHeight,
                  borderRadius: widget.borderRadius ?? MyBorderRadius.small,
                  thumbnailBorderRadius:
                      widget.thumbnailBorderRadius ?? MyBorderRadius.medium,
                  borderColor:
                      widget.thumbnailBorderColor ??
                      context.colorScheme.primary,
                  borderWidth: widget.thumbnailBorderWidth,
                  circle: widget.thumbnailShape == MyThumbnailShape.circle,
                  paddingOfBorder: _paddingOfBorder,
                  boxFit: widget.thumbnailFit ?? BoxFit.cover,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _onThumbnailTap(int index) async {
    _currentPageNotifier.value = index;
    _pageController.jumpToPage(index);
  }
}

class _ThumbnailItem extends StatelessWidget {
  const _ThumbnailItem({
    required this.isSelected,
    required this.imageUrl,
    required this.onTap,
    required this.width,
    required this.height,
    required this.borderRadius,
    required this.thumbnailBorderRadius,
    required this.borderColor,
    required this.borderWidth,
    required this.paddingOfBorder,
    required this.circle,
    required this.semanticLabel,
    this.boxFit,
  });

  final String semanticLabel;

  final bool isSelected;
  final Object? imageUrl;
  final VoidCallback onTap;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final BorderRadius thumbnailBorderRadius;
  final Color borderColor;
  final double borderWidth;
  final double paddingOfBorder;
  final bool circle;
  final BoxFit? boxFit;

  @override
  Widget build(BuildContext context) {
    // At least 48 square with the default 55 pixel thumbnails; the list's
    // item extent depends on the thumbnail size, so the hit area is not
    // grown further.
    return A11yTappable(
      onTap: onTap,
      label: semanticLabel,
      selected: isSelected,
      excludeChildSemantics: true,
      minTapTarget: false,
      borderRadius: circle ? null : thumbnailBorderRadius,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      child: Container(
        height: height + paddingOfBorder,
        width: width + paddingOfBorder,
        decoration: BoxDecoration(
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : thumbnailBorderRadius,
          border: Border.all(
            width: borderWidth,
            color: isSelected ? borderColor : Colors.transparent,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: MyImage(
            source: imageUrl,
            fit: boxFit,
            type: circle ? MyImageType.circle : MyImageType.squircle,
            borderRadius: borderRadius,
          ),
        ),
      ),
    );
  }
}
