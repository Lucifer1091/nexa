import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Adds [toBorderSide] to [MyBorderSide].
extension MyBorderSideToBorderSide on MyBorderSide {
  /// Converts this to a [BorderSide], or [BorderSide.none] when [width] is null
  /// or zero.
  BorderSide toBorderSide() {
    if (width == null || width == 0) return BorderSide.none;
    return BorderSide(
      color: color ?? const Color(0x00000000),
      width: width ?? 1,
      style: style ?? BorderStyle.solid,
      strokeAlign: strokeAlign ?? BorderSide.strokeAlignInside,
    );
  }
}

/// Adds [toBorder] to [MyBorder].
extension MyBorderToBorder on MyBorder {
  /// Converts this to a [Border], using [BorderSide.none] for missing sides.
  ///
  /// The [MyBorder.start] and [MyBorder.end] sides are placed on the physical
  /// left or right according to [textDirection] (left to right when null).
  Border toBorder({TextDirection? textDirection}) {
    final startSide = start?.toBorderSide() ?? BorderSide.none;
    final endSide = end?.toBorderSide() ?? BorderSide.none;
    final rtl = textDirection == TextDirection.rtl;
    return Border(
      top: top?.toBorderSide() ?? BorderSide.none,
      right: rtl ? startSide : endSide,
      bottom: bottom?.toBorderSide() ?? BorderSide.none,
      left: rtl ? endSide : startSide,
    );
  }
}

/// {@template MyBorder}
/// A wrapper around the [Border] class with a reasonable merge.
/// {@endtemplate}
class MyBorder {
  /// {@macro MyBorder}
  const MyBorder({
    this.canMerge = true,
    this.padding,
    this.radius,
    this.top,
    this.end,
    this.bottom,
    this.start,
    this.offset,
  });

  /// Creates a border whose sides are all the same.
  const MyBorder.fromBorderSide(
    MyBorderSide side, {
    this.canMerge = true,
    this.padding,
    this.radius,
    this.offset,
  }) : top = side,
       end = side,
       bottom = side,
       start = side;

  /// Creates a border with symmetrical vertical and horizontal sides.
  ///
  /// The `vertical` argument applies to the [start] and [end] sides, and the
  /// `horizontal` argument applies to the [top] and [bottom] sides.
  const MyBorder.symmetric({
    MyBorderSide? vertical,
    MyBorderSide? horizontal,
    this.canMerge = true,
    this.padding,
    this.radius,
    this.offset,
  }) : start = vertical,
       top = horizontal,
       end = vertical,
       bottom = horizontal;

  /// A uniform border with all sides the same color and width.
  ///
  /// The sides default to black solid borders, one logical pixel wide.
  factory MyBorder.all({
    bool canMerge = true,
    Color? color,
    double? width,
    BorderStyle? style,
    double? strokeAlign,
    EdgeInsetsGeometry? padding,
    BorderRadiusGeometry? radius,
    double? offset,
  }) {
    final side = MyBorderSide(
      color: color,
      width: width,
      style: style,
      strokeAlign: strokeAlign,
    );
    return MyBorder.fromBorderSide(
      side,
      padding: padding,
      canMerge: canMerge,
      radius: radius,
      offset: offset,
    );
  }

  /// Linearly interpolates between [a] and [b] at position [t].
  static MyBorder? lerp(MyBorder? a, MyBorder? b, double t) {
    if (identical(a, b)) return a;
    return MyBorder(
      canMerge: b?.canMerge ?? a?.canMerge ?? true,
      padding: EdgeInsetsGeometry.lerp(a?.padding, b?.padding, t),
      radius: BorderRadiusGeometry.lerp(a?.radius, b?.radius, t),
      top: MyBorderSide.lerp(a?.top, b?.top, t),
      end: MyBorderSide.lerp(a?.end, b?.end, t),
      bottom: MyBorderSide.lerp(a?.bottom, b?.bottom, t),
      start: MyBorderSide.lerp(a?.start, b?.start, t),
      offset: lerpDouble(a?.offset, b?.offset, t),
    );
  }

  /// Whether any side of this border has a non-zero width.
  bool get hasBorder =>
      (top?.width ?? 0) != 0 ||
      (end?.width ?? 0) != 0 ||
      (bottom?.width ?? 0) != 0 ||
      (start?.width ?? 0) != 0;

  /// A border without any visible side that does not merge with others.
  static const MyBorder none = MyBorder(canMerge: false);

  /// Creates a [MyBorder] that represents the addition of the two given
  /// [MyBorder]s.
  MyBorder merge(MyBorder? other) {
    if (other == null) return this;
    if (!other.canMerge) return other;
    if (other is MyRoundedSuperellipseBorder) {
      return MyRoundedSuperellipseBorder(
        side: switch (this) {
          final MyRoundedSuperellipseBorder border =>
            border.side?.merge(other.side) ?? other.side,
          _ => other.side,
        },
        radius: other.radius ?? radius,
      );
    }
    return copyWith(
      top: top?.merge(other.top) ?? other.top,
      end: end?.merge(other.end) ?? other.end,
      bottom: bottom?.merge(other.bottom) ?? other.bottom,
      start: start?.merge(other.start) ?? other.start,
      padding: other.padding,
      radius: other.radius,
      offset: other.offset,
    );
  }

  /// Returns a copy with the given fields replaced.
  MyBorder copyWith({
    EdgeInsetsGeometry? padding,
    MyBorderSide? top,
    MyBorderSide? end,
    MyBorderSide? bottom,
    MyBorderSide? start,
    BorderRadiusGeometry? radius,
    double? offset,
  }) {
    return MyBorder(
      canMerge: canMerge,
      top: top ?? this.top,
      end: end ?? this.end,
      bottom: bottom ?? this.bottom,
      start: start ?? this.start,
      padding: padding ?? this.padding,
      radius: radius ?? this.radius,
      offset: offset ?? this.offset,
    );
  }

  /// Whether to merge with another border, defaults to true.
  final bool canMerge;

  /// The padding of the border, defaults to null.
  final EdgeInsetsGeometry? padding;

  /// The border radius of the border, defaults to null.
  final BorderRadiusGeometry? radius;

  /// The top side of this border.
  final MyBorderSide? top;

  /// The side of this border at the end of the reading direction (the right
  /// in left-to-right text, the left in right-to-left text).
  final MyBorderSide? end;

  /// The bottom side of this border.
  final MyBorderSide? bottom;

  /// The side of this border at the start of the reading direction (the left
  /// in left-to-right text, the right in right-to-left text).
  final MyBorderSide? start;

  /// The offset between the border and the widget.
  ///
  /// NOTE: This is supported only by the secondaryBorder, because the border is
  /// drawn outward of the widget.
  final double? offset;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is MyBorder &&
        other.canMerge == canMerge &&
        other.padding == padding &&
        other.radius == radius &&
        other.top == top &&
        other.end == end &&
        other.bottom == bottom &&
        other.start == start &&
        other.offset == offset;
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    canMerge,
    padding,
    radius,
    top,
    end,
    bottom,
    start,
    offset,
  );

  @override
  String toString() {
    return '''MyBorder(canMerge: $canMerge, padding: $padding, radius: $radius, top: $top, end: $end, bottom: $bottom, start: $start, offset: $offset)''';
  }
}

/// Creates the side of a border.
@immutable
class MyBorderSide with Diagnosticable {
  /// Creates the side of a border.
  const MyBorderSide({
    this.canMerge = true,
    this.color,
    this.width,
    this.style,
    this.strokeAlign,
  }) : assert(width == null || width >= 0.0, '');

  /// Merges two border sides into one
  MyBorderSide merge(MyBorderSide? other) {
    if (other == null) return this;
    if (!other.canMerge) return other;
    return copyWith(
      color: other.color,
      width: other.width,
      style: other.style,
      strokeAlign: other.strokeAlign,
    );
  }

  /// Whether to merge the border side
  final bool canMerge;

  /// The color of this side of the border.
  final Color? color;

  /// The width of this side of the border, in logical pixels.
  ///
  /// Setting width to 0.0 will result in a hairline border. This means that
  /// the border will have the width of one physical pixel. Hairline
  /// rendering takes shortcuts when the path overlaps a pixel more than once.
  /// This means that it will render faster than otherwise, but it might
  /// double-hit pixels, giving it a slightly darker/lighter result.
  final double? width;

  /// The style of this side of the border.
  final BorderStyle? style;

  /// A hairline black border that is not rendered.
  static const MyBorderSide none = MyBorderSide(canMerge: false);

  /// The relative position of the stroke on a [MyBorderSide] in an
  /// [OutlinedBorder] or [Border].
  ///
  /// Values typically range from -1.0 ([BorderSide.strokeAlignInside], inside
  /// border, default) to 1.0 ([BorderSide.strokeAlignOutside], outside border),
  /// without any bound constraints (e.g., a value of -2.0 is not typical, but
  /// allowed).
  /// A value of 0 ([BorderSide.strokeAlignCenter]) will center the border on
  /// the edge of the widget.
  ///
  /// When set to [BorderSide.strokeAlignInside], the stroke is drawn completely
  /// inside
  /// the widget. For [BorderSide.strokeAlignCenter] and
  /// [BorderSide.strokeAlignOutside], a property
  /// such as [Container.clipBehavior] can be used in an outside widget to clip
  /// it. If [Container.decoration] has a border, the container may incorporate
  /// [width] as additional padding:
  /// - [BorderSide.strokeAlignInside] provides padding with full [width].
  /// - [BorderSide.strokeAlignCenter] provides padding with half [width].
  /// - [BorderSide.strokeAlignOutside] provides zero padding, as stroke is
  /// drawn entirely outside.
  ///
  /// This property is not honored by toPaint (because the [Paint] object
  /// cannot represent it); it is intended that classes that use
  /// [MyBorderSide] objects implement this property when painting borders by
  /// suitably inflating or deflating their regions.
  final double? strokeAlign;

  /// Creates a copy of this border but with the given fields replaced with the
  /// new values.
  MyBorderSide copyWith({
    bool? canMerge,
    Color? color,
    double? width,
    BorderStyle? style,
    double? strokeAlign,
  }) {
    return MyBorderSide(
      canMerge: canMerge ?? this.canMerge,
      color: color ?? this.color,
      width: width ?? this.width,
      style: style ?? this.style,
      strokeAlign: strokeAlign ?? this.strokeAlign,
    );
  }

  /// Linearly interpolates between [a] and [b] at position [t].
  static MyBorderSide? lerp(MyBorderSide? a, MyBorderSide? b, double t) {
    if (identical(a, b)) return a;
    return MyBorderSide(
      canMerge: b?.canMerge ?? a?.canMerge ?? true,
      color: Color.lerp(a?.color, b?.color, t),
      width: lerpDouble(a?.width, b?.width, t),
      style: t < 0.5 ? a?.style : b?.style,
      strokeAlign: lerpDouble(a?.strokeAlign, b?.strokeAlign, t),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is MyBorderSide &&
        other.canMerge == canMerge &&
        other.color == color &&
        other.width == width &&
        other.style == style &&
        other.strokeAlign == strokeAlign;
  }

  @override
  int get hashCode => Object.hash(canMerge, color, width, style, strokeAlign);

  @override
  String toStringShort() => 'MyBorderSide';

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Color>(
          'color',
          color,
          defaultValue: const Color(0xFF000000),
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('canMerge', canMerge, defaultValue: true),
      );

    // ignore: cascade_invocations
    properties
      ..add(DoubleProperty('width', width, defaultValue: 1.0))
      ..add(
        DoubleProperty(
          'strokeAlign',
          strokeAlign,
          defaultValue: BorderSide.strokeAlignInside,
        ),
      )
      ..add(
        EnumProperty<BorderStyle>(
          'style',
          style,
          defaultValue: BorderStyle.solid,
        ),
      );
  }
}

/// Adds [toBorder] to [MyRoundedSuperellipseBorder].
extension MyRoundedSuperellipseBorderExt on MyRoundedSuperellipseBorder {
  /// Converts this to a [RoundedSuperellipseBorder].
  ///
  /// The radius is resolved with [textDirection] (left to right when null) and
  /// falls back to [defaultRadius].
  ShapeBorder toBorder({
    TextDirection? textDirection,
    BorderRadius defaultRadius = BorderRadius.zero,
  }) {
    final effectiveTextDirection = textDirection ?? TextDirection.ltr;
    return RoundedSuperellipseBorder(
      side: side?.toBorderSide() ?? BorderSide.none,
      borderRadius: radius?.resolve(effectiveTextDirection) ?? defaultRadius,
    );
  }
}

/// A rectangular border with rounded corners following the shape of an
/// [RSuperellipse].
@immutable
class MyRoundedSuperellipseBorder extends MyBorder {
  /// Creates a [MyRoundedSuperellipseBorder].
  const MyRoundedSuperellipseBorder({super.canMerge, this.side, super.radius});

  /// The outline drawn around the shape.
  final MyBorderSide? side;

  @override
  String toString() {
    return '''MyRoundedSuperellipseBorder(canMerge: $canMerge, side: $side, radius: $radius)''';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MyRoundedSuperellipseBorder &&
        other.canMerge == canMerge &&
        other.side == side &&
        other.radius == radius;
  }

  @override
  int get hashCode => Object.hash(canMerge, side, radius);
}
