import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart'
    show SynchronousFuture, objectRuntimeType;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import '../../../themes/my_ui_layer.dart';
import '../../../utilities/_io_file_stub.dart'
    if (dart.library.io) '../../../utilities/_io_file.dart';
import '../../../utilities/my_platform.dart';
import '../../builders/hover_builder.dart';

/// The prefix of memory data
const String _base64UriPrefix = 'data:image/';

/// A widget to display all image types for all platforms.
///
/// It supports `JPEG`, `PNG`, `GIF`, `Animated GIF`, `WebP`, `Animated WebP`, `BMP`, and `WBMP` from [Image](https://api.flutter.dev/flutter/widgets/Image-class.html)
///
/// For `SVG`, it uses [flutter_svg](https://pub.dev/packages/flutter_svg)
///
/// It also supports caching image with [cached_network_image](https://pub.dev/packages/cached_network_image)
///
/// It can handle all providers without specifying network, assets or file, just use `imageUri`
///
/// It can work with Icons font & memory image as well
///
/// Example:
///
/// `Assets provider`: `MyImageProvider('assets/image.png')`
///
/// `File provider`: `MyImageProvider('/user/app/image.png')`
///
/// `Network provider`: `MyImageProvider('https://flutter.github.io/assets-for-api-docs/assets/widgets/owl.jpg')`
///
/// `Icon provider`: `MyImageProvider(Icons.add)`
///
/// `Memory provider`: `MyImageProvider('data:image/png;base64,<data>')` or
/// `MyImageProvider(bytes)` with a `Uint8List`
class MyImageProvider extends StatelessWidget {
  /// Creates an image widget that picks the right loader for [source].
  const MyImageProvider(
    this.source, {
    super.key,
    this.scale = 1.0,
    this.frameBuilder,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.width,
    this.height,
    this.color,
    this.colorBlendMode,
    this.fit = BoxFit.none,
    this.alignment = Alignment.center,
    this.repeat = ImageRepeat.noRepeat,
    this.centerSlice,
    this.matchTextDirection = false,
    this.gaplessPlayback = false,
    this.isAntiAlias = false,
    this.filterQuality = FilterQuality.low,
    this.cacheWidth,
    this.cacheHeight,
    this.allowDrawingOutsideViewBox = false,
    this.size,
    this.textDirection,
    this.loader,
    this.error,
    this.cache = true,
    this.assetPrefix = 'assets',
    this.colorFilter,
    this.headers,
    this.opacity,
    this.fadeDuration = const Duration(milliseconds: 400),
    this.enableZoom = false,
    this.minZoom = 1,
    this.maxZoom = 4,
    this.enableScaleAnimation = false,
    this.normalScale = 1.0,
    this.hoverScale = 1.05,
  });

  /// Represents the alignment of the image within its container.
  final AlignmentGeometry alignment;

  /// A boolean property that determines whether the image can be drawn outside its viewBox. Default is `false`.
  final bool allowDrawingOutsideViewBox;

  /// The height in device pixels the image is decoded at.
  ///
  /// When neither [cacheWidth] nor [cacheHeight] is set and [width] or
  /// [height] is, the image is decoded at its shown size: the logical size
  /// times the device pixel ratio (times [maxZoom] with [enableZoom] and the
  /// hover scale with [enableScaleAnimation]), keeping its aspect ratio and
  /// never upscaling. This is skipped for [BoxFit.none], a [repeat] other
  /// than [ImageRepeat.noRepeat] and a [centerSlice], whose painted size
  /// depends on the image's pixel size. Set [cacheWidth] or [cacheHeight] to
  /// pick the decode size yourself. For a cached network image the size is
  /// also used to resize the file stored on disk.
  final int? cacheHeight;

  /// The width in device pixels the image is decoded at.
  ///
  /// See [cacheHeight] for how the decode size is picked when neither is set.
  final int? cacheWidth;

  ///  An optional `Rect` property that defines the center slice of the image.
  final Rect? centerSlice;

  /// An optional `Color` property that sets the color of the image.
  final Color? color;

  /// An optional `BlendMode` property that defines how the image color should blend with the background.
  final BlendMode? colorBlendMode;

  /// A boolean property that determines whether the image is excluded from semantics. Default is `false`.
  final bool excludeFromSemantics;

  /// A `FilterQuality` property that sets the quality of image filtering.
  final FilterQuality filterQuality;

  /// An optional `BoxFit` property that defines how the image should fit within its container.
  final BoxFit fit;

  /// An optional `ImageFrameBuilder` property that defines the frame builder for the image.
  final ImageFrameBuilder? frameBuilder;

  /// A boolean property that determines whether the image should have gapless playback. Default is `false`.
  final bool gaplessPlayback;

  /// An optional double property that sets the height of the image.
  final double? height;

  /// An optional `Widget` property that defines the placeholder widget displayed while the image is loading.
  final Widget? loader;

  /// An optional `Widget` property that defines the error placeholder widget displayed when the image fails to load.
  final Widget? error;

  /// Whether network images are cached on disk, defaults to `true`.
  ///
  /// When true they are loaded with [CachedNetworkImageProvider] and fade in
  /// over [loader] for [fadeDuration], otherwise with [NetworkImage] (and
  /// [loader] is shown while loading, without a fade). Every other option
  /// applies to both.
  final bool cache;

  /// An optional `ui.ColorFilter` property that sets the color filter of the image.
  final ui.ColorFilter? colorFilter;

  /// The image to show.
  ///
  /// It can be an http url, an asset path (starting with [assetPrefix]), a
  /// local file path, a `File`, a `MyPickedFile`, a `Uint8List`, a base64
  /// data URI or an [IconData].
  final Object? source;

  /// A boolean property that determines whether the image should be anti-aliased.
  /// Default is `false`.
  final bool isAntiAlias;

  /// Indicates whether the image should match the text direction or not.
  final bool matchTextDirection;

  /// Determines how the image should be repeated.
  final ImageRepeat repeat;

  /// The scale to apply to the image.
  final double scale;

  /// The semantic label for the image, used for accessibility.
  final String? semanticLabel;

  /// The width of the image.
  final double? width;

  /// The size of the icon, if the resource is an icon.
  final double? size;

  /// The text direction for the icon, if the resource is an icon.
  final TextDirection? textDirection;

  /// The prefix used for asset images.
  final String assetPrefix;

  /// An animation that controls the opacity of the image.
  final Animation<double>? opacity;

  /// HTTP headers for network image authentication
  final Map<String, String>? headers;

  /// Duration of the fade-in animation for the image.
  final Duration fadeDuration;

  /// Whether zoom functionality is enabled for the image.
  final bool enableZoom;

  /// The smallest zoom factor when [enableZoom] is set, default 1.
  final double minZoom;

  /// The largest zoom factor when [enableZoom] is set, default 4.
  final double maxZoom;

  /// Whether scale animation is enabled for the image on hover.
  final bool enableScaleAnimation;

  /// The scale of the image when not hovered, default 1.0.
  final double normalScale;

  /// The scale of the image while hovered, default 1.05.
  final double hoverScale;

  /// Checks if the image is a network image.
  bool get _isNetwork => imageUri.startsWith('http');

  /// Checks if the image is an asset image.
  bool get _isAsset => imageUri.startsWith(assetPrefix);

  /// Checks if the image is an SVG: a path or URL ending in `.svg` (in any
  /// case, ignoring a URL's query and fragment) or an `image/svg+xml` data URI.
  bool get _isSvg => _isSvgUri(imageUri);

  /// Checks if the image is a base64 memory image.
  bool get _isBase64 => imageUri.startsWith(_base64UriPrefix);

  /// The URI string of the image.
  String get imageUri => source.toString();

  /// The icon data, if the resource is an icon.
  IconData? get icon => source is IconData ? source as IconData? : null;

  /// Create svg image widget.
  ///
  /// For web (without skia enable), it uses [Image](https://api.flutter.dev/flutter/widgets/Image-class.html)
  ///
  /// Otherwise it uses [flutter_svg](https://pub.dev/packages/flutter_svg)
  Widget _createSvgImage() {
    if (_isAsset) {
      return SvgPicture.asset(
        imageUri,
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        semanticsLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        matchTextDirection: matchTextDirection,
        allowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
        placeholderBuilder: loader != null ? (_) => loader! : null,
        errorBuilder: error != null ? (_, _, _) => error! : null,
        colorFilter: _getColorFilter(colorFilter, color, colorBlendMode),
      );
    }

    if (_isNetwork) {
      return SvgPicture.network(
        imageUri,
        fit: fit,
        width: width,
        height: height,
        headers: headers,
        alignment: alignment,
        semanticsLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        matchTextDirection: matchTextDirection,
        allowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
        placeholderBuilder: loader != null ? (_) => loader! : null,
        errorBuilder: error != null ? (_, _, _) => error! : null,
        colorFilter: _getColorFilter(colorFilter, color, colorBlendMode),
      );
    }

    if (_isBase64) {
      // A `data:image/svg+xml` URI, decoded lazily by a loader keyed by the
      // URI, so rebuilds reuse the cached picture.
      return SvgPicture(
        _SvgDataUriLoader(imageUri),
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        semanticsLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        matchTextDirection: matchTextDirection,
        allowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
        placeholderBuilder: loader != null ? (_) => loader! : null,
        colorFilter: _getColorFilter(colorFilter, color, colorBlendMode),
        errorBuilder: error != null ? (_, _, _) => error! : null,
      );
    }

    // Neither an asset nor a URL: a local file path ending in .svg. Read it
    // through MyPickedFile, which works on IO and the web (`SvgPicture.file`
    // takes flutter_svg's own File type, which doesn't compile for the web).
    return SvgPicture(
      _SvgPathLoader(imageUri),
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      matchTextDirection: matchTextDirection,
      allowDrawingOutsideViewBox: allowDrawingOutsideViewBox,
      placeholderBuilder: loader != null ? (_) => loader! : null,
      colorFilter: _getColorFilter(colorFilter, color, colorBlendMode),
      errorBuilder: error != null ? (_, _, _) => error! : null,
    );
  }

  /// Create any image type except svg
  Widget? _createOtherImage(BuildContext context) {
    final error = (this.error != null ? (_, _, _) => this.error! : null);

    if (_isAsset) {
      return Image(
        image: _decodeSized(context, ExactAssetImage(imageUri, scale: scale)),
        fit: fit,
        filterQuality: filterQuality,
        color: color,
        width: width,
        height: height,
        alignment: alignment,
        colorBlendMode: colorBlendMode,
        isAntiAlias: isAntiAlias,
        repeat: repeat,
        centerSlice: centerSlice,
        semanticLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        matchTextDirection: matchTextDirection,
        gaplessPlayback: gaplessPlayback,
        errorBuilder: error,
        frameBuilder: frameBuilder,
        opacity: opacity,
      );
    }

    final bool isNetwork = _isNetwork || (MyPlatform.isWeb && source is String);
    // On the web a non-network path (a blob URL) is loaded as a URL.
    final String url = imageUri;

    if (isNetwork) {
      if (!cache) {
        return Image(
          image: _decodeSized(
            context,
            NetworkImage(url, scale: scale, headers: headers),
          ),
          fit: fit,
          color: color,
          width: width,
          height: height,
          alignment: alignment,
          filterQuality: filterQuality,
          colorBlendMode: colorBlendMode,
          isAntiAlias: isAntiAlias,
          repeat: repeat,
          centerSlice: centerSlice,
          semanticLabel: semanticLabel,
          excludeFromSemantics: excludeFromSemantics,
          matchTextDirection: matchTextDirection,
          gaplessPlayback: gaplessPlayback,
          frameBuilder: frameBuilder,
          loadingBuilder: loader != null
              ? (_, child, progress) => progress == null ? child : loader!
              : null,
          errorBuilder: error,
          opacity: opacity,
        );
      }

      // Cached on disk by CachedNetworkImageProvider. A plain Image (rather
      // than the CachedNetworkImage widget) is used so every option of this
      // widget applies (semantics, opacity, repeat, centerSlice, isAntiAlias,
      // gaplessPlayback, frameBuilder) and so the decode size keeps the
      // image's aspect ratio (CachedNetworkImage.memCacheWidth/Height resize
      // to exactly that size when both are given).
      return Image(
        image: _decodeSized(
          context,
          CachedNetworkImageProvider(
            url,
            scale: scale,
            headers: headers,
            cacheKey: url,
            maxWidth: cacheWidth,
            maxHeight: cacheHeight,
          ),
        ),
        fit: fit,
        color: color,
        width: width,
        height: height,
        alignment: alignment,
        filterQuality: filterQuality,
        colorBlendMode: colorBlendMode,
        isAntiAlias: isAntiAlias,
        repeat: repeat,
        centerSlice: centerSlice,
        semanticLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        matchTextDirection: matchTextDirection,
        gaplessPlayback: gaplessPlayback,
        frameBuilder: _fadeInFrameBuilder,
        errorBuilder: error,
        opacity: opacity,
      );
    }

    // A local file: a MyPickedFile, a `dart:io` File or a file path. Read it
    // through the MyPickedFile API, so files created with
    // MyPickedFile.fromData (no real path) work too, and so this library
    // doesn't need `dart:io` (which would drop web support).
    final ImageProvider? fileImage = switch (source) {
      final MyPickedFile picked => _PickedFileImage(picked, scale: scale),
      final String path => _PickedFileImage.fromPath(path, scale: scale),
      final Object other => switch (ioFilePath(other)) {
        final String path => _PickedFileImage.fromPath(path, scale: scale),
        null => null,
      },
      null => null,
    };
    if (fileImage == null) return null;

    return Image(
      image: _decodeSized(context, fileImage),
      fit: fit,
      color: color,
      width: width,
      height: height,
      alignment: alignment,
      filterQuality: filterQuality,
      colorBlendMode: colorBlendMode,
      isAntiAlias: isAntiAlias,
      repeat: repeat,
      centerSlice: centerSlice,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      frameBuilder: frameBuilder,
      errorBuilder: error,
      opacity: opacity,
    );
  }

  ///
  /// Create image from icon data
  ///
  Widget _createIconImage() {
    return Icon(
      icon,
      size: size,
      color: color,
      textDirection: textDirection,
      blendMode: colorBlendMode,
      semanticLabel: excludeFromSemantics ? null : semanticLabel,
    );
  }

  /// Create image from base64 data
  Widget _createBase64Image(BuildContext context) {
    final error = (this.error != null ? (_, _, _) => this.error! : null);

    // The provider is keyed by the data URI and decodes it lazily, so a
    // rebuild hits the image cache instead of decoding a new byte array.
    return Image(
      image: _decodeSized(context, _Base64Image(imageUri, scale: scale)),
      fit: fit,
      color: color,
      width: width,
      height: height,
      alignment: alignment,
      filterQuality: filterQuality,
      colorBlendMode: colorBlendMode,
      isAntiAlias: isAntiAlias,
      repeat: repeat,
      centerSlice: centerSlice,
      frameBuilder: frameBuilder,
      errorBuilder: error,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      opacity: opacity,
    );
  }

  /// Create image from memory image
  Widget _createMemoryImage(BuildContext context) {
    final error = (this.error != null ? (_, _, _) => this.error! : null);

    final Uint8List bytes = source! as Uint8List;

    return Image(
      image: _decodeSized(context, MemoryImage(bytes, scale: scale)),
      fit: fit,
      color: color,
      width: width,
      height: height,
      alignment: alignment,
      filterQuality: filterQuality,
      colorBlendMode: colorBlendMode,
      isAntiAlias: isAntiAlias,
      repeat: repeat,
      centerSlice: centerSlice,
      frameBuilder: frameBuilder,
      errorBuilder: error,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      opacity: opacity,
    );
  }

  /// Wraps [provider] so the image is decoded at the size it is shown at.
  ///
  /// An explicit [cacheWidth] or [cacheHeight] wins and is used as given.
  /// Otherwise, when [width] or [height] is known, the image is decoded at
  /// that logical size times the device pixel ratio (and times the largest
  /// zoom or hover scale), keeping its aspect ratio and never upscaling.
  ImageProvider _decodeSized(BuildContext context, ImageProvider provider) {
    if (cacheWidth != null || cacheHeight != null) {
      return ResizeImage.resizeIfNeeded(cacheWidth, cacheHeight, provider);
    }
    // With these the painted size depends on the image's pixel size.
    if (fit == BoxFit.none ||
        repeat != ImageRepeat.noRepeat ||
        centerSlice != null) {
      return provider;
    }
    double factor = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    if (enableZoom) factor *= math.max(1, maxZoom);
    if (enableScaleAnimation) {
      factor *= math.max(1, math.max(normalScale, hoverScale));
    }
    // An unbounded zoom (maxZoom: double.infinity) has no finite decode size.
    int? toPixels(double? logical) {
      if (logical == null || !logical.isFinite || logical <= 0) return null;
      final pixels = logical * factor;
      return pixels.isFinite ? pixels.ceil() : null;
    }

    final int? targetWidth = toPixels(width);
    final int? targetHeight = toPixels(height);
    if (targetWidth == null && targetHeight == null) return provider;
    return _DecodeSizedImage(
      provider,
      width: targetWidth,
      height: targetHeight,
    );
  }

  /// Fades a cached network image in over the [loader], like
  /// `CachedNetworkImage` does, after applying [frameBuilder].
  Widget _fadeInFrameBuilder(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    final Widget image =
        frameBuilder?.call(context, child, frame, wasSynchronouslyLoaded) ??
        child;
    if (wasSynchronouslyLoaded) return image;
    if (frame == null) return loader ?? image;
    return Stack(
      fit: StackFit.passthrough,
      alignment: Alignment.center,
      children: [
        _FadeIn(duration: fadeDuration, child: image),
        if (loader != null)
          IgnorePointer(
            child: _FadeIn(
              duration: const Duration(milliseconds: 300),
              reverse: true,
              child: loader!,
            ),
          ),
      ],
    );
  }

  ///
  /// Get color filter for svg base on `color` and `colorBlendMode`
  ///
  ui.ColorFilter? _getColorFilter(
    ui.ColorFilter? filter,
    ui.Color? color,
    ui.BlendMode? colorBlendMode,
  ) {
    if (filter != null) return filter;

    if (color != null) {
      return ui.ColorFilter.mode(color, colorBlendMode ?? ui.BlendMode.srcIn);
    }

    return null;
  }

  /// Build widget
  @override
  Widget build(BuildContext context) {
    Widget? image;
    if (source is String) {
      if (_isSvg) {
        image = _createSvgImage();
      } else if (_isBase64) {
        image = _createBase64Image(context);
      } else {
        image = _createOtherImage(context);
      }
    } else if (source is MyPickedFile || ioFilePath(source) != null) {
      image = _createOtherImage(context);
    } else if (source is IconData) {
      image = _createIconImage();
    } else if (source is Uint8List) {
      image = _createMemoryImage(context);
    }

    if (image == null) {
      return error ?? const SizedBox.shrink();
    }

    // Builds the image content with optional zoom functionality.
    Widget imageContent = AnimatedSwitcher(
      duration: fadeDuration,
      child: image,
    );

    if (enableScaleAnimation) {
      imageContent = MyHoverBuilder(
        builder: (context, hover) {
          return AnimatedScale(
            duration: kDefaultDuration,
            scale: hover ? hoverScale : normalScale,
            child: image,
          );
        },
      );
    }

    // Wraps the image content with InteractiveViewer if zoom is enabled.
    if (enableZoom) {
      imageContent = InteractiveViewer(
        minScale: minZoom,
        maxScale: maxZoom,
        child: imageContent,
      );
    }

    return imageContent;
  }

  /// Precache the image.
  ///
  /// Warms the same cache the widget reads from: network images go through
  /// [CachedNetworkImageProvider] when [cache] is true (the widget default)
  /// and through [NetworkImage] otherwise, both with [headers].
  static Future<void> precache(
    BuildContext context,
    String imageUri, {
    String assetPrefix = 'assets',
    Map<String, String>? headers,
    bool cache = true,
  }) async {
    final bool isNetwork = imageUri.startsWith('http');
    final bool isAsset = imageUri.startsWith(assetPrefix);
    final bool isDataUri = imageUri.startsWith(_base64UriPrefix);

    if (_isSvgUri(imageUri)) {
      final SvgLoader<Object?>? loader = isDataUri
          ? _SvgDataUriLoader(imageUri)
          : isAsset
          ? SvgAssetLoader(imageUri)
          : isNetwork
          ? SvgNetworkLoader(imageUri, headers: headers)
          : null;
      if (loader != null) {
        await svg.cache.putIfAbsent(
          loader.cacheKey(null),
          () => loader.loadBytes(null),
        );
      }
    } else if (isDataUri) {
      await precacheImage(_Base64Image(imageUri), context);
    } else if (isAsset) {
      await precacheImage(AssetImage(imageUri), context);
    } else if (isNetwork) {
      await precacheImage(
        cache
            ? CachedNetworkImageProvider(
                imageUri,
                headers: headers,
                cacheKey: imageUri,
              )
            : NetworkImage(imageUri, headers: headers),
        context,
      );
    }
  }
}

/// Whether [uri] points at an SVG image.
///
/// A `data:` URI is an SVG when its MIME type is `image/svg+xml`; any other
/// string when its path ends in `.svg` (case-insensitive). The query and
/// fragment of a network URL are ignored.
bool _isSvgUri(String uri) {
  if (uri.startsWith(_base64UriPrefix)) {
    final int comma = uri.indexOf(',');
    final String header = uri.substring(5, comma < 0 ? uri.length : comma);
    return header.split(';').first.trim().toLowerCase() == 'image/svg+xml';
  }
  String path = uri;
  if (uri.startsWith('http')) {
    path = Uri.tryParse(uri)?.path ?? uri.split(RegExp('[?#]')).first;
  }
  return path.toLowerCase().endsWith('.svg');
}

/// Helpers to turn image bytes into a base64 data URI.
extension $Uint8List on Uint8List {
  /// This byte array as a base64 `data:` URI.
  ///
  /// The MIME type is detected from the bytes and is `image/unknown` when
  /// the format is not recognized.
  String get base64Image {
    final base64String = base64Encode(this);
    final format = _detectFormat(this);
    return 'data:$format;base64,$base64String';
  }
}

/// Helpers to read a base64 image string.
extension $String on String {
  /// The bytes of this base64 string.
  ///
  /// A `data:...,` prefix is ignored if present.
  Uint8List get base64Bytes {
    String normalizedString = this;
    if (normalizedString.contains(',')) {
      normalizedString = normalizedString.split(',')[1];
    }
    return base64Decode(normalizedString);
  }
}

/// Detect the MIME type of an image from its bytes.
///
/// Supports the following formats:
///
/// * JPEG
/// * PNG
/// * GIF
/// * WebP
/// * BMP
/// * TIFF (Intel and Motorola)
/// * ICO
///
/// If the format is not recognized, returns 'image/unknown'.
String _detectFormat(Uint8List bytes) {
  if (bytes.length < 12) {
    return 'image/unknown';
  }

  // Check for JPEG
  if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
    return 'image/jpeg';
  }

  // Check for PNG
  if (bytes[0] == 0x89 &&
      bytes[1] == 0x50 && // P
      bytes[2] == 0x4E && // N
      bytes[3] == 0x47 && // G
      bytes[4] == 0x0D && // CR
      bytes[5] == 0x0A && // LF
      bytes[6] == 0x1A && // EOF
      bytes[7] == 0x0A) {
    // LF
    return 'image/png';
  }

  // Check for GIF
  if (bytes[0] == 0x47 && // G
      bytes[1] == 0x49 && // I
      bytes[2] == 0x46 && // F
      bytes[3] == 0x38 && // 8
      (bytes[4] == 0x37 || bytes[4] == 0x39) && // 7 or 9
      bytes[5] == 0x61) {
    return 'image/gif';
  }

  // Check for WebP
  if (bytes.length > 12 &&
      bytes[8] == 0x57 && // W
      bytes[9] == 0x45 && // E
      bytes[10] == 0x42 && // B
      bytes[11] == 0x50) {
    // P
    return 'image/webp';
  }

  // Check for BMP
  if (bytes[0] == 0x42 && bytes[1] == 0x4D) {
    // BM
    return 'image/bmp';
  }

  // Check for TIFF (Intel)
  if (bytes[0] == 0x49 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x2A &&
      bytes[3] == 0x00) {
    return 'image/tiff';
  }

  // Check for TIFF (Motorola)
  if (bytes[0] == 0x4D &&
      bytes[1] == 0x4D &&
      bytes[2] == 0x00 &&
      bytes[3] == 0x2A) {
    return 'image/tiff';
  }

  // Check for ICO
  if (bytes[0] == 0x00 &&
      bytes[1] == 0x00 &&
      bytes[2] == 0x01 &&
      bytes[3] == 0x00) {
    return 'image/x-icon';
  }

  return 'image/unknown';
}

/// Loads an SVG from a local file path (a blob/object URL on the web).
@immutable
final class _SvgPathLoader extends SvgLoader<String> {
  const _SvgPathLoader(this.path);

  final String path;

  @override
  Future<String?> prepareMessage(BuildContext? context) =>
      MyPickedFile.fromPath(path).readAsString();

  @override
  String provideSvg(String? message) => message ?? '';

  @override
  int get hashCode => Object.hash(_SvgPathLoader, path);

  @override
  bool operator ==(Object other) =>
      other is _SvgPathLoader && other.path == path;
}

/// Loads an SVG from a `data:image/svg+xml` URI (base64 or percent-encoded).
///
/// Keyed by the URI, so rebuilding with the same source reuses the cached
/// picture.
@immutable
final class _SvgDataUriLoader extends SvgLoader<String> {
  const _SvgDataUriLoader(this.uri);

  final String uri;

  @override
  Future<String?> prepareMessage(BuildContext? context) async =>
      UriData.parse(uri).contentAsString(encoding: utf8);

  @override
  String provideSvg(String? message) => message ?? '';

  @override
  int get hashCode => Object.hash(_SvgDataUriLoader, uri);

  @override
  bool operator ==(Object other) =>
      other is _SvgDataUriLoader && other.uri == uri;
}

/// Decodes a base64 `data:image/...` URI.
///
/// Keyed by the URI string rather than the decoded bytes ([MemoryImage]
/// compares bytes by identity), so rebuilds hit the image cache, and the
/// base64 is only decoded when the image is actually loaded.
@immutable
final class _Base64Image extends ImageProvider<_Base64Image> {
  const _Base64Image(this.uri, {this.scale = 1.0});

  final String uri;
  final double scale;

  @override
  Future<_Base64Image> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_Base64Image>(this);

  @override
  ImageStreamCompleter loadImage(
    _Base64Image key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, decode),
      scale: key.scale,
      debugLabel: 'data URI (${key.uri.length} chars)',
    );
  }

  Future<ui.Codec> _loadAsync(
    _Base64Image key,
    ImageDecoderCallback decode,
  ) async {
    final Uint8List bytes = key.uri.base64Bytes;
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is _Base64Image && other.uri == uri && other.scale == scale;

  @override
  int get hashCode => Object.hash(uri, scale);
}

/// Decodes the bytes of a [MyPickedFile], read with [MyPickedFile.readAsBytes].
///
/// A provider made with [_PickedFileImage.fromPath] is keyed by its path (like
/// [FileImage]), so rebuilding with the same path reuses the cached image; one
/// made from a [MyPickedFile] object is keyed by that object.
@immutable
final class _PickedFileImage extends ImageProvider<_PickedFileImage> {
  const _PickedFileImage(this.file, {this.scale = 1.0}) : _path = null;

  _PickedFileImage.fromPath(String path, {this.scale = 1.0})
    : file = MyPickedFile.fromPath(path),
      _path = path;

  final MyPickedFile file;
  final double scale;

  // The path this provider was created from, which keys it; null when it was
  // created from a MyPickedFile object.
  final String? _path;

  @override
  Future<_PickedFileImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_PickedFileImage>(this);

  @override
  ImageStreamCompleter loadImage(
    _PickedFileImage key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, decode),
      scale: key.scale,
      debugLabel: key.file.name,
      informationCollector: () => <DiagnosticsNode>[
        ErrorDescription('File: ${key.file.name} (${key.file.path})'),
      ],
    );
  }

  Future<ui.Codec> _loadAsync(
    _PickedFileImage key,
    ImageDecoderCallback decode,
  ) async {
    final bytes = await key.file.readAsBytes();
    if (bytes.isEmpty) {
      // The file is empty and cannot be loaded as an image.
      PaintingBinding.instance.imageCache.evict(key);
      throw StateError('${key.file.name} is empty and cannot be loaded.');
    }
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is _PickedFileImage &&
      (_path != null
          ? other._path == _path
          : other._path == null && identical(other.file, file)) &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(_path ?? identityHashCode(file), scale);
}

/// Fades [child] in (or out when [reverse]) once, when first built.
class _FadeIn extends StatefulWidget {
  const _FadeIn({
    required this.duration,
    required this.child,
    this.reverse = false,
  });

  final Duration duration;
  final bool reverse;
  final Widget child;

  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _opacity =
      CurvedAnimation(
        parent: _controller,
        curve: widget.reverse ? Curves.easeOut : Curves.easeIn,
      ).drive(
        Tween<double>(
          begin: widget.reverse ? 1 : 0,
          end: widget.reverse ? 0 : 1,
        ),
      );

  @override
  void initState() {
    super.initState();
    unawaited(_controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}

/// Decodes [imageProvider] no larger than needed to cover [width] x [height]
/// device pixels.
///
/// Unlike [ResizeImage] with both sizes set, the image keeps its aspect ratio:
/// it is scaled by the factor that makes it cover the target box (the box a
/// `BoxFit.cover` image fills), and it is never scaled up.
@immutable
final class _DecodeSizedImage extends ImageProvider<_DecodeSizedKey> {
  const _DecodeSizedImage(this.imageProvider, {this.width, this.height})
    : assert(width != null || height != null);

  final ImageProvider imageProvider;

  /// The target width in device pixels.
  final int? width;

  /// The target height in device pixels.
  final int? height;

  /// The size [intrinsicWidth] x [intrinsicHeight] is decoded at.
  ui.TargetImageSize _targetSize(int intrinsicWidth, int intrinsicHeight) {
    if (intrinsicWidth <= 0 || intrinsicHeight <= 0) {
      return const ui.TargetImageSize();
    }
    final double scale = math.max(
      width != null ? width! / intrinsicWidth : 0,
      height != null ? height! / intrinsicHeight : 0,
    );
    if (scale >= 1) return const ui.TargetImageSize();
    return ui.TargetImageSize(
      width: math.max(1, (intrinsicWidth * scale).ceil()),
      height: math.max(1, (intrinsicHeight * scale).ceil()),
    );
  }

  @override
  Future<_DecodeSizedKey> obtainKey(ImageConfiguration configuration) {
    Completer<_DecodeSizedKey>? completer;
    SynchronousFuture<_DecodeSizedKey>? result;
    unawaited(
      imageProvider
          .obtainKey(configuration)
          .then(
            (Object key) {
              final sized = _DecodeSizedKey(key, width, height);
              if (completer == null) {
                // obtainKey completed synchronously.
                result = SynchronousFuture<_DecodeSizedKey>(sized);
              } else {
                completer.complete(sized);
              }
            },
            onError: (Object error, StackTrace stack) {
              completer?.completeError(error, stack);
            },
          ),
    );
    if (result != null) return result!;
    completer = Completer<_DecodeSizedKey>();
    return completer.future;
  }

  @override
  ImageStreamCompleter loadImage(
    _DecodeSizedKey key,
    ImageDecoderCallback decode,
  ) {
    Future<ui.Codec> decodeSized(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) {
      return decode(buffer, getTargetSize: getTargetSize ?? _targetSize);
    }

    final ImageStreamCompleter completer = imageProvider.loadImage(
      key.providerKey,
      decodeSized,
    );
    completer.addEphemeralErrorListener((Object _, StackTrace? _) {
      // Let the cache track the key before evicting it, like ResizeImage.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
    });
    return completer;
  }

  @override
  bool operator ==(Object other) =>
      other is _DecodeSizedImage &&
      other.imageProvider == imageProvider &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(imageProvider, width, height);

  @override
  String toString() =>
      '${objectRuntimeType(this, '_DecodeSizedImage')}'
      '($imageProvider, ${width}x$height)';
}

/// The cache key of a [_DecodeSizedImage].
@immutable
final class _DecodeSizedKey {
  const _DecodeSizedKey(this.providerKey, this.width, this.height);

  final Object providerKey;
  final int? width;
  final int? height;

  @override
  bool operator ==(Object other) =>
      other is _DecodeSizedKey &&
      other.providerKey == providerKey &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(_DecodeSizedKey, providerKey, width, height);
}
