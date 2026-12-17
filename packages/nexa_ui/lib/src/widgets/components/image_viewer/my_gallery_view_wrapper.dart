import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../image/my_image.dart';
import '../text/a11y_tappable.dart';
import './my_image_model.dart';

// to view image in full screen
/// A full-screen page that shows a gallery of zoomable images.
///
/// The images are shown in a swipeable page view with an optional app bar and
/// thumbnail strip, and it can be closed by swiping vertically. Push it as a
/// route, for example from the `onTap` of a `MyImageGrid`.
class GalleryImageViewWrapper extends StatefulWidget {
  /// Creates a [GalleryImageViewWrapper] showing [galleryItems].
  const GalleryImageViewWrapper({
    required this.galleryItems,
    required this.minScale,
    required this.maxScale,
    required this.radius,
    required this.reverse,
    required this.showListInGalley,
    required this.showAppBar,
    required this.closeWhenSwipeUp,
    required this.closeWhenSwipeDown,
    this.titleGallery,
    this.backgroundColor,
    this.initialIndex,
    this.loadingWidget,
    this.errorWidget,
    super.key,
  });

  /// The background color of the page.
  final Color? backgroundColor;

  /// The index of the image shown first, defaults to 0.
  final int? initialIndex;

  /// The images to show.
  final List<MyImageModel> galleryItems;

  /// The app bar title, defaults to [MyTranslations.gallery].
  final String? titleGallery;

  /// A widget shown while an image loads.
  final Widget? loadingWidget;

  /// A widget shown when an image cannot be loaded.
  final Widget? errorWidget;

  /// The smallest zoom factor of an image.
  final double minScale;

  /// The largest zoom factor of an image.
  final double maxScale;

  /// The corner radius of the images and of the thumbnails.
  ///
  /// When null the images are not rounded and the thumbnails use the medium
  /// theme radius.
  final BorderRadius? radius;

  /// Whether the pages run in reverse order.
  final bool reverse;

  /// Whether a strip of thumbnails is shown below the page view.
  final bool showListInGalley;

  /// Whether an app bar with the title is shown.
  final bool showAppBar;

  /// Whether swiping up closes the page.
  final bool closeWhenSwipeUp;

  /// Whether swiping down closes the page.
  final bool closeWhenSwipeDown;

  @override
  State<StatefulWidget> createState() {
    return _GalleryImageViewWrapperState();
  }
}

class _GalleryImageViewWrapperState extends State<GalleryImageViewWrapper> {
  /// The size of a thumbnail slot: the selected thumbnail (70) plus its
  /// horizontal padding (5 on each side).
  static const double _thumbnailExtent = 80;

  late final PageController _controller = PageController(
    initialPage: widget.initialIndex ?? 0,
  );
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialIndex ?? 0;
    _controller.addListener(() {
      final page = _controller.page?.round() ?? _currentPage;
      if (page != _currentPage) setState(() => _currentPage = page);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: Text(
                widget.titleGallery ?? MyTranslations.of(context).gallery,
              ),
            )
          : null,
      backgroundColor: widget.backgroundColor,
      body: SafeArea(
        child: Container(
          constraints: BoxConstraints.expand(
            height: MediaQuery.of(context).size.height,
          ),
          child: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  onVerticalDragEnd: (details) {
                    if (widget.closeWhenSwipeUp &&
                        details.primaryVelocity! < 0) {
                      //'up'
                      Navigator.of(context).pop();
                    }
                    if (widget.closeWhenSwipeDown &&
                        details.primaryVelocity! > 0) {
                      // 'down'
                      Navigator.of(context).pop();
                    }
                  },
                  child: PageView.builder(
                    reverse: widget.reverse,
                    controller: _controller,
                    itemCount: widget.galleryItems.length,
                    itemBuilder: (context, index) =>
                        _buildImage(widget.galleryItems[index]),
                  ),
                ),
              ),
              if (widget.showListInGalley)
                SizedBox(
                  height: _thumbnailExtent,
                  // Built lazily, so only the visible thumbnails are built
                  // and decoded, however long the gallery is.
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemExtent: _thumbnailExtent,
                    itemCount: widget.galleryItems.length,
                    itemBuilder: (context, index) =>
                        _buildLitImage(widget.galleryItems[index]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // build image with zooming
  Widget _buildImage(MyImageModel item) {
    return Hero(
      tag: item.heroTag,
      child: InteractiveViewer(
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        child: Center(
          child: ClipRRect(
            borderRadius: widget.radius ?? BorderRadius.zero,
            child: MyImage(
              source: item.source,
              type: MyImageType.fitWidth,
              semanticLabel: _label(item),
              loader: widget.loadingWidget,
              error: widget.errorWidget,
            ),
          ),
        ),
      ),
    );
  }

  String _label(MyImageModel item) =>
      'Image ${item.index + 1} of ${widget.galleryItems.length}';

  // build image with zooming
  Widget _buildLitImage(MyImageModel item) {
    // Centered so the unselected thumbnails keep their smaller size in the
    // fixed-extent slot.
    return Center(
      child: A11yTappable(
        onTap: () {
          setState(() {
            _controller.jumpToPage(item.index);
          });
        },
        label: _label(item),
        selected: _currentPage == item.index,
        excludeChildSemantics: true,
        borderRadius: widget.radius,
        child: MyImage(
          source: item.source,
          height: _currentPage == item.index ? 70 : 60,
          width: _currentPage == item.index ? 70 : 60,
          fit: BoxFit.cover,
          borderRadius: widget.radius,
          error: widget.errorWidget,
          loader: widget.loadingWidget,
        ),
      ),
    );
  }
}
