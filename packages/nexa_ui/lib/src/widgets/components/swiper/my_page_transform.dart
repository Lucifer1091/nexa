// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

import 'package:material_ui/material_ui.dart';

/// Describes the position and state of one page, passed to
/// [MyPageTransformerBase.transform].
class MyPageTransformInfo {
  /// Creates a [MyPageTransformInfo].
  const MyPageTransformInfo({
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

  /// The width of the page view.
  final double? width;

  /// The height of the page view.
  final double? height;

  /// How visible the page is, clamped to the range -1 to 1.
  ///
  /// A page that is fully visible in the center has a position of 0. Pages
  /// before it (towards the reading start, or above) have a negative
  /// position, reaching -1 when they are out of view. Pages after it (towards
  /// the reading end, or below) are positive, reaching 1 when out of view. In
  /// a right-to-left layout a horizontal swiper's later pages are on the left,
  /// as in a [PageView].
  final double position;

  /// The index of the page being transformed.
  final int index;

  /// The index of the active page.
  final int activeIndex;

  /// The index of the active page when the current drag started; it changes
  /// when the drag ends.
  final int fromIndex;

  /// Whether the pages are scrolling towards higher indexes.
  final bool forward;

  /// Whether the user finished dragging.
  final bool done;

  /// The fraction of the viewport that each page occupies.
  final double viewportFraction;

  /// The axis along which the pages scroll.
  final Axis? scrollDirection;
}

/// Transforms the pages of a `MySwiper` as they scroll.
///
/// Extend it and implement [transform] to wrap each page in the widgets that
/// produce the desired effect, using the page position in
/// [MyPageTransformInfo.position]. [MyPageTransformer] covers scaling, fading
/// and margins.
abstract class MyPageTransformerBase {
  /// Creates a [MyPageTransformerBase].
  ///
  /// Set [reverse] to lay the pages out in reverse order.
  MyPageTransformerBase({this.reverse = false});

  /// Whether the pages are laid out, and their position computed, in reverse
  /// order.
  final bool reverse;

  /// Returns [child] wrapped in the transform described by [info].
  Widget transform(Widget child, MyPageTransformInfo info);
}

/// A [MyPageTransformerBase] that scales and fades pages and adds a
/// horizontal margin around them.
class MyPageTransformer extends MyPageTransformerBase {
  /// Creates a [MyPageTransformer] with the given [fade], [scale] and [margin].
  ///
  /// A null value disables that effect.
  MyPageTransformer({this.fade, this.scale, this.margin});

  /// Creates a [MyPageTransformer] that only adds [margin] to the left and
  /// right of each page.
  MyPageTransformer.margin({this.margin = 6.0}) : fade = 1, scale = 1;

  /// Creates a [MyPageTransformer] that scales pages to [scale] and fades them
  /// to [fade] when they are off-center.
  MyPageTransformer.scaleAndFade({this.fade = 1, this.scale = 0.8})
    : margin = 0.0;

  /// The scale of off-center pages, or null to not scale.
  final double? scale;

  /// The opacity of off-center pages, or null to not fade.
  final double? fade;

  /// The margin added to the left and right of each page, or null for none.
  final double? margin;

  @override
  Widget transform(Widget child, MyPageTransformInfo info) {
    final distance = info.position.abs();
    var result = child;
    final scale = this.scale;
    if (scale != null) {
      result = Transform.scale(
        scale: scale + (1 - distance) * (1 - scale),
        child: result,
      );
    }
    final fade = this.fade;
    if (fade != null) {
      result = Opacity(
        opacity: fade + (1 - distance) * (1 - fade),
        child: result,
      );
    }
    final margin = this.margin;
    if (margin != null) {
      result = Padding(
        padding: EdgeInsets.symmetric(horizontal: margin),
        child: result,
      );
    }
    return result;
  }
}
