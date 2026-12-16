import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The vertical position of a [MyTabIndicator] within a tab.
enum MyTabIndicatorPosition {
  /// The indicator is vertically centered.
  center,

  /// The indicator sits at the top edge.
  top,

  /// The indicator sits at the bottom edge.
  bottom,
}

/// The width of a [MyTabIndicator] relative to its tab.
enum MyTabIndicatorSize {
  /// A short indicator, 20 pixels wide unless [MyTabIndicator.width] is set.
  tiny,

  /// An indicator slightly narrower than the tab (by 16 pixels) unless
  /// [MyTabIndicator.width] is set.
  normal,

  /// An indicator as wide as the tab, minus its padding.
  full,
}

/// The shape of a [MyTabIndicator].
enum MyTabIndicatorType {
  /// No indicator is drawn.
  none,

  /// A dot.
  dot,

  /// A rounded line.
  line,

  /// A material style bar with rounded corners on the side away from the edge.
  material,

  /// A capsule that fills the tab.
  capsule,
}

/// A [Decoration] that paints the indicator under the selected tab of a
/// [MyTabBar].
///
/// Use [type], [size] and [position] to choose the look, for example
/// `MyTabIndicator(context, type: MyTabIndicatorType.capsule)`.
class MyTabIndicator extends Decoration {
  /// Creates a [MyTabIndicator] that reads theme colors from [context].
  ///
  /// The indicator color defaults to the theme primary color, which is read
  /// from [context] once, here, so that two indicators built with equal
  /// values compare equal.
  MyTabIndicator(
    BuildContext context, {
    double? height,
    double? width,
    Color? color,
    List<Color>? gradient,
    double? radius,
    double strokeWidth = 2,
    PaintingStyle style = PaintingStyle.fill,
    EdgeInsetsGeometry insets = EdgeInsets.zero,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    MyTabIndicatorType type = MyTabIndicatorType.line,
    MyTabIndicatorSize size = MyTabIndicatorSize.tiny,
    MyTabIndicatorPosition position = MyTabIndicatorPosition.bottom,
  }) : this._(
         context,
         context.colorScheme.primary,
         height: height,
         width: width,
         color: color,
         gradient: gradient,
         radius: radius,
         strokeWidth: strokeWidth,
         style: style,
         insets: insets,
         padding: padding,
         type: type,
         size: size,
         position: position,
       );

  const MyTabIndicator._(
    this.context,
    this._themeColor, {
    this.height,
    this.width,
    this.color,
    this.gradient,
    this.radius,
    this.strokeWidth = 2,
    this.style = PaintingStyle.fill,
    this.insets = EdgeInsets.zero,
    this.padding = EdgeInsets.zero,
    this.type = MyTabIndicatorType.line,
    this.size = MyTabIndicatorSize.tiny,
    this.position = MyTabIndicatorPosition.bottom,
  });

  /// The context used to look up the theme colors.
  ///
  /// The theme colors are read when the indicator is created; the context is
  /// not used for painting and does not take part in equality.
  final BuildContext context;

  // The theme primary color, resolved from [context] at construction.
  final Color _themeColor;

  Color get _paintColor => color ?? _themeColor;

  /// The height of the indicator in logical pixels.
  ///
  /// The default depends on [type]: 3 for lines, 36 for capsules and 4 for
  /// material indicators.
  final double? height;

  /// The width of the indicator in logical pixels.
  ///
  /// When null it is derived from [size].
  final double? width;

  /// The shape of the indicator.
  ///
  /// Defaults to [MyTabIndicatorType.line].
  final MyTabIndicatorType type;

  /// How wide the indicator is relative to its tab.
  ///
  /// Defaults to [MyTabIndicatorSize.tiny].
  final MyTabIndicatorSize size;

  /// The color of the indicator.
  ///
  /// Defaults to the theme primary color.
  final Color? color;

  /// Colors of a horizontal gradient that replaces [color] when not empty,
  /// running from the reading start to the reading end.
  final List<Color>? gradient;

  /// The corner radius of the indicator, or the radius of a dot indicator.
  ///
  /// The default depends on [type].
  final double? radius;

  /// The stroke width used when [style] is [PaintingStyle.stroke].
  ///
  /// Defaults to 2.
  final double strokeWidth;

  /// Whether the indicator is filled or stroked.
  ///
  /// Defaults to [PaintingStyle.fill].
  final PaintingStyle style;

  /// Insets applied to the tab bounds before a dot indicator is positioned.
  final EdgeInsetsGeometry insets;

  /// The vertical position of the indicator within the tab.
  ///
  /// Defaults to [MyTabIndicatorPosition.bottom].
  final MyTabIndicatorPosition position;

  @override
  final EdgeInsetsGeometry padding;

  /// Returns a copy of this indicator with the given fields replaced.
  MyTabIndicator copyWith({
    BuildContext? context,
    double? height,
    double? width,
    MyTabIndicatorType? type,
    MyTabIndicatorSize? size,
    Color? color,
    List<Color>? gradient,
    double? radius,
    double? strokeWidth,
    PaintingStyle? style,
    EdgeInsetsGeometry? insets,
    MyTabIndicatorPosition? position,
    EdgeInsetsGeometry? padding,
  }) {
    return MyTabIndicator._(
      context ?? this.context,
      context == null ? _themeColor : context.colorScheme.primary,
      height: height ?? this.height,
      width: width ?? this.width,
      type: type ?? this.type,
      size: size ?? this.size,
      color: color ?? this.color,
      gradient: gradient ?? this.gradient,
      radius: radius ?? this.radius,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      style: style ?? this.style,
      insets: insets ?? this.insets,
      position: position ?? this.position,
      padding: padding ?? this.padding,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MyTabIndicator &&
        other.runtimeType == runtimeType &&
        other._themeColor == _themeColor &&
        other.height == height &&
        other.width == width &&
        other.type == type &&
        other.size == size &&
        other.color == color &&
        listEquals(other.gradient, gradient) &&
        other.radius == radius &&
        other.strokeWidth == strokeWidth &&
        other.style == style &&
        other.insets == insets &&
        other.position == position &&
        other.padding == padding;
  }

  @override
  int get hashCode => Object.hash(
    _themeColor,
    height,
    width,
    type,
    size,
    color,
    gradient == null ? null : Object.hashAll(gradient!),
    radius,
    strokeWidth,
    style,
    insets,
    position,
    padding,
  );

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    if (type == MyTabIndicatorType.dot) {
      return _DotIndicatorPainter(this, onChanged);
    } else if (type == MyTabIndicatorType.line) {
      if (size == MyTabIndicatorSize.tiny) {
        return _TabIndicatorPainter(
          copyWith(width: width ?? 20, radius: radius ?? 4),
          onChanged,
        );
      } else {
        return _TabIndicatorPainter(this, onChanged);
      }
    } else if (type == MyTabIndicatorType.material) {
      return _MaterialIndicatorPainter(this, onChanged);
    } else if (type == MyTabIndicatorType.capsule) {
      return _TabIndicatorPainter(
        copyWith(
          position: MyTabIndicatorPosition.center,
          height: height ?? 36,
          radius: radius ?? 100,
        ),
        onChanged,
      );
    }

    return _NoIndicatorPainter();
  }
}

class _MaterialIndicatorPainter extends BoxPainter {
  _MaterialIndicatorPainter(this.decoration, VoidCallback? onChanged)
    : super(onChanged);

  final MyTabIndicator decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    assert(configuration.size != null, '');

    final double tabWidth = configuration.size!.width;
    final double tabHeight = configuration.size!.height;
    final double indicatorHeight = decoration.height ?? 4;
    final bool rtl = configuration.textDirection == TextDirection.rtl;

    double left = offset.dx + decoration.padding.horizontal;
    double width = tabWidth - decoration.padding.horizontal * 2;

    if (decoration.size == MyTabIndicatorSize.tiny) {
      width = decoration.width ?? 20;
      left = offset.dx + tabWidth / 2 - width / 2;
    } else if (decoration.size == MyTabIndicatorSize.normal) {
      width = decoration.width ?? (tabWidth - 16);
      // Inset 6 from the reading start of the tab.
      left = rtl ? offset.dx + tabWidth - 6 - width : offset.dx + 6;
    }

    final bool isBottom = decoration.position == MyTabIndicatorPosition.bottom;

    final double top = offset.dy + (isBottom ? tabHeight - indicatorHeight : 0);

    final Rect rect = Rect.fromLTWH(left, top, width, indicatorHeight);

    final Paint paint = Paint()
      ..color = decoration._paintColor
      ..style = decoration.style
      ..strokeWidth = decoration.strokeWidth
      ..strokeCap = StrokeCap.round;

    if (decoration.gradient != null && decoration.gradient.isNotBlank) {
      // The gradient runs from the reading start to the reading end.
      paint.shader = ui.Gradient.linear(
        Offset(rtl ? rect.right : rect.left, 0),
        Offset(rtl ? rect.left : rect.right, 0),
        decoration.gradient!,
      );
    }

    final double radiusTop = isBottom ? decoration.radius ?? 8 : 0;
    final double radiusBottom = !isBottom ? decoration.radius ?? 8 : 0;

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        rect,
        topRight: Radius.circular(radiusTop),
        topLeft: Radius.circular(radiusTop),
        bottomRight: Radius.circular(radiusBottom),
        bottomLeft: Radius.circular(radiusBottom),
      ),
      paint,
    );
  }
}

class _TabIndicatorPainter extends BoxPainter {
  _TabIndicatorPainter(this.decoration, VoidCallback? onChanged)
    : super(onChanged);

  final MyTabIndicator decoration;

  double get indicatorHeight => decoration.height ?? 3;
  double get indicatorWidth => decoration.width ?? 0;
  double get indicatorRadius => decoration.radius ?? 2;
  EdgeInsetsGeometry get padding => decoration.padding;

  Rect _indicatorRectFor(Rect rect, TextDirection textDirection) {
    final Rect indicator = padding.resolve(textDirection).deflateRect(rect);

    double width = indicatorWidth > 0 ? indicatorWidth : indicator.width;

    if (decoration.type != MyTabIndicatorType.capsule &&
        decoration.size == MyTabIndicatorSize.tiny) {
      width = decoration.width ?? 20;
    } else if (decoration.size == MyTabIndicatorSize.normal) {
      width = decoration.width ?? (width - 16);
    }

    final double height = indicatorHeight > 0
        ? indicatorHeight
        : indicator.height;
    final double left = (indicator.left + indicator.right - width) * 0.5;
    double top;

    switch (decoration.position) {
      case MyTabIndicatorPosition.top:
        top = indicator.top;
      case MyTabIndicatorPosition.bottom:
        top = indicator.bottom - height;
      case MyTabIndicatorPosition.center:
        top = (indicator.height - height) * 0.5;
    }
    return Rect.fromLTWH(left, top, width, height);
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    assert(configuration.size != null, '');

    final Rect rect = offset & configuration.size!;
    final TextDirection textDirection = configuration.textDirection!;
    final Rect indicator = _indicatorRectFor(rect, textDirection);
    final bool rtl = textDirection == TextDirection.rtl;

    final Paint paint = Paint()
      ..color = decoration._paintColor
      ..style = decoration.style
      ..strokeWidth = decoration.strokeWidth
      ..strokeCap = StrokeCap.round;

    if (decoration.gradient != null && decoration.gradient.isNotBlank) {
      // The gradient runs from the reading start to the reading end.
      paint.shader = ui.Gradient.linear(
        Offset(rtl ? rect.right : rect.left, 0),
        Offset(rtl ? rect.left : rect.right, 0),
        decoration.gradient!,
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(indicator, Radius.circular(indicatorRadius)),
      paint,
    );
  }
}

class _DotIndicatorPainter extends BoxPainter {
  _DotIndicatorPainter(this.decoration, VoidCallback? onChanged)
    : super(onChanged);

  final MyTabIndicator decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    assert(configuration.size != null, '');

    final Rect rect = offset & configuration.size!;
    final TextDirection? textDirection = configuration.textDirection;
    final bool rtl = textDirection == TextDirection.rtl;
    final Rect indicator = decoration.insets
        .resolve(textDirection)
        .deflateRect(rect);

    final double x = indicator.left + indicator.width / 2;
    double y;

    switch (decoration.position) {
      case MyTabIndicatorPosition.top:
        y = indicator.top;
      case MyTabIndicatorPosition.bottom:
        y = indicator.bottom;
      case MyTabIndicatorPosition.center:
        y = indicator.top + indicator.height / 2;
    }

    final Paint paint = Paint()
      ..color = decoration._paintColor
      ..style = decoration.style
      ..strokeWidth = decoration.strokeWidth
      ..strokeCap = StrokeCap.round;

    if (decoration.gradient != null && decoration.gradient.isNotBlank) {
      // The gradient runs from the reading start to the reading end.
      paint.shader = ui.Gradient.linear(
        Offset(rtl ? rect.right : rect.left, 0),
        Offset(rtl ? rect.left : rect.right, 0),
        decoration.gradient!,
      );
    }

    canvas.drawCircle(Offset(x, y), decoration.radius ?? 3, paint);
  }
}

class _NoIndicatorPainter extends BoxPainter {
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {}
}
