import 'dart:async';
import 'dart:math';
import 'dart:ui' show PathMetric, Tangent;

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import './infinite_progress.dart';
import './my_loader_options.dart';

part 'activity_indicator.dart';
part 'ball_pulse_sync.dart';
part 'ball_spin_fade.dart';
part 'basic_indicators.dart';
part 'cardio_indicator.dart';
part 'clock_indicator.dart';
part 'square_indicator.dart';
part 'text_loader.dart';
part 'trefoil_indicator.dart';
part 'triangle_indicator.dart';
part 'wobble_indicator.dart';

/// A loading animation that can be shown by [MyLoader].
///
/// Use the static instances such as [circle] and [dots], or create a subclass
/// instance to customize the shape.
///
/// When [buildIcon] is called with options, the values in those options take
/// precedence over the loader's own [options].
abstract class MyLoaderIcon {
  /// Creates a loader icon with the given [options].
  const MyLoaderIcon({this.options = const MyLoaderOptions()});

  /// The default options of this loader, such as color, size and duration.
  final MyLoaderOptions options;

  /// Builds the indicator widget.
  ///
  /// Values in [options] override the matching values in
  /// [MyLoaderIcon.options]. The size must be set by one of them.
  Widget buildIcon(BuildContext context, MyLoaderOptions? options);

  /// A circular progress indicator.
  static const MyLoaderIcon circle = MyCircleLoader();

  /// Three bouncing dots.
  static const MyLoaderIcon dots = MyDotsLoader();

  /// A ring of dots that spin and fade.
  static const MyLoaderIcon spin = MySpinLoader();

  /// A triangle whose outline is drawn progressively.
  static const MyLoaderIcon triangle = MyTriangleLoader();

  /// A square whose outline is drawn progressively.
  static const MyLoaderIcon square = MySquareLoader();

  /// A linear progress indicator.
  static const MyLoaderIcon line = MyLineLoader();

  /// A heartbeat-like line that is drawn progressively.
  static const MyLoaderIcon cardio = MyCardioLoader();

  /// A clock face with moving hands.
  static const MyLoaderIcon clock = MyClockLoader();

  /// A ring of lines that grow and fade in sequence.
  static const MyLoaderIcon activity = MyActivityLoader();

  /// A bar with a segment moving back and forth.
  static const MyLoaderIcon wobble = MyWobbleLoader();

  /// A text-based animated loader.
  static const MyLoaderIcon text = MyTextLoader();

  /// A trefoil knot whose line is drawn progressively.
  static const MyLoaderIcon trefoil = MyTrefoilLoader();
}

/// A circular progress indicator, see [MyLoaderIcon.circle].
class MyCircleLoader extends MyLoaderIcon {
  /// Creates a circular loader with the given [size] in logical pixels.
  const MyCircleLoader({super.options, this.size});

  /// The diameter in logical pixels.
  ///
  /// If null, it comes from the loader size.
  final double? size;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _MyCircleIndicator(size: size, options: options.merge(defaults));
}

/// Three bouncing dots, see [MyLoaderIcon.dots].
class MyDotsLoader extends MyLoaderIcon {
  /// Creates a bouncing-dots loader.
  ///
  /// By default the animation cycle lasts 400 milliseconds.
  const MyDotsLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 400),
    ),
    this.radius,
    this.extent,
    this.spacing,
  });

  /// The radius of each dot in logical pixels.
  ///
  /// If null, it is derived from the loader size.
  final double? radius;

  /// The vertical distance the dots move in logical pixels.
  ///
  /// If null, it is derived from the loader size.
  final double? extent;

  /// The horizontal space between the dots. Defaults to 3.
  final double? spacing;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _BallPulseSync(
        radius: radius,
        extent: extent,
        spacing: spacing,
        options: options.merge(defaults),
      );
}

/// A triangle whose outline is drawn progressively, see
/// [MyLoaderIcon.triangle].
class MyTriangleLoader extends MyLoaderIcon {
  /// Creates a triangle loader.
  ///
  /// By default the animation cycle lasts 1.5 seconds.
  const MyTriangleLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 1500),
    ),
    this.size,
  });

  /// The width and height in logical pixels.
  ///
  /// If null, it comes from the loader size.
  final double? size;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _TriangleIndicator(size: size, options: options.merge(defaults));
}

/// A square whose outline is drawn progressively, see [MyLoaderIcon.square].
class MySquareLoader extends MyLoaderIcon {
  /// Creates a square loader.
  ///
  /// By default the animation cycle lasts 1.5 seconds.
  const MySquareLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 1500),
    ),
    this.size,
  });

  /// The width and height in logical pixels.
  ///
  /// If null, it comes from the loader size.
  final double? size;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _SquareIndicator(size: size, options: options.merge(defaults));
}

/// A linear progress indicator, see [MyLoaderIcon.line].
class MyLineLoader extends MyLoaderIcon {
  /// Creates a linear loader with the given [height] and [borderRadius].
  const MyLineLoader({super.options, this.height, this.borderRadius});

  /// The thickness of the line in logical pixels. Defaults to 8.
  final double? height;

  /// The corner radius of the line, or null for the medium theme radius.
  final BorderRadius? borderRadius;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _MyLinearIndicator(
        height: height,
        borderRadius: borderRadius,
        options: options.merge(defaults),
      );
}

/// A ring of balls that spin and fade, see [MyLoaderIcon.spin].
class MySpinLoader extends MyLoaderIcon {
  /// Creates a spinning-balls loader.
  ///
  /// By default the animation cycle lasts 500 milliseconds.
  const MySpinLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 500),
    ),
    this.radius,
    this.minBallRadius,
    this.maxBallRadius,
    this.minBallAlpha,
    this.maxBallAlpha,
  });

  /// The radius of the ring in logical pixels.
  ///
  /// If null, it is half the loader size.
  final double? radius;

  /// The radius of the smallest ball. If null, it is derived from the loader
  /// size.
  final double? minBallRadius;

  /// The radius of the largest ball. If null, it is derived from the loader
  /// size.
  final double? maxBallRadius;

  /// The minimum opacity of a ball, from 0 to 255. Defaults to 77.
  final double? minBallAlpha;

  /// The maximum opacity of a ball, from 0 to 255. Defaults to 255.
  final double? maxBallAlpha;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _BallSpinFade(
        radius: radius,
        minBallRadius: minBallRadius,
        maxBallRadius: maxBallRadius,
        minBallAlpha: minBallAlpha,
        maxBallAlpha: maxBallAlpha,
        options: options.merge(defaults),
      );
}

/// A heartbeat-like line, see [MyLoaderIcon.cardio].
class MyCardioLoader extends MyLoaderIcon {
  /// Creates a cardio loader.
  ///
  /// By default the animation cycle lasts 1.75 seconds.
  const MyCardioLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 1750),
    ),
    this.size,
  });

  /// The width and height in logical pixels.
  ///
  /// If null, it comes from the loader size.
  final double? size;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _CardioLoader(size: size, options: options.merge(defaults));
}

/// A clock face with moving hands, see [MyLoaderIcon.clock].
class MyClockLoader extends MyLoaderIcon {
  /// Creates a clock loader.
  ///
  /// By default the animation cycle lasts 2 seconds.
  const MyClockLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 2000),
    ),
    this.size,
  });

  /// The width and height in logical pixels.
  ///
  /// If null, it comes from the loader size.
  final double? size;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _ClockIndicator(size: size, options: options.merge(defaults));
}

/// A ring of lines that grow and fade in sequence, see [MyLoaderIcon.activity].
class MyActivityLoader extends MyLoaderIcon {
  /// Creates an activity loader.
  ///
  /// By default the animation cycle lasts 500 milliseconds.
  const MyActivityLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 500),
    ),
    this.radius,
    this.minLineWidth,
    this.maxLineWidth,
    this.minLineHeight,
    this.maxLineHeight,
    this.minBallAlpha,
    this.maxBallAlpha,
  });

  /// The radius of the ring in logical pixels.
  ///
  /// If null, it is derived from the loader size.
  final double? radius;

  /// The width of the thinnest line.
  ///
  /// If null, it is derived from the loader size.
  final double? minLineWidth;

  /// The width of the thickest line.
  ///
  /// If null, it is derived from the loader size.
  final double? maxLineWidth;

  /// The height of the shortest line.
  ///
  /// If null, it is derived from the loader size.
  final double? minLineHeight;

  /// The height of the tallest line.
  ///
  /// If null, it is derived from the loader size.
  final double? maxLineHeight;

  /// The minimum opacity of a line, from 0 to 255. Defaults to 77.
  final double? minBallAlpha;

  /// The maximum opacity of a line, from 0 to 255. Defaults to 255.
  final double? maxBallAlpha;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _ActivityIndicator(
        radius: radius,
        minLineWidth: minLineWidth,
        maxLineWidth: maxLineWidth,
        minLineHeight: minLineHeight,
        maxLineHeight: maxLineHeight,
        minBallAlpha: minBallAlpha,
        maxBallAlpha: maxBallAlpha,
        options: options.merge(defaults),
      );
}

/// A bar with a segment moving back and forth, see [MyLoaderIcon.wobble].
class MyWobbleLoader extends MyLoaderIcon {
  /// Creates a wobble loader.
  ///
  /// By default the animation cycle lasts 1 second.
  const MyWobbleLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 1000),
    ),
    this.height,
    this.width,
  });

  /// The height of the bar in logical pixels.
  ///
  /// If null, it is derived from the loader size.
  final double? height;

  /// The width of the bar in logical pixels. Defaults to 80.
  final double? width;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _LineWobbleIndicator(
        height: height,
        width: width,
        options: options.merge(defaults),
      );
}

/// A text-based animated loader, see [MyLoaderIcon.text].
class MyTextLoader extends MyLoaderIcon {
  /// Creates a text loader.
  ///
  /// By default the animation cycle lasts 1.5 seconds.
  const MyTextLoader({
    super.options = const MyLoaderOptions(
      duration: Duration(milliseconds: 1500),
    ),
    this.size,
    this.style,
  });

  /// The font size in logical pixels.
  ///
  /// If null, it comes from the loader size.
  final double? size;

  /// The text style of the loader, or null for the default.
  final TextStyle? style;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _TextLoader(size: size, style: style, options: options.merge(defaults));
}

/// A trefoil knot whose line is drawn progressively, see
/// [MyLoaderIcon.trefoil].
class MyTrefoilLoader extends MyLoaderIcon {
  /// Creates a trefoil loader.
  ///
  /// By default the animation cycle lasts 3 seconds.
  const MyTrefoilLoader({
    super.options = const MyLoaderOptions(duration: Duration(seconds: 3)),
    this.size,
  });

  /// The width and height in logical pixels.
  ///
  /// If null, it comes from the loader size.
  final double? size;

  @override
  Widget buildIcon(BuildContext context, MyLoaderOptions? defaults) =>
      _TrefoilLoader(size: size, options: options.merge(defaults));
}
