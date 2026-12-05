import 'package:flutter/widgets.dart';

import 'transformer_page_view.dart';

/// Signature of a callback that paints on [canvas] of the given size.
typedef PaintCallback = void Function(Canvas canvas, Size siz);

/// A painter that draws a background color that cross-fades between page
/// colors as the page view scrolls.
class ColorPainter extends CustomPainter {
  /// Creates a [ColorPainter] that paints the [colors] selected by [info]
  /// using the given paint.
  ColorPainter(this._paint, this.info, this.colors);

  final Paint _paint;

  /// The transform state of the page that is being scrolled.
  final TransformInfo info;

  /// The background color of each page.
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final int index = info.fromIndex;
    _paint.color = colors[index];
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), _paint);

    if (info.done) return;

    int alpha;
    int color;
    double opacity;
    final double position = info.position;
    if (info.forward) {
      if (index < colors.length - 1) {
        color = colors[index + 1].toARGB32() & 0x00ffffff;
        opacity = (position <= 0
            ? (-position / info.viewportFraction)
            : 1 - position / info.viewportFraction);
        if (opacity > 1) {
          opacity -= 1.0;
        }
        if (opacity < 0) {
          opacity += 1.0;
        }
        alpha = (0xff * opacity).toInt();

        _paint.color = Color((alpha << 24) | color);
        canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), _paint);
      }
    } else {
      if (index > 0) {
        color = colors[index - 1].toARGB32() & 0x00ffffff;
        opacity = (position > 0
            ? position / info.viewportFraction
            : (1 + position / info.viewportFraction));

        if (opacity > 1) opacity -= 1.0;

        if (opacity < 0) opacity += 1.0;

        alpha = (0xff * opacity).toInt();

        _paint.color = Color((alpha << 24) | color);
        canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), _paint);
      }
    }
  }

  @override
  bool shouldRepaint(ColorPainter oldDelegate) {
    return oldDelegate.info != info;
  }
}

class _ParallaxColorState extends State<ParallaxColor> {
  Paint paint = Paint();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: ColorPainter(paint, widget.info, widget.colors),
      child: widget.child,
    );
  }
}

/// A widget that paints a background color that cross-fades between [colors]
/// as the pages scroll.
class ParallaxColor extends StatefulWidget {
  /// Creates a [ParallaxColor].
  const ParallaxColor({
    required this.colors,
    required this.info,
    required this.child,
    super.key,
  });

  /// The widget shown on top of the background color.
  final Widget child;

  /// The background color of each page, indexed by page.
  final List<Color> colors;

  /// The transform state used to compute the current color.
  final TransformInfo info;

  @override
  State<StatefulWidget> createState() {
    return _ParallaxColorState();
  }
}

/// A widget that fades and slides [child] according to its page [position].
class ParallaxContainer extends StatelessWidget {
  /// Creates a [ParallaxContainer].
  const ParallaxContainer({
    required this.child,
    required this.position,
    super.key,
    this.translationFactor = 100.0,
    this.opacityFactor = 1.0,
  });

  /// The widget that is faded and translated.
  final Widget child;

  /// The page position, usually [TransformInfo.position].
  final double position;

  /// How far, in logical pixels, [child] is translated per unit of [position].
  final double translationFactor;

  /// The multiplier applied to the opacity of [child].
  final double opacityFactor;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: (1 - position.abs()).clamp(0.0, 1.0) * opacityFactor,
      child: Transform.translate(
        offset: Offset(position * translationFactor, 0),
        child: child,
      ),
    );
  }
}

/// A widget that shows an asset image whose alignment shifts with the page
/// position, creating a parallax effect.
class ParallaxImage extends StatelessWidget {
  /// Creates a [ParallaxImage] from the asset [name].
  ///
  /// The image is shifted horizontally by [position] times [imageFactor].
  ParallaxImage.asset(
    String name, {
    super.key,
    double position = 0,
    this.imageFactor = 0.3,
  }) : image = Image.asset(
         name,
         fit: BoxFit.cover,
         alignment: FractionalOffset(0.5 + position * imageFactor, 0.5),
       );

  /// The image that is shown.
  final Image image;

  /// How much the image alignment shifts per unit of page position.
  final double imageFactor;

  @override
  Widget build(BuildContext context) => image;
}
