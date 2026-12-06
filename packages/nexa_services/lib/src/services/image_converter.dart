import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import '../utilities/_io_file_stub.dart'
    if (dart.library.io) '../utilities/_io_file.dart';

/// Conversions between images, bytes and Base64 strings.
class ImageConverter {
  ImageConverter._();

  /// Returns [object] encoded as a Base64 string.
  ///
  /// [object] can be a [MyPickedFile], a `dart:io` `File`, a [Uint8List] or a
  /// `List<int>`. Any other type yields an empty string.
  static Future<String> toBase64String(Object object) async {
    switch (object) {
      case final MyPickedFile file:
        return base64Encode(await file.readAsBytes());
      case final Uint8List bytes:
        return base64Encode(bytes);
      case final List<int> bytes:
        return base64Encode(bytes);
      default:
        // A dart:io File (only on IO platforms).
        final path = ioFilePath(object);
        if (path == null) return '';
        return base64Encode(await MyPickedFile.fromPath(path).readAsBytes());
    }
  }

  /// Returns the bytes decoded from [base64String].
  static Uint8List fromBase64String(String base64String) {
    return base64Decode(base64String);
  }

  /// Renders the SVG asset [assetName] to PNG bytes.
  ///
  /// The image is [size] logical pixels large, scaled by the device pixel ratio
  /// of the view of [context] (or the first platform view when it is null).
  /// [colorMapper] can recolor the SVG. Throws if no Flutter view can be found.
  static Future<Uint8List> getFromSvgAsset(
    String assetName, {
    Size size = const Size(48, 48),
    BuildContext? context,
    ColorMapper? colorMapper,
  }) async {
    final pictureInfo = await vg.loadPicture(
      SvgAssetLoader(assetName, colorMapper: colorMapper),
      null,
    );

    // ignore: use_build_context_synchronously
    final view = _getFlutterView(context: context);
    if (view == null) throw Exception('Could not find flutter view');

    final devicePixelRatio = view.devicePixelRatio;
    final width = (size.width * devicePixelRatio).toInt();
    final height = (size.height * devicePixelRatio).toInt();

    final scaleFactor = min(
      width / pictureInfo.size.width,
      height / pictureInfo.size.height,
    );

    final recorder = ui.PictureRecorder();

    Canvas(recorder)
      ..scale(scaleFactor)
      ..drawPicture(pictureInfo.picture);

    final rasterPicture = recorder.endRecording();

    final image = rasterPicture.toImageSync(width, height);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;

    return bytes.buffer.asUint8List();
  }

  /// Creates an image from the given [widget] by
  /// 1. Spinning up an element and render tree;
  /// 2. Waiting for the given [delay];
  /// 3. Creating an image via a [RepaintBoundary].
  /// https://github.com/flutter/flutter/issues/40064
  static Future<Uint8List> getFromWidget(
    Widget widget, {
    Duration delay = const Duration(milliseconds: 100),
    BuildContext? context,
    Size logicalSize = const Size(800, 600),
  }) async {
    final view = _getFlutterView(context: context);
    if (view == null) throw Exception('Could not find flutter view');

    final devicePixelRatio = view.devicePixelRatio;
    final repaintBoundary = RenderRepaintBoundary();

    final renderView = RenderView(
      view: view,
      child: RenderPositionedBox(child: repaintBoundary),
      configuration: ViewConfiguration(
        physicalConstraints:
            BoxConstraints.tight(logicalSize) * view.devicePixelRatio,
        logicalConstraints: BoxConstraints.tight(logicalSize),
        devicePixelRatio: view.devicePixelRatio,
      ),
    );

    final pipelineOwner = PipelineOwner()..rootNode = renderView;
    renderView.prepareInitialFrame();

    final buildOwner = BuildOwner(focusManager: FocusManager());

    final rootElement = RenderObjectToWidgetAdapter(
      container: repaintBoundary,
      child: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: IntrinsicHeight(child: IntrinsicWidth(child: widget)),
      ),
    ).attachToRenderTree(buildOwner);

    buildOwner.buildScope(rootElement);

    if (delay > Duration.zero) await Future<void>.delayed(delay);

    buildOwner
      ..buildScope(rootElement)
      ..finalizeTree();
    pipelineOwner
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();

    final image = await repaintBoundary.toImage(pixelRatio: devicePixelRatio);

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static ui.FlutterView? _getFlutterView({BuildContext? context}) {
    if (context != null) {
      return View.of(context);
    }

    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isNotEmpty) {
      return WidgetsBinding.instance.platformDispatcher.views.first;
    }
    return null;
  }

  /// Whether the app runs on iOS or macOS (per [defaultTargetPlatform], so
  /// `debugDefaultTargetPlatformOverride` applies), always `false` on the web.
  static bool get isCupertino {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }
}
