import 'package:material_ui/material_ui.dart';

import 'flutter_swiper/src/transformer_page_view/transformer_page_view.dart';

/// A [PageTransformer] that scales and fades pages and adds a horizontal
/// margin around them.
class MyPageTransformer extends PageTransformer {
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
  Widget transform(Widget item, TransformInfo info) {
    final position = info.position;

    var child = item;
    if (scale != null) {
      final scaleFactor = (1 - position.abs()) * (1 - scale!);
      final rawScale = scale! + scaleFactor;

      child = Transform.scale(scale: rawScale, child: item);
    }

    if (fade != null) {
      final fadeFactor = (1 - position.abs()) * (1 - fade!);
      final opacity = fade! + fadeFactor;
      child = Opacity(opacity: opacity, child: child);
    }
    if (margin != null) {
      child = Container(
        margin: EdgeInsets.only(left: margin!, right: margin!),
        child: child,
      );
    }
    return child;
  }
}
