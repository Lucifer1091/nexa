import 'package:material_ui/material_ui.dart';

/// The predefined sizes of a loader indicator.
enum MyLoaderSize {
  /// 16 logical pixels.
  extraSmall(16),

  /// 24 logical pixels.
  small(24),

  /// 32 logical pixels.
  medium(32),

  /// 48 logical pixels.
  large(48),

  /// 64 logical pixels.
  extraLarge(64);

  const MyLoaderSize(this.value);

  /// The size in logical pixels.
  final double value;
}

/// Options class for configuring loaders.
///
/// This class defines common configuration options that can be applied
/// to all loader animations in this package.
class MyLoaderOptions {
  /// Creates loader options. Options left null fall back to theme defaults of
  /// the indicator.
  const MyLoaderOptions({
    this.color,
    this.size,
    this.duration,
    this.backgroundColor,
    this.secondaryColor,
    this.tertiaryColor,
    this.strokeWidth,
    this.strokeCap,
  });

  /// The main color of the indicator.
  ///
  /// If null, the indicator picks a themed color.
  final Color? color;

  /// The size of the indicator, see [MyLoaderSize].
  final MyLoaderSize? size;

  /// The duration of one animation cycle.
  final Duration? duration;

  /// The color of the track or background of the indicator, for indicators that
  /// have one.
  final Color? backgroundColor;

  /// A second accent color, used by indicators with several colors.
  final Color? secondaryColor;

  /// A third accent color, used by indicators with several colors.
  final Color? tertiaryColor;

  /// The thickness of the stroke, for indicators that are drawn with a stroke.
  final double? strokeWidth;

  /// The shape of the stroke ends, for indicators that are drawn with a stroke.
  final StrokeCap? strokeCap;

  /// Returns a copy of these options with the given values replaced.
  MyLoaderOptions copyWith({
    Color? color,
    MyLoaderSize? size,
    Duration? duration,
    Color? backgroundColor,
    Color? secondaryColor,
    Color? tertiaryColor,
    double? strokeWidth,
    StrokeCap? strokeCap,
  }) {
    return MyLoaderOptions(
      color: color ?? this.color,
      size: size ?? this.size,
      duration: duration ?? this.duration,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      tertiaryColor: tertiaryColor ?? this.tertiaryColor,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      strokeCap: strokeCap ?? this.strokeCap,
    );
  }

  /// Returns a copy of these options in which the values set in [options] take
  /// precedence.
  ///
  /// Returns an equivalent copy if [options] is null.
  MyLoaderOptions merge(MyLoaderOptions? options) {
    return MyLoaderOptions(
      color: options?.color ?? color,
      size: options?.size ?? size,
      duration: options?.duration ?? duration,
      backgroundColor: options?.backgroundColor ?? backgroundColor,
      secondaryColor: options?.secondaryColor ?? secondaryColor,
      tertiaryColor: options?.tertiaryColor ?? tertiaryColor,
      strokeWidth: options?.strokeWidth ?? strokeWidth,
      strokeCap: options?.strokeCap ?? strokeCap,
    );
  }
}
