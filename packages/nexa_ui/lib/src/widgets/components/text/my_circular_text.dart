import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'my_text.dart';

/// The direction in which circular text is written.
enum MyCircularTextDirection {
  /// The text runs clockwise around the circle.
  clockwise,

  /// The text runs anticlockwise around the circle.
  anticlockwise,
}

/// Where circular text is placed relative to the circle.
enum MyCircularTextPosition {
  /// The text is outside of the circle.
  outside,

  /// The text is inside of the circle.
  inside,
}

/// How circular text is aligned around its start angle.
enum MyStartAngleAlignment {
  /// The text starts at the start angle.
  start,

  /// The text is centered on the start angle.
  center,

  /// The text ends at the start angle.
  end,
}

/// A piece of text that [MyCircularText] draws along a circle.
class MyCircularTextItem {
  /// Creates a [MyCircularTextItem] that draws [text].
  ///
  /// The [space] must not be negative.
  MyCircularTextItem({
    required this.text,
    this.space = 10,
    this.startAngle = 0,
    this.startAngleAlignment = MyStartAngleAlignment.start,
    this.direction = MyCircularTextDirection.clockwise,
  }) : assert(space >= 0, 'Space between characters must be non-negative.');

  /// The text to draw, styled by its own style.
  ///
  /// Only the string and style of the [MyText] are used.
  final MyText text;

  /// The angle between consecutive characters in degrees.
  ///
  /// Defaults to 10.
  final double space;

  /// The angle in degrees at which the text starts.
  ///
  /// Defaults to 0, the top of the circle.
  final double startAngle;

  /// How the text is aligned around [startAngle].
  ///
  /// Defaults to [MyStartAngleAlignment.start].
  final MyStartAngleAlignment startAngleAlignment;

  /// The direction in which the text runs around the circle.
  ///
  /// Defaults to [MyCircularTextDirection.clockwise].
  final MyCircularTextDirection direction;

  /// Returns whether this item differs from [oldTextItem] in a way that needs
  /// repainting.
  bool isChanged(MyCircularTextItem oldTextItem) {
    bool isTextChanged() {
      return oldTextItem.text.text != text.text ||
          oldTextItem.text.style != text.style;
    }

    return isTextChanged() ||
        oldTextItem.space != space ||
        oldTextItem.startAngle != startAngle ||
        oldTextItem.startAngleAlignment != startAngleAlignment ||
        oldTextItem.direction != direction;
  }
}

/// Draws one or more texts along a circle, one character at a time.
///
/// ```dart
/// MyCircularText(
///   radius: 100,
///   children: [
///     MyCircularTextItem(text: const MyText('Hello circular world')),
///   ],
/// )
/// ```
class MyCircularText extends StatelessWidget {
  /// Creates a [MyCircularText] that draws [children] on a circle of [radius].
  ///
  /// The [radius] must not be negative.
  const MyCircularText({
    required this.children,
    super.key,
    this.radius = 125,
    this.position = MyCircularTextPosition.inside,
    this.backgroundPaint,
    this.semanticsLabel,
  }) : assert(radius >= 0, 'Radius must be non-negative.');

  /// The texts that are drawn on the circle.
  final List<MyCircularTextItem> children;

  /// The radius of the circle in logical pixels.
  ///
  /// Defaults to 125.
  final double radius;

  /// Whether the text is drawn outside or inside the circle.
  ///
  /// Defaults to [MyCircularTextPosition.inside].
  final MyCircularTextPosition position;

  /// The paint used to draw the circle behind the text.
  ///
  /// Defaults to transparent. A stroke style moves the text so it sits on the
  /// stroke.
  final Paint? backgroundPaint;

  /// What screen readers read for the painted text.
  ///
  /// Defaults to the texts of [children] joined with spaces.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label:
          semanticsLabel ??
          children
              .map((item) => item.text.text ?? '')
              .where((text) => text.isNotEmpty)
              .join(' '),
      child: _buildPainted(context),
    );
  }

  Widget _buildPainted(BuildContext context) {
    return FittedBox(
      child: SizedBox.fromSize(
        size: Size(2 * radius, 2 * radius),
        child: CustomPaint(
          painter: _CircularTextPainter(
            children: children,
            position: position,
            backgroundPaint: backgroundPaint,
            textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
          ),
        ),
      ),
    );
  }
}

class _CircularTextPainter extends CustomPainter {
  _CircularTextPainter({
    required this.children,
    required this.textDirection,
    this.position = MyCircularTextPosition.inside,
    Paint? backgroundPaint,
  }) : backgroundPaint =
           backgroundPaint ?? (Paint()..color = Colors.transparent);

  final List<MyCircularTextItem> children;
  final MyCircularTextPosition position;
  final Paint backgroundPaint;
  final TextDirection textDirection;

  double _radius = 0;

  @override
  void paint(Canvas canvas, Size size) {
    _radius = min(size.width / 2, size.height / 2);
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..drawCircle(Offset.zero, _radius, backgroundPaint);

    for (final textItem in children) {
      canvas.save();
      final List<TextPainter> charPainters = [];
      final MyText text = textItem.text;

      for (final int rune in text.text!.runes) {
        charPainters.add(
          TextPainter(
            text: TextSpan(text: String.fromCharCode(rune), style: text.style),
            textDirection: textDirection,
          )..layout(),
        );
      }
      if (textItem.direction == MyCircularTextDirection.clockwise) {
        _paintTextClockwise(canvas, size, textItem, charPainters);
      } else {
        _paintTextAntiClockwise(canvas, size, textItem, charPainters);
      }
      for (final painter in charPainters) {
        painter.dispose();
      }
      canvas.restore();
    }
  }

  void _paintTextClockwise(
    Canvas canvas,
    Size size,
    MyCircularTextItem textItem,
    List<TextPainter> charPainters,
  ) {
    final bool hasStrokeStyle =
        backgroundPaint.style == PaintingStyle.stroke &&
        backgroundPaint.strokeWidth > 0.0;

    final double angleShift = _calculateAngleShift(
      textItem,
      charPainters.length,
    );
    canvas.rotate((textItem.startAngle + 90 - angleShift) * pi / 180);

    for (int i = 0; i < charPainters.length; i++) {
      final tp = charPainters[i];
      final x = -tp.width / 2;
      final y = position == MyCircularTextPosition.outside
          ? (-_radius - tp.height) -
                (hasStrokeStyle ? backgroundPaint.strokeWidth / 2 : 0.0)
          : -_radius - (hasStrokeStyle ? tp.height / 2 : 0.0);

      tp.paint(canvas, Offset(x, y));
      canvas.rotate(textItem.space * pi / 180);
    }
  }

  void _paintTextAntiClockwise(
    Canvas canvas,
    Size size,
    MyCircularTextItem textItem,
    List<TextPainter> charPainters,
  ) {
    final bool hasStrokeStyle =
        backgroundPaint.style == PaintingStyle.stroke &&
        backgroundPaint.strokeWidth > 0.0;

    final double angleShift = _calculateAngleShift(
      textItem,
      charPainters.length,
    );
    canvas.rotate((textItem.startAngle - 90 + angleShift) * pi / 180);
    for (int i = 0; i < charPainters.length; i++) {
      final tp = charPainters[i];
      final x = -tp.width / 2;
      final y = position == MyCircularTextPosition.outside
          ? _radius + (hasStrokeStyle ? backgroundPaint.strokeWidth / 2 : 0.0)
          : (_radius - tp.height) + (hasStrokeStyle ? tp.height / 2 : 0.0);

      tp.paint(canvas, Offset(x, y));
      canvas.rotate(-textItem.space * pi / 180);
    }
  }

  double _calculateAngleShift(MyCircularTextItem textItem, int textLength) {
    double angleShift = -1;
    switch (textItem.startAngleAlignment) {
      case MyStartAngleAlignment.start:
        angleShift = 0;
      case MyStartAngleAlignment.center:
        final int halfItemsLength = textLength ~/ 2;
        if (textLength.isEven) {
          angleShift =
              ((halfItemsLength - 1) * textItem.space) + (textItem.space / 2);
        } else {
          angleShift = halfItemsLength * textItem.space;
        }
      case MyStartAngleAlignment.end:
        angleShift = (textLength - 1) * textItem.space;
    }
    return angleShift;
  }

  @override
  bool shouldRepaint(_CircularTextPainter oldDelegate) {
    bool isTextItemsChanged() {
      if (children.length != oldDelegate.children.length) return true;
      bool isChanged = false;
      for (int i = 0; i < children.length; i++) {
        if (i >= oldDelegate.children.length ||
            children[i].isChanged(oldDelegate.children[i])) {
          isChanged = true;
          break;
        }
      }
      return isChanged;
    }

    bool isBackgroundPaintChanged() {
      return oldDelegate.backgroundPaint.color != backgroundPaint.color ||
          oldDelegate.backgroundPaint.style != backgroundPaint.style ||
          oldDelegate.backgroundPaint.strokeWidth !=
              backgroundPaint.strokeWidth;
    }

    return isTextItemsChanged() ||
        oldDelegate.position != position ||
        oldDelegate.textDirection != textDirection ||
        isBackgroundPaintChanged();
  }
}
