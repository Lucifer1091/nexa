import 'dart:ui' as ui;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../loading/indicators/my_loader_options.dart';
import '../loading/my_loader.dart';
import './my_image_provider.dart';

/// How a [MyImage] sizes, fits and clips its image.
///
/// The 72 pixel defaults apply to [MyImage.width] and [MyImage.height] when
/// they are not set.
enum MyImageType {
  /// Shows the image unscaled by default, clipped to a 72 pixel box.
  clip,

  /// Fits the image to the available height.
  fitHeight,

  /// Fits the image to the available width.
  fitWidth,

  /// Stretches the image to fill a 72 pixel box by default.
  stretch,

  /// Covers a 72 pixel square by default.
  square,

  /// Covers a 72 pixel box with rounded corners by default.
  squircle,

  /// Covers a 72 pixel box clipped to a circle by default.
  circle,
}

/// Displays an image from a URL, an asset, a file, memory or an icon.
///
/// A thin wrapper around [MyImageProvider] that adds a themed loading and
/// error placeholder and a shape chosen by [type].
///
/// ```dart
/// const MyImage(
///   source: 'https://example.com/photo.jpg',
///   type: MyImageType.circle,
///   width: 48,
///   height: 48,
/// )
/// ```
class MyImage extends StatelessWidget {
  /// Creates a [MyImage] showing [source].
  const MyImage({
    this.source,
    super.key,
    this.fit,
    this.width,
    this.height,
    this.type = MyImageType.squircle,
    this.loader,
    this.error,
    this.frameBuilder,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.color,
    this.opacity,
    this.colorBlendMode,
    this.colorFilter,
    this.alignment = Alignment.center,
    this.repeat = ImageRepeat.noRepeat,
    this.centerSlice,
    this.matchTextDirection = false,
    this.gaplessPlayback = false,
    this.isAntiAlias = false,
    this.filterQuality = FilterQuality.low,
    this.cacheHeight,
    this.cacheWidth,
    this.scale = 1,
    this.textDirection,
    this.size,
    this.allowDrawingOutsideViewBox = false,
    this.cache = true,
    this.assetPrefix = 'assets',
    this.headers,
    this.fadeDuration = const Duration(milliseconds: 400),
    this.enableZoom = false,
    this.minZoom = 1,
    this.maxZoom = 4,
    this.enableScaleAnimation = false,
    this.normalScale = 1.0,
    this.hoverScale = 1.05,
    this.borderRadius,
  });

  /// The image to show: an http URL, an asset path, a file path, a `File`, a
  /// `MyPickedFile`, a `Uint8List`, a base64 data URI or an [IconData].
  final Object? source;

  /// The shape and default fit of the image, defaults to
  /// [MyImageType.squircle].
  final MyImageType type;

  /// A widget shown while the image loads.
  ///
  /// Defaults to a small loading indicator.
  final Widget? loader;

  /// A widget shown when the image cannot be loaded.
  ///
  /// Defaults to an image icon.
  final Widget? error;

  /// The width of the image.
  final double? width;

  /// The height of the image.
  final double? height;

  /// The size of the icon when [source] is an [IconData].
  final double? size;

  /// How the image is fitted in its box, defaults depend on [type].
  final BoxFit? fit;

  /// The scale of the image, defaults to 1.
  final double scale;

  /// A builder that customizes how each frame of the image is shown.
  final ImageFrameBuilder? frameBuilder;

  /// A color blended into the image using [colorBlendMode].
  ///
  /// For an SVG or icon it tints the graphic.
  final Color? color;

  /// An animation that controls the opacity of the image.
  final Animation<double>? opacity;

  /// The quality used when scaling the image, defaults to
  /// [FilterQuality.low].
  final FilterQuality filterQuality;

  /// How [color] is blended with the image.
  final BlendMode? colorBlendMode;

  /// A color filter applied to an SVG image, taking precedence over [color].
  final ui.ColorFilter? colorFilter;

  /// How the image is aligned within its box, defaults to centered.
  final AlignmentGeometry alignment;

  /// How the image repeats when it does not fill its box.
  final ImageRepeat repeat;

  /// The center slice of the image for nine-patch stretching.
  final Rect? centerSlice;

  /// Whether the image is flipped in right-to-left text direction.
  final bool matchTextDirection;

  /// Whether the old image stays visible while a new one loads.
  final bool gaplessPlayback;

  /// The semantic label of the image for accessibility.
  ///
  /// Describe what the image shows (for example "Golden retriever puppy").
  /// It is also read while the image loads ("<label>, Loading…") and when it
  /// fails ("<label>, Something went wrong."). Leave it null and set
  /// [excludeFromSemantics] for decorative images.
  final String? semanticLabel;

  /// Whether the image is excluded from the semantics tree.
  ///
  /// Set it for decorative images, which screen readers then skip, including
  /// their loading and error placeholders.
  final bool excludeFromSemantics;

  /// Whether the image is painted with anti-aliasing, defaults to `false`.
  final bool isAntiAlias;

  /// The height in device pixels the image is decoded at.
  ///
  /// When neither [cacheWidth] nor [cacheHeight] is set, an image with a
  /// known [width] or [height] (including the 72 pixel defaults of [type]) is
  /// decoded at its shown size times the device pixel ratio, keeping its
  /// aspect ratio and never upscaling; see [MyImageProvider.cacheHeight].
  final int? cacheHeight;

  /// The width in device pixels the image is decoded at.
  ///
  /// See [cacheHeight].
  final int? cacheWidth;

  /// The text direction of an icon [source].
  final TextDirection? textDirection;

  /// Whether an SVG may draw outside its view box, defaults to `false`.
  final bool allowDrawingOutsideViewBox;

  /// Whether network images are cached on disk, defaults to `true`.
  final bool cache;

  /// The prefix that marks a source as an asset path, defaults to `assets`.
  final String assetPrefix;

  /// HTTP headers sent when loading a network image.
  final Map<String, String>? headers;

  /// The duration of the fade-in animation, defaults to 400 milliseconds.
  final Duration fadeDuration;

  /// Whether the image can be pinched and panned, defaults to `false`.
  final bool enableZoom;

  /// The smallest zoom factor when [enableZoom] is set, defaults to 1.
  final double minZoom;

  /// The largest zoom factor when [enableZoom] is set, defaults to 4.
  final double maxZoom;

  /// Whether the image scales up while hovered, defaults to `false`.
  final bool enableScaleAnimation;

  /// The scale of the image when not hovered, defaults to 1.
  final double normalScale;

  /// The scale of the image while hovered, defaults to 1.05.
  final double hoverScale;

  /// The corner radius used by [MyImageType.squircle].
  final BorderRadiusGeometry? borderRadius;

  Widget _wrap(BuildContext context, Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colorScheme.secondary,
        borderRadius: MyBorderRadius.medium,
      ),
      child: Center(child: child),
    );
  }

  /// Gives a loading or error placeholder the semantics of the image: the
  /// [semanticLabel] followed by [state], or nothing when the image is
  /// decorative.
  Widget _placeholderSemantics(String state, Widget child) {
    if (excludeFromSemantics) return ExcludeSemantics(child: child);
    final label = semanticLabel;
    return Semantics(
      image: true,
      label: label == null || label.isEmpty ? state : '$label, $state',
      excludeSemantics: true,
      child: child,
    );
  }

  Widget _loader(BuildContext context) {
    return _placeholderSemantics(
      MyTranslations.of(context).loading,
      loader ??
          _wrap(
            context,
            MyLoader(
              size: MyLoaderSize.extraSmall,
              options: MyLoaderOptions(strokeWidth: 2.5),
            ),
          ),
    );
  }

  Widget _error(BuildContext context) {
    return _placeholderSemantics(
      MyTranslations.of(context).error,
      error ??
          _wrap(
            context,
            Icon(LucideIcons.image, color: context.colorScheme.mutedForeground),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case MyImageType.clip:
        return _buildProvider(
          context,
          fitOverride: fit ?? BoxFit.none,
          widthOverride: width ?? 72,
          heightOverride: height ?? 72,
        );
      case MyImageType.fitHeight:
        return _buildProvider(context, fitOverride: fit ?? BoxFit.fitHeight);
      case MyImageType.stretch:
        return _buildProvider(
          context,
          fitOverride: fit ?? BoxFit.fill,
          widthOverride: width ?? 72,
          heightOverride: height ?? 72,
        );
      case MyImageType.square:
        return _buildProvider(
          context,
          fitOverride: fit ?? BoxFit.cover,
          widthOverride: width ?? 72,
          heightOverride: height ?? 72,
        );
      case MyImageType.squircle:
        return Container(
          height: height ?? 72,
          width: width ?? 72,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: borderRadius ?? MyBorderRadius.medium,
          ),
          child: _buildProvider(
            context,
            fitOverride: fit ?? BoxFit.cover,
            widthOverride: width ?? 72,
            heightOverride: height ?? 72,
          ),
        );
      case MyImageType.circle:
        return Container(
          height: height ?? 72,
          width: width ?? 72,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(shape: BoxShape.circle),
          child: _buildProvider(
            context,
            fitOverride: fit ?? BoxFit.cover,
            widthOverride: width ?? 72,
            heightOverride: height ?? 72,
          ),
        );
      case MyImageType.fitWidth:
        return _buildProvider(context, fitOverride: fit ?? BoxFit.fitWidth);
    }
  }

  Widget _buildProvider(
    BuildContext context, {
    BoxFit? fitOverride,
    double? widthOverride,
    double? heightOverride,
  }) {
    return MyImageProvider(
      source,
      height: heightOverride ?? height,
      width: widthOverride ?? width,
      fit: fitOverride ?? fit ?? BoxFit.none,
      color: color,
      frameBuilder: frameBuilder,
      loader: _loader(context),
      error: _error(context),
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      filterQuality: filterQuality,
      isAntiAlias: isAntiAlias,
      cacheHeight: cacheHeight,
      cacheWidth: cacheWidth,
      size: size,
      allowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
      assetPrefix: assetPrefix,
      cache: cache,
      colorFilter: colorFilter,
      enableZoom: enableZoom,
      minZoom: minZoom,
      maxZoom: maxZoom,
      enableScaleAnimation: enableScaleAnimation,
      fadeDuration: fadeDuration,
      headers: headers,
      hoverScale: hoverScale,
      normalScale: normalScale,
      scale: scale,
      textDirection: textDirection,
    );
  }
}
