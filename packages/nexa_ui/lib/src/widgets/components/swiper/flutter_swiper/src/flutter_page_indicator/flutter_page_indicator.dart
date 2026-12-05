import 'package:material_ui/material_ui.dart';

class _WarmPainter extends _BasePainter {
  _WarmPainter(super.widget, super.page, super.index, super._paint);

  @override
  void draw(Canvas canvas, double space, double size, double radius) {
    final double progress = page - index;
    final double distance = size + space;
    final double start = index * (size + space);

    if (progress > 0.5) {
      final double right = start + size + distance;
      // progress => 0.5-1.0
      // left : 0.0 => distance

      final double left = index * distance + distance * (progress - 0.5) * 2;
      canvas.drawRRect(
        RRect.fromLTRBR(left, 0, right, size, Radius.circular(radius)),
        _paint,
      );
    } else {
      final double right = start + size + distance * progress * 2;

      canvas.drawRRect(
        RRect.fromLTRBR(start, 0, right, size, Radius.circular(radius)),
        _paint,
      );
    }
  }
}

class _DropPainter extends _BasePainter {
  _DropPainter(super.widget, super.page, super.index, super._paint);

  @override
  void draw(Canvas canvas, double space, double size, double radius) {
    final double progress = page - index;
    final double dropHeight = widget.dropHeight;
    final double rate = (0.5 - progress).abs() * 2;
    final double scale = widget.scale;

    // lerp(begin, end, progress)

    canvas.drawCircle(
      Offset(
        radius + (page * (size + space)),
        radius - dropHeight * (1 - rate),
      ),
      radius * (scale + rate * (1.0 - scale)),
      _paint,
    );
  }
}

class _NonePainter extends _BasePainter {
  _NonePainter(super.widget, super.page, super.index, super._paint);

  @override
  void draw(Canvas canvas, double space, double size, double radius) {
    final double progress = page - index;
    final double secondOffset = index == widget.count - 1
        ? radius
        : radius + ((index + 1) * (size + space));

    if (progress > 0.5) {
      canvas.drawCircle(Offset(secondOffset, radius), radius, _paint);
    } else {
      canvas.drawCircle(
        Offset(radius + (index * (size + space)), radius),
        radius,
        _paint,
      );
    }
  }
}

class _SlidePainter extends _BasePainter {
  _SlidePainter(super.widget, super.page, super.index, super._paint);

  @override
  void draw(Canvas canvas, double space, double size, double radius) {
    canvas.drawCircle(
      Offset(radius + (page * (size + space)), radius),
      radius,
      _paint,
    );
  }
}

class _ScalePainter extends _BasePainter {
  _ScalePainter(super.widget, super.page, super.index, super._paint);

  // Two consecutive points, including the last and the first
  @override
  bool _shouldSkip(int i) {
    if (index == widget.count - 1) return i == 0 || i == index;

    return i == index || i == index + 1;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _paint.color = widget.color;
    final double space = widget.space;
    final double size = widget.size;
    final double radius = size / 2;

    for (int i = 0, c = widget.count; i < c; ++i) {
      if (_shouldSkip(i)) continue;

      canvas.drawCircle(
        Offset(i * (size + space) + radius, radius),
        radius * widget.scale,
        _paint,
      );
    }

    _paint.color = widget.activeColor;
    draw(canvas, space, size, radius);
  }

  @override
  void draw(Canvas canvas, double space, double size, double radius) {
    final double secondOffset = index == widget.count - 1
        ? radius
        : radius + ((index + 1) * (size + space));

    final double progress = page - index;
    _paint.color = Color.lerp(widget.activeColor, widget.color, progress)!;
    // last
    canvas.drawCircle(
      Offset(radius + (index * (size + space)), radius),
      lerp(radius, radius * widget.scale, progress),
      _paint,
    );
    // first
    _paint.color = Color.lerp(widget.color, widget.activeColor, progress)!;
    canvas.drawCircle(
      Offset(secondOffset, radius),
      lerp(radius * widget.scale, radius, progress),
      _paint,
    );
  }
}

class _ColorPainter extends _BasePainter {
  _ColorPainter(super.widget, super.page, super.index, super._paint);

  @override
  bool _shouldSkip(int i) {
    if (index == widget.count - 1) return i == 0 || i == index;

    return i == index || i == index + 1;
  }

  @override
  void draw(Canvas canvas, double space, double size, double radius) {
    final double progress = page - index;
    final double secondOffset = index == widget.count - 1
        ? radius
        : radius + ((index + 1) * (size + space));

    _paint.color = Color.lerp(widget.activeColor, widget.color, progress)!;
    // left
    canvas.drawCircle(
      Offset(radius + (index * (size + space)), radius),
      radius,
      _paint,
    );
    // right
    _paint.color = Color.lerp(widget.color, widget.activeColor, progress)!;
    canvas.drawCircle(Offset(secondOffset, radius), radius, _paint);
  }
}

abstract class _BasePainter extends CustomPainter {
  _BasePainter(this.widget, this.page, this.index, this._paint);
  final PageIndicator widget;
  final double page;
  final int index;
  final Paint _paint;

  double lerp(double begin, double end, double progress) {
    return begin + (end - begin) * progress;
  }

  void draw(Canvas canvas, double space, double size, double radius);

  bool _shouldSkip(int index) => false;

  //double secondOffset = index == widget.count-1 ? radius : radius + ((index + 1) * (size + space));

  @override
  void paint(Canvas canvas, Size size) {
    _paint.color = widget.color;
    final double space = widget.space;
    final double size = widget.size;
    final double radius = size / 2;
    for (int i = 0, c = widget.count; i < c; ++i) {
      if (_shouldSkip(i)) continue;

      canvas.drawCircle(
        Offset(i * (size + space) + radius, radius),
        radius,
        _paint,
      );
    }

    double page = this.page;
    if (page < index) page = 0.0;

    _paint.color = widget.activeColor;
    draw(canvas, space, size, radius);
  }

  @override
  bool shouldRepaint(_BasePainter oldDelegate) {
    return oldDelegate.page != page;
  }
}

class _PageIndicatorState extends State<PageIndicator> {
  int index = 0;
  final Paint _paint = Paint();

  _BasePainter _createPainer() {
    switch (widget.layout) {
      case PageIndicatorLayout.NONE:
        return _NonePainter(
          widget,
          widget.controller?.page ?? 0.0,
          index,
          _paint,
        );
      case PageIndicatorLayout.SLIDE:
        return _SlidePainter(
          widget,
          widget.controller?.page ?? 0.0,
          index,
          _paint,
        );
      case PageIndicatorLayout.WARM:
        return _WarmPainter(
          widget,
          widget.controller?.page ?? 0.0,
          index,
          _paint,
        );
      case PageIndicatorLayout.COLOR:
        return _ColorPainter(
          widget,
          widget.controller?.page ?? 0.0,
          index,
          _paint,
        );
      case PageIndicatorLayout.SCALE:
        return _ScalePainter(
          widget,
          widget.controller?.page ?? 0.0,
          index,
          _paint,
        );
      case PageIndicatorLayout.DROP:
        return _DropPainter(
          widget,
          widget.controller?.page ?? 0.0,
          index,
          _paint,
        );
      case null:
        throw Exception('Not a valid layout');
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child = SizedBox(
      width: widget.count * widget.size + (widget.count - 1) * widget.space,
      height: widget.size,
      child: CustomPaint(painter: _createPainer()),
    );

    if (widget.layout == PageIndicatorLayout.SCALE ||
        widget.layout == PageIndicatorLayout.COLOR) {
      child = ClipRect(child: child);
    }

    return IgnorePointer(child: child);
  }

  void _onController() {
    final double page = widget.controller?.page ?? 0.0;
    index = page.floor();

    setState(() {});
  }

  @override
  void initState() {
    widget.controller?.addListener(_onController);
    super.initState();
  }

  @override
  void didUpdateWidget(PageIndicator oldWidget) {
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onController);
      widget.controller?.addListener(_onController);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onController);
    super.dispose();
  }
}

/// The animation style of a [PageIndicator].
enum PageIndicatorLayout {
  /// The active dot jumps to the next dot once the page is halfway.
  NONE,

  /// A single active dot slides between the dots.
  SLIDE,

  /// The active dot stretches towards the next dot like a worm and then
  /// shrinks back.
  WARM,

  /// The active and next dot cross-fade between the active and normal color.
  COLOR,

  /// Dots are scaled down by [PageIndicator.scale] and the active and next dot
  /// scale and cross-fade between sizes and colors.
  SCALE,

  /// The active dot drops and rises by [PageIndicator.dropHeight] while it
  /// moves to the next dot.
  DROP,
}

/// Dots that show the progress of a [PageController] using an animated
/// [PageIndicatorLayout].
class PageIndicator extends StatefulWidget {
  /// Creates a [PageIndicator].
  const PageIndicator({
    super.key,
    this.size = 20.0,
    this.space = 5.0,
    this.count = 0,
    this.activeSize = 20.0,
    this.controller,
    this.color = Colors.white30,
    this.layout = PageIndicatorLayout.SLIDE,
    this.activeColor = Colors.white,
    this.scale = 0.6,
    this.dropHeight = 20.0,
  });

  /// The diameter of the dots in logical pixels.
  final double size;

  /// The space between dots in logical pixels.
  final double space;

  /// The number of dots.
  final int count;

  /// active color
  final Color activeColor;

  /// normal color
  final Color color;

  /// layout of the dots,default is [PageIndicatorLayout.SLIDE]
  final PageIndicatorLayout? layout;

  /// The scale of the inactive dots.
  ///
  /// Only used when [layout] is [PageIndicatorLayout.SCALE].
  final double scale;

  /// The height the active dot drops by while moving.
  ///
  /// Only used when [layout] is [PageIndicatorLayout.DROP].
  final double dropHeight;

  /// The page controller whose page the indicator follows.
  final PageController? controller;

  /// The size of the active dot.
  ///
  /// Currently not used by the painters.
  final double activeSize;

  @override
  State<StatefulWidget> createState() {
    return _PageIndicatorState();
  }
}
