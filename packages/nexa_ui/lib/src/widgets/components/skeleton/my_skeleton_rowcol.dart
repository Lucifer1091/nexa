import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import './my_skeleton.dart';

/// The look of the highlight animation of a [MySkeleton].
@immutable
class MySkeletonStyle {
  /// Creates a [MySkeletonStyle].
  const MySkeletonStyle({
    this.duration = const Duration(milliseconds: 1500),
    this.curve = Curves.linear,
    this.direction = MySkeletonDirection.startToEnd,
    this.enabled = true,
    this.lightColors = _defaultLightColors,
    this.darkColors = _defaultDarkColors,
    this.stops = _defaultStops,
  });

  static const List<Color> _defaultLightColors = <Color>[
    Color.fromRGBO(0, 0, 0, 0.1),
    Color.fromRGBO(0, 0, 0, 0.1),
    Color(0x44CCCCCC),
    Color.fromRGBO(0, 0, 0, 0.1),
    Color.fromRGBO(0, 0, 0, 0.1),
  ];

  static const List<Color> _defaultDarkColors = <Color>[
    Color(0xff2A2C2E),
    Color(0xff2A2C2E),
    Color(0xff3A3E3F),
    Color(0xff2A2C2E),
    Color(0xff2A2C2E),
  ];

  static const List<double> _defaultStops = <double>[0, 0.35, 0.5, 0.65, 1];

  /// The duration of one sweep of the highlight; defaults to 1.5 seconds.
  final Duration duration;

  /// The curve applied to the sweep; defaults to [Curves.linear].
  final Curve curve;

  /// The direction in which the highlight moves; defaults to
  /// [MySkeletonDirection.startToEnd].
  final MySkeletonDirection direction;

  /// Whether the highlight animation runs.
  final bool enabled;

  /// The gradient colors of the highlight in light mode.
  final List<Color> lightColors;

  /// The gradient colors of the highlight in dark mode.
  final List<Color> darkColors;

  /// The positions, from 0 to 1, of [lightColors] and [darkColors] along the
  /// gradient.
  final List<double> stops;

  /// Returns [lightColors] or [darkColors], depending on the brightness of the
  /// current theme.
  List<Color> resolveColors(BuildContext context) {
    final brightness = MyTheme.of(context).brightness;
    return brightness == Brightness.dark ? darkColors : lightColors;
  }

  /// Returns a copy of this style with the given fields replaced.
  MySkeletonStyle copyWith({
    Duration? duration,
    Curve? curve,
    MySkeletonDirection? direction,
    bool? enabled,
    List<Color>? lightColors,
    List<Color>? darkColors,
    List<double>? stops,
  }) {
    return MySkeletonStyle(
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      direction: direction ?? this.direction,
      enabled: enabled ?? this.enabled,
      lightColors: lightColors ?? this.lightColors,
      darkColors: darkColors ?? this.darkColors,
      stops: stops ?? this.stops,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MySkeletonStyle &&
          duration == other.duration &&
          curve == other.curve &&
          direction == other.direction &&
          enabled == other.enabled &&
          listEquals(lightColors, other.lightColors) &&
          listEquals(darkColors, other.darkColors) &&
          listEquals(stops, other.stops);

  @override
  int get hashCode =>
      duration.hashCode ^
      curve.hashCode ^
      direction.hashCode ^
      enabled.hashCode ^
      Object.hashAll(lightColors) ^
      Object.hashAll(darkColors) ^
      Object.hashAll(stops);
}

/// The layout style of a [MySkeletonRowCol].
class MySkeletonRowColStyle {
  /// Creates a [MySkeletonRowColStyle]; [rowSpacing] defaults to 16.
  const MySkeletonRowColStyle({this.rowSpacing = _defaultRowSpacing});

  /// Returns the vertical gap between rows for the given context.
  final double Function(BuildContext) rowSpacing;

  static double _defaultRowSpacing(BuildContext context) => 16;
}

/// A grid of placeholder items arranged in rows, for [MySkeleton.fromRowCol].
class MySkeletonRowCol {
  /// Creates a [MySkeletonRowCol] from [objects], a non-empty list of non-empty
  /// rows.
  MySkeletonRowCol({
    required this.objects,
    this.style = const MySkeletonRowColStyle(),
  }) : assert(objects.isNotEmpty && objects.every((row) => row.isNotEmpty), '');

  /// The rows of items; each inner list is laid out horizontally.
  final List<List<MySkeletonItem>> objects;

  /// The spacing between the rows.
  final MySkeletonRowColStyle style;

  /// Returns the total height of the rows, including the gaps between them.
  ///
  /// The height of a row is that of its tallest item.
  double visualHeight(BuildContext context) {
    var rowSpacing = style.rowSpacing(context);
    assert(rowSpacing >= 0, '');

    if (rowSpacing < 0) rowSpacing = 0;

    return objects
            .map(
              (row) => row.fold<num>(
                0,
                (a, b) => a > b.visualHeight ? a : b.visualHeight,
              ),
            )
            .fold<num>(0, (a, b) => a + b) +
        rowSpacing * (objects.length - 1);
  }
}

/// The colors and corner radius of a [MySkeletonItem].
class MySkeletonItemStyle {
  /// Creates a [MySkeletonItemStyle].
  ///
  /// The defaults are the theme's secondary color and a radius of 3.
  const MySkeletonItemStyle({
    this.background = _defaultBackground,
    this.borderRadius = _textBorderRadius,
  });

  /// Creates a style for circular items.
  const MySkeletonItemStyle.circle({this.background = _defaultBackground})
    : borderRadius = _circleBorderRadius;

  /// Creates a style for rectangular items, with a radius of 6.
  const MySkeletonItemStyle.rect({this.background = _defaultBackground})
    : borderRadius = _rectBorderRadius;

  /// Creates a style for text lines, with a radius of 3.
  const MySkeletonItemStyle.text({this.background = _defaultBackground})
    : borderRadius = _textBorderRadius;

  /// Creates a style for spacers, which have a transparent background.
  const MySkeletonItemStyle.spacer()
    : background = _transparentBackground,
      borderRadius = _textBorderRadius;

  /// Returns the background color of the item; defaults to the theme's
  /// secondary color.
  final Color Function(BuildContext) background;

  /// Returns the corner radius of the item.
  final double Function(BuildContext) borderRadius;

  static Color _defaultBackground(BuildContext context) =>
      context.colorScheme.secondary;

  static Color _transparentBackground(BuildContext context) =>
      Colors.transparent;

  static double _circleBorderRadius(BuildContext context) => 9999;

  static double _rectBorderRadius(BuildContext context) => 6;

  static double _textBorderRadius(BuildContext context) => 3;
}

/// A single placeholder shape in a [MySkeletonRowCol].
///
/// The default constructor creates a rounded bar; the named constructors
/// create circles, rectangles, text lines and invisible spacers.
class MySkeletonItem {
  /// Creates a [MySkeletonItem], by default a 16 pixel high bar that expands
  /// to fill the available width.
  const MySkeletonItem({
    this.width,
    this.height = 16,
    this.flex = 1,
    this.margin = EdgeInsets.zero,
    this.style = const MySkeletonItemStyle(),
  });

  /// Creates a circular item, 48 by 48 pixels by default.
  const MySkeletonItem.circle({
    this.width = 48,
    this.height = 48,
    this.flex,
    this.margin = EdgeInsets.zero,
    this.style = const MySkeletonItemStyle.circle(),
  });

  /// Creates a rectangular item with slightly rounded corners.
  const MySkeletonItem.rect({
    this.width,
    this.height = 16,
    this.flex = 1,
    this.margin = EdgeInsets.zero,
    this.style = const MySkeletonItemStyle.rect(),
  });

  /// Creates a text line placeholder.
  const MySkeletonItem.text({
    this.width,
    this.height = 16,
    this.flex = 1,
    this.margin = EdgeInsets.zero,
    this.style = const MySkeletonItemStyle.text(),
  });

  /// Creates an invisible item that only takes up space.
  const MySkeletonItem.spacer({
    this.width,
    this.height,
    this.flex,
    this.margin = EdgeInsets.zero,
  }) : style = const MySkeletonItemStyle.spacer();

  /// The width in logical pixels; when null the item takes the width given by
  /// [flex].
  final double? width;

  /// The height in logical pixels.
  final double? height;

  /// The flex factor of the item in its row; when null the item has a fixed
  /// width instead of expanding.
  final int? flex;

  /// The empty space around the item.
  final EdgeInsetsGeometry margin;

  /// The colors and corner radius of the item.
  final MySkeletonItemStyle style;

  /// The height of the item including the vertical [margin].
  double get visualHeight => (height ?? 0) + margin.vertical;
}
