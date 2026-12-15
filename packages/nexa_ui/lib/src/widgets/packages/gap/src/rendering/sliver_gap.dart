import 'package:flutter/rendering.dart';

/// A render sliver that takes a fixed extent along the scroll axis.
///
/// It is the render object behind [MySliverGap].
class RenderSliverGap extends RenderSliver {
  /// Creates a render sliver of the given extent and optional color.
  RenderSliverGap({required this._mainAxisExtent, this._color});

  /// The extent along the scroll axis.
  double get mainAxisExtent => _mainAxisExtent;
  double _mainAxisExtent;

  /// Sets the extent along the scroll axis and marks the layout dirty.
  set mainAxisExtent(double value) {
    if (_mainAxisExtent != value) {
      _mainAxisExtent = value;
      markNeedsLayout();
    }
  }

  /// The color painted over the gap, or `null` to paint nothing.
  Color? get color => _color;
  Color? _color;

  /// Sets the color and marks the paint dirty.
  set color(Color? value) {
    if (_color != value) {
      _color = value;
      markNeedsPaint();
    }
  }

  @override
  void performLayout() {
    final double paintExtent = calculatePaintOffset(
      constraints,
      from: 0,
      to: mainAxisExtent,
    );
    final double cacheExtent = calculateCacheOffset(
      constraints,
      from: 0,
      to: mainAxisExtent,
    );

    assert(paintExtent.isFinite, 'paintExtent must be finite');
    assert(paintExtent >= 0.0, 'paintExtent must be non-negative');

    geometry = SliverGeometry(
      scrollExtent: mainAxisExtent,
      paintExtent: paintExtent,
      cacheExtent: cacheExtent,
      maxPaintExtent: mainAxisExtent,
      hitTestExtent: paintExtent,
      hasVisualOverflow:
          mainAxisExtent > constraints.remainingPaintExtent ||
          constraints.scrollOffset > 0.0,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (color != null) {
      final Paint paint = Paint()..color = color!;
      final Size size = constraints
          .asBoxConstraints(
            minExtent: geometry!.paintExtent,
            maxExtent: geometry!.paintExtent,
          )
          .constrain(Size.zero);
      context.canvas.drawRect(offset & size, paint);
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('mainAxisExtent', mainAxisExtent))
      ..add(ColorProperty('color', color));
  }
}
