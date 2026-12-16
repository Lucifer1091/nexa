import 'package:material_ui/material_ui.dart';

// MyGradientBorder
/// Draws a border painted with a [Gradient] around [child].
class MyGradientBorder extends StatelessWidget {
  /// Creates a [MyGradientBorder].
  const MyGradientBorder({
    required this.gradient,
    required this.child,
    this.strokeWidth = 1,
    this.borderRadius,
    this.padding = 0,
    super.key,
  }) : assert(strokeWidth >= 0, 'strokeWidth must be non-negative'),
       assert(
         borderRadius == null || borderRadius >= 0,
         'borderRadius must be non-negative',
       ),
       assert(padding >= 0, 'padding must be non-negative');

  /// The gradient used to paint the border.
  final Gradient gradient;

  /// The widget surrounded by the border.
  final Widget child;

  /// The thickness of the border.
  ///
  /// No border is painted when this is zero.
  final double strokeWidth;

  /// The corner radius of the border.
  ///
  /// Defaults to 8 when null.
  final double? borderRadius;

  /// The padding between the border and [child], not including [strokeWidth].
  final double padding;

  @override
  Widget build(BuildContext context) {
    final resolvedRadius = borderRadius ?? 8;

    if (strokeWidth <= 0) {
      return Padding(padding: EdgeInsets.all(padding), child: child);
    }

    return CustomPaint(
      isComplex: true,
      painter: _GradientBorderPainter(
        gradient: gradient,
        strokeWidth: strokeWidth,
        borderRadius: resolvedRadius,
        textDirection: Directionality.maybeOf(context),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding + strokeWidth),
        child: child,
      ),
    );
  }
}

/// GradientPainter
class _GradientBorderPainter extends CustomPainter {
  _GradientBorderPainter({
    required this.gradient,
    required this.strokeWidth,
    required this.borderRadius,
    required this.textDirection,
  }) : _paint = Paint()..isAntiAlias = true;

  final Gradient gradient;
  final double strokeWidth;
  final double borderRadius;

  /// Resolves directional gradients (e.g. [AlignmentDirectional] begin/end).
  final TextDirection? textDirection;
  final Paint _paint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || strokeWidth <= 0) return;

    final outerRect = Offset.zero & size;
    final inset = strokeWidth.clamp(0.0, size.shortestSide / 2);
    final innerRect = outerRect.deflate(inset);
    final outerRoundedRect = RRect.fromRectAndRadius(
      outerRect,
      Radius.circular(borderRadius),
    );

    _paint.shader = gradient.createShader(
      outerRect,
      textDirection: textDirection,
    );

    if (innerRect.isEmpty) {
      canvas.drawRRect(outerRoundedRect, _paint);
      return;
    }

    final innerRadius = (borderRadius - inset).clamp(0.0, double.infinity);
    final innerRoundedRect = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular(innerRadius),
    );

    canvas.drawDRRect(outerRoundedRect, innerRoundedRect, _paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter oldDelegate) {
    return oldDelegate.gradient != gradient ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.textDirection != textDirection;
  }
}
