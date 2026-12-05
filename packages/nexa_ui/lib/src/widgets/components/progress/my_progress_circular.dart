import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A ring that is filled clockwise from the top according to a value.
///
/// The ring is painted with a round-capped stroke over a full-circle track.
class MyProgressCircular extends StatelessWidget {
  /// Creates a [MyProgressCircular] filled to the given value.
  const MyProgressCircular({
    required this._value,
    required this.strokeWidth,
    required this.backgroundColor,
    required this.valueColor,
    required this.circleRadius,
    super.key,
  });

  final double _value;

  /// The thickness of the ring.
  final double strokeWidth;

  /// The color of the full-circle track.
  final Color backgroundColor;

  /// The animation providing the color of the filled arc.
  final Animation<Color> valueColor;

  /// The radius of the widget; its size is twice this value.
  final double circleRadius;

  /// The fill fraction, clamped to 0.0 to 1.0.
  double get value => _value.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: circleRadius * 2,
      height: circleRadius * 2,
      child: CustomPaint(
        painter: _MyProgressCircularPainter(
          value: value,
          backgroundColor: backgroundColor,
          valueColor: valueColor,
          circleRadius: circleRadius,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _MyProgressCircularPainter extends CustomPainter {
  _MyProgressCircularPainter({
    required this.value,
    required this.backgroundColor,
    required this.valueColor,
    required this.circleRadius,
    required this.strokeWidth,
  });
  final double value;
  final Color backgroundColor;
  final Animation<Color> valueColor;
  final double circleRadius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final radius = center - strokeWidth / 2;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final valuePaint = Paint()
      ..color = valueColor.value
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset(center, center), radius, backgroundPaint);

    final sweepAngle = 2 * math.pi * value;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center, center), radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      valuePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
