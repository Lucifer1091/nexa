// Derived from flutter_swiper (https://github.com/best-flutter/flutter_swiper),
// MIT License. See the LICENSE file of this package.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../my_swiper_plugin.dart';

class _WormPainter extends _BasePainter {
  _WormPainter(super.widget, super.page, super.index, super._paint);

  @override
  void draw(Canvas canvas, _Metrics m) {
    final double progress = page - index;
    final double distance = m.size + m.space;
    final double center = m.centerX(index);
    final double top = m.centerY - m.activeRadius;
    final double bottom = m.centerY + m.activeRadius;

    final double left;
    final double right;
    if (progress > 0.5) {
      // progress 0.5 => 1.0: the tail follows the head to the next dot.
      left = center - m.activeRadius + distance * (progress - 0.5) * 2;
      right = center + m.activeRadius + distance;
    } else {
      // progress 0.0 => 0.5: the head stretches towards the next dot.
      left = center - m.activeRadius;
      right = center + m.activeRadius + distance * progress * 2;
    }
    canvas.drawRRect(
      RRect.fromLTRBR(
        left,
        top,
        right,
        bottom,
        Radius.circular(m.activeRadius),
      ),
      _paint,
    );
  }
}

class _DropPainter extends _BasePainter {
  _DropPainter(super.widget, super.page, super.index, super._paint);

  @override
  void draw(Canvas canvas, _Metrics m) {
    final double progress = page - index;
    final double dropHeight = widget.dropHeight;
    final double rate = (0.5 - progress).abs() * 2;
    final double scale = widget.scale;

    canvas.drawCircle(
      Offset(
        m.radius + (page * (m.size + m.space)),
        m.centerY - dropHeight * (1 - rate),
      ),
      m.activeRadius * (scale + rate * (1.0 - scale)),
      _paint,
    );
  }
}

class _NonePainter extends _BasePainter {
  _NonePainter(super.widget, super.page, super.index, super._paint);

  @override
  void draw(Canvas canvas, _Metrics m) {
    final double progress = page - index;
    final int active = progress > 0.5
        ? (index == widget.count - 1 ? 0 : index + 1)
        : index;
    canvas.drawCircle(
      Offset(m.centerX(active), m.centerY),
      m.activeRadius,
      _paint,
    );
  }
}

class _SlidePainter extends _BasePainter {
  _SlidePainter(super.widget, super.page, super.index, super._paint);

  @override
  void draw(Canvas canvas, _Metrics m) {
    canvas.drawCircle(
      Offset(m.radius + (page * (m.size + m.space)), m.centerY),
      m.activeRadius,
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
  double _inactiveRadius(_Metrics m) => m.radius * widget.scale;

  @override
  void draw(Canvas canvas, _Metrics m) {
    final int next = index == widget.count - 1 ? 0 : index + 1;
    final double progress = page - index;
    final double small = m.radius * widget.scale;

    _paint.color = Color.lerp(widget.activeColor, widget.color, progress)!;
    canvas.drawCircle(
      Offset(m.centerX(index), m.centerY),
      lerp(m.activeRadius, small, progress),
      _paint,
    );
    _paint.color = Color.lerp(widget.color, widget.activeColor, progress)!;
    canvas.drawCircle(
      Offset(m.centerX(next), m.centerY),
      lerp(small, m.activeRadius, progress),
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
  void draw(Canvas canvas, _Metrics m) {
    final int next = index == widget.count - 1 ? 0 : index + 1;
    final double progress = page - index;

    _paint.color = Color.lerp(widget.activeColor, widget.color, progress)!;
    canvas.drawCircle(
      Offset(m.centerX(index), m.centerY),
      lerp(m.activeRadius, m.radius, progress),
      _paint,
    );
    _paint.color = Color.lerp(widget.color, widget.activeColor, progress)!;
    canvas.drawCircle(
      Offset(m.centerX(next), m.centerY),
      lerp(m.radius, m.activeRadius, progress),
      _paint,
    );
  }
}

/// The geometry shared by the painters of a [SwiperPageIndicator].
class _Metrics {
  _Metrics(SwiperPageIndicator widget)
    : size = widget.size,
      space = widget.space,
      radius = widget.size / 2,
      activeRadius = (widget.activeSize ?? widget.size) / 2,
      centerY = math.max(widget.size, widget.activeSize ?? widget.size) / 2;

  /// The diameter of an inactive dot.
  final double size;

  /// The space between two dots.
  final double space;

  /// The radius of an inactive dot.
  final double radius;

  /// The radius of the active dot.
  final double activeRadius;

  /// The vertical center of the dots.
  final double centerY;

  /// The horizontal center of dot [i].
  double centerX(int i) => radius + i * (size + space);
}

abstract class _BasePainter extends CustomPainter {
  _BasePainter(this.widget, this.page, this.index, this._paint);
  final SwiperPageIndicator widget;
  final double page;
  final int index;
  final Paint _paint;

  /// Whether the dots run right to left, so the first dot is on the right.
  bool mirrored = false;

  double lerp(double begin, double end, double progress) {
    return begin + (end - begin) * progress;
  }

  void draw(Canvas canvas, _Metrics m);

  bool _shouldSkip(int index) => false;

  double _inactiveRadius(_Metrics m) => m.radius;

  @override
  void paint(Canvas canvas, Size size) {
    final m = _Metrics(widget);
    if (mirrored) {
      // The dots are symmetric shapes, so mirroring the canvas lays them out
      // (and moves the active one) from the right.
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    // A larger active dot may extend beyond the first and last dot.
    canvas.translate(math.max(0, m.activeRadius - m.radius), 0);

    _paint.color = widget.color;
    for (int i = 0, c = widget.count; i < c; ++i) {
      if (_shouldSkip(i)) continue;

      canvas.drawCircle(
        Offset(m.centerX(i), m.centerY),
        _inactiveRadius(m),
        _paint,
      );
    }

    _paint.color = widget.activeColor;
    draw(canvas, m);
  }

  @override
  bool shouldRepaint(_BasePainter oldDelegate) {
    return oldDelegate.page != page ||
        oldDelegate.index != index ||
        oldDelegate.mirrored != mirrored ||
        oldDelegate.widget != widget;
  }
}

class _SwiperPageIndicatorState extends State<SwiperPageIndicator> {
  int index = 0;
  final Paint _paint = Paint();

  _BasePainter _createPainter() {
    final double page = widget.controller?.page ?? 0.0;
    return switch (widget.layout) {
      MyPageIndicatorLayout.none => _NonePainter(widget, page, index, _paint),
      MyPageIndicatorLayout.slide => _SlidePainter(widget, page, index, _paint),
      MyPageIndicatorLayout.worm => _WormPainter(widget, page, index, _paint),
      MyPageIndicatorLayout.color => _ColorPainter(widget, page, index, _paint),
      MyPageIndicatorLayout.scale => _ScalePainter(widget, page, index, _paint),
      MyPageIndicatorLayout.drop => _DropPainter(widget, page, index, _paint),
    }..mirrored = Directionality.maybeOf(context) == TextDirection.rtl;
  }

  @override
  Widget build(BuildContext context) {
    final double activeSize = widget.activeSize ?? widget.size;
    final double overflow = math.max(0, activeSize - widget.size);
    Widget child = SizedBox(
      width:
          widget.count * widget.size +
          (widget.count - 1) * widget.space +
          overflow,
      height: math.max(widget.size, activeSize),
      child: CustomPaint(painter: _createPainter()),
    );

    if (widget.layout == MyPageIndicatorLayout.scale ||
        widget.layout == MyPageIndicatorLayout.color) {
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
  void didUpdateWidget(SwiperPageIndicator oldWidget) {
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

/// Dots that show the progress of a [PageController] using an animated
/// [MyPageIndicatorLayout].
///
/// Internal to `MySwiperDotsPagination`; not exported.
class SwiperPageIndicator extends StatefulWidget {
  /// Creates a [SwiperPageIndicator].
  const SwiperPageIndicator({
    super.key,
    this.size = 20.0,
    this.space = 5.0,
    this.count = 0,
    this.activeSize,
    this.controller,
    this.color = Colors.white30,
    this.layout = MyPageIndicatorLayout.slide,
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

  /// The color of the active dot.
  final Color activeColor;

  /// The color of the inactive dots.
  final Color color;

  /// The animation of the dots; defaults to [MyPageIndicatorLayout.slide].
  final MyPageIndicatorLayout layout;

  /// The scale of the inactive dots.
  ///
  /// Only used when [layout] is [MyPageIndicatorLayout.scale].
  final double scale;

  /// The height the active dot drops by while moving.
  ///
  /// Only used when [layout] is [MyPageIndicatorLayout.drop].
  final double dropHeight;

  /// The page controller whose page the indicator follows.
  final PageController? controller;

  /// The diameter of the active dot in logical pixels.
  ///
  /// Defaults to [size]. A larger active dot makes the indicator taller and
  /// wider by the difference.
  final double? activeSize;

  @override
  State<StatefulWidget> createState() {
    return _SwiperPageIndicatorState();
  }
}
