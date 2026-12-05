import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Applies a backdrop blur behind this widget's paint bounds.
///
/// If you only need to blur the child itself, prefer [ImageFiltered] because
/// it is usually cheaper than a [BackdropFilter].
class MyBlur extends StatelessWidget {
  /// Creates a [MyBlur].
  ///
  /// [blur] and [elevation] must not be negative.
  const MyBlur({
    super.key,
    this.child,
    this.height,
    this.width,
    this.blur = 5,
    this.elevation = 0,
    this.padding = EdgeInsets.zero,
    this.color = Colors.transparent,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
  }) : assert(blur >= 0, 'blur must be non-negative'),
       assert(elevation >= 0, 'elevation must be non-negative');

  /// The widget shown on top of the blurred backdrop.
  final Widget? child;

  /// The height of the blurred area, or null to size to [child].
  final double? height;

  /// The width of the blurred area, or null to size to [child].
  final double? width;

  /// The elevation of the [Material] shadow below the blurred area.
  ///
  /// No shadow is drawn when this is zero.
  final double elevation;

  /// The blur sigma applied to the backdrop, in logical pixels.
  ///
  /// No filter is applied when it is effectively zero.
  final double blur;

  /// The padding between the blurred area and [child].
  final EdgeInsetsGeometry padding;

  /// The tint painted over the blurred backdrop.
  final Color color;

  /// The corner radius used to clip the blurred area and its shadow.
  final BorderRadius? borderRadius;

  /// How the blurred area is clipped. Use [Clip.none] to disable clipping.
  final Clip clipBehavior;

  static const _kMinVisibleBlur = 0.001;

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      height: height,
      width: width,
      padding: padding,
      color: color,
      child: child,
    );

    if (blur > _kMinVisibleBlur) {
      content = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: content,
      );
    }

    if (clipBehavior != Clip.none) {
      final hasRoundedCorners =
          borderRadius != null && borderRadius != BorderRadius.zero;

      content = hasRoundedCorners
          ? ClipRRect(
              borderRadius: borderRadius!,
              clipBehavior: clipBehavior,
              child: content,
            )
          : ClipRect(clipBehavior: clipBehavior, child: content);
    }

    if (elevation <= 0) return content;

    return Material(
      elevation: elevation,
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: content,
    );
  }
}
