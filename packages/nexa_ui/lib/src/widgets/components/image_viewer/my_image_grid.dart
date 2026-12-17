import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../image/my_image.dart';
import '../text/a11y_tappable.dart';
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
    this.semanticLabelBuilder,
  });

  /// The images to show, each in any form accepted by `MyImage.source`.
  final List<Object?> images;

  /// Builds the screen reader label of the image at `index` (zero-based) out
  /// of `count`; defaults to "Image 2 of 5".
  ///
  /// The last tile, which covers the hidden images, adds the visible count,
  /// as in "Image 3 of 8, +6 more". Tiles are buttons when [onTap] is set.
  final String Function(int index, int count)? semanticLabelBuilder;

  String _semanticLabel(int index) =>
      semanticLabelBuilder?.call(index, images.length) ??
      'Image ${index + 1} of ${images.length}';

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

  /// The number of cells the grid shows: [numOfShowImages], or fewer when
  /// there are fewer [images].
  int get count => numOfShowImages.clamp(0, images.length);

  @override
  Widget build(BuildContext context) {
    return count == 0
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
                      semanticLabel: _semanticLabel(index),
                      onTap: onTap == null
                          ? null
                          : () => onTap!.call(images, index),
                    );
            },
          );
  }

  // build last image with number for other images
  Widget _buildImageNumbers(int index) {
    final more = '+${images.length - index}';
    return _labelled(
      label: '${_semanticLabel(index)}, $more more',
      onTap: onTap == null ? null : () => onTap!.call(images, index),
      borderRadius: radius ?? MyBorderRadius.medium,
      child: Stack(
        alignment: AlignmentDirectional.center,
        fit: StackFit.expand,
        children: <Widget>[
          _MyGalleryThumbnail(
            image: images[index],
            loader: loader,
            error: error,
            radius: radius,
            semanticLabel: '',
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius ?? MyBorderRadius.medium,
              color: colorOfNumberWidget ?? Colors.black.withValues(alpha: .6),
            ),
            child: Center(
              child: MyText(
                more,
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
    return index == count - 1 && images.length > count;
  }
}

/// A labelled image tile: a focusable button when [onTap] is set, otherwise
/// a labelled image.
Widget _labelled({
  required String label,
  required VoidCallback? onTap,
  required BorderRadiusGeometry borderRadius,
  required Widget child,
}) {
  if (onTap == null) {
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: child,
    );
  }
  // Grid tiles are 72 pixels wide by default, so no hit area is added.
  return A11yTappable(
    onTap: onTap,
    label: label,
    excludeChildSemantics: true,
    minTapTarget: false,
    borderRadius: borderRadius,
    child: child,
  );
}

class _MyGalleryThumbnail extends StatelessWidget {
  const _MyGalleryThumbnail({
    required this.image,
    required this.semanticLabel,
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

  /// The screen reader label; empty when the tile is labelled by its parent.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tile = MyImage(
      source: image,
      fit: BoxFit.cover,
      loader: loader,
      error: error,
      borderRadius: radius,
      excludeFromSemantics: true,
    );
    if (semanticLabel.isEmpty) return tile;
    return _labelled(
      label: semanticLabel,
      onTap: onTap,
      borderRadius: radius ?? MyBorderRadius.medium,
      child: tile,
    );
  }
}
