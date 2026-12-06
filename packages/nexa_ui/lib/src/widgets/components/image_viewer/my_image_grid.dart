import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../../common/my_gesture_detector.dart';
import '../image/my_image.dart';
import '../text/my_text.dart';

/// A grid of image thumbnails that reports taps.
///
/// When there are more [images] than [numOfShowImages], the last visible cell
/// shows a "+N" overlay with the number of hidden images.
///
/// ```dart
/// MyImageGrid(
///   images: urls,
///   onTap: (images, index) {},
/// )
/// ```
class MyImageGrid extends StatelessWidget {
  /// Creates a [MyImageGrid] showing [images].
  const MyImageGrid({
    required this.images,
    this.gridDelegate,
    super.key,
    this.numOfShowImages = 3,
    this.colorOfNumberWidget,
    this.textStyleOfNumberWidget,
    this.padding = EdgeInsets.zero,
    this.loader,
    this.error,
    this.radius,
    this.reverse = false,
    this.onTap,
  });

  /// The images to show, each in any form accepted by `MyImage.source`.
  final List<Object?> images;

  /// The maximum number of cells shown, defaults to 3.
  ///
  /// The last of them carries the "+N" overlay when images are hidden.
  final int numOfShowImages;

  /// The layout of the grid.
  ///
  /// Defaults to cells of at most 72 logical pixels with 8 pixels of spacing.
  final SliverGridDelegate? gridDelegate;

  /// The padding around the grid, defaults to none.
  final EdgeInsetsGeometry padding;

  /// The color of the "+N" overlay, defaults to translucent black.
  final Color? colorOfNumberWidget;

  /// The text style of the "+N" overlay, defaults to white 36 point text.
  final TextStyle? textStyleOfNumberWidget;

  /// A widget shown in a cell while its image loads.
  final Widget? loader;

  /// A widget shown in a cell when its image cannot be loaded.
  final Widget? error;

  /// The corner radius of the thumbnails, defaults to the medium theme radius.
  final BorderRadius? radius;

  /// Whether the grid runs in reverse: the cells, and the "+N" cell, are laid
  /// out from the end of the scroll axis, as with [ScrollView.reverse].
  final bool reverse;

  /// Called with all [images] and the index of the tapped cell.
  final void Function(List<Object?> images, int index)? onTap;

  /// The number of cells the grid shows.
  int get count {
    if (numOfShowImages > images.length || images.length <= 3) {
      return images.length;
    }

    return numOfShowImages;
  }

  @override
  Widget build(BuildContext context) {
    return images.isEmpty
        ? const SizedBox.shrink()
        : GridView.builder(
            primary: false,
            shrinkWrap: true,
            reverse: reverse,
            itemCount: count,
            padding: padding,
            gridDelegate:
                gridDelegate ??
                SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 72,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
            itemBuilder: (BuildContext context, int index) {
              return _isLastItem(index)
                  ? _buildImageNumbers(index)
                  : _MyGalleryThumbnail(
                      image: images[index],
                      loader: loader,
                      error: error,
                      radius: radius,
                      onTap: () => onTap?.call(images, index),
                    );
            },
          );
  }

  // build last image with number for other images
  Widget _buildImageNumbers(int index) {
    return MyGestureDetector(
      onTap: () => onTap?.call(images, index),
      child: Stack(
        alignment: AlignmentDirectional.center,
        fit: StackFit.expand,
        children: <Widget>[
          _MyGalleryThumbnail(
            image: images[index],
            loader: loader,
            error: error,
            radius: radius,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius ?? MyBorderRadius.medium,
              color: colorOfNumberWidget ?? Colors.black.withValues(alpha: .6),
            ),
            child: Center(
              child: MyText(
                '+${images.length - index}',
                style:
                    textStyleOfNumberWidget ??
                    const TextStyle(color: Colors.white, fontSize: 36),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Check if item is last image in grid to view image or number
  bool _isLastItem(int index) {
    return index < images.length - 1 && index == numOfShowImages - 1;
  }
}

class _MyGalleryThumbnail extends StatelessWidget {
  const _MyGalleryThumbnail({
    required this.image,
    this.radius,
    this.loader,
    this.error,
    this.onTap,
  });

  final Object? image;
  final VoidCallback? onTap;
  final Widget? loader;
  final Widget? error;
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    return MyGestureDetector(
      onTap: onTap,
      child: MyImage(
        source: image,
        fit: BoxFit.cover,
        loader: loader,
        error: error,
        borderRadius: radius,
      ),
    );
  }
}
