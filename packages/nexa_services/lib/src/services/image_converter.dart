import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';

import '../utilities/_io_file_stub.dart'
    if (dart.library.io) '../utilities/_io_file.dart';

/// Conversions between images, bytes and Base64 strings.
abstract final class MyImageConverter {
  /// Returns [object] encoded as a Base64 string.
  ///
  /// [object] can be a [MyPickedFile], a `dart:io` `File`, a [Uint8List] or a
  /// `List<int>`. Throws an [ArgumentError] for any other type.
  static Future<String> toBase64String(Object object) async {
    switch (object) {
      case final MyPickedFile file:
        return base64Encode(await file.readAsBytes());
      case final List<int> bytes:
        return base64Encode(bytes);
      default:
        // A dart:io File (only on IO platforms).
        final path = ioFilePath(object);
        if (path == null) {
          throw ArgumentError.value(
            object,
            'object',
            'must be a MyPickedFile, a File, a Uint8List or a List<int>',
          );
        }
        return base64Encode(await MyPickedFile.fromPath(path).readAsBytes());
    }
  }

  /// Returns the bytes decoded from [base64String].
  ///
  /// Throws a [FormatException] if [base64String] is not valid Base64.
  static Uint8List fromBase64String(String base64String) =>
      base64Decode(base64String);

  /// Renders the SVG asset [assetName] to PNG bytes.
  ///
  /// The image is [size] logical pixels large, scaled by the device pixel ratio
  /// of the view of [context] (or the first platform view when it is null).
  /// [colorMapper] can recolor the SVG. Throws a [StateError] if no Flutter
  /// view can be found.
  static Future<Uint8List> getFromSvgAsset(
    String assetName, {
    Size size = const Size(48, 48),
    BuildContext? context,
    ColorMapper? colorMapper,
  }) async {
    final view = _getFlutterView(context: context);
    final devicePixelRatio = view.devicePixelRatio;
    final width = (size.width * devicePixelRatio).round();
    final height = (size.height * devicePixelRatio).round();

    final pictureInfo = await vg.loadPicture(
      SvgAssetLoader(assetName, colorMapper: colorMapper),
      null,
    );
    try {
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
      rasterPicture.dispose();

      try {
        return await _encodePng(image);
      } finally {
        image.dispose();
      }
    } finally {
      pictureInfo.picture.dispose();
    }
  }

  /// Renders [widget] to PNG bytes without showing it on screen.
  ///
  /// The widget is laid out within [logicalSize], shrink-wrapped to its
  /// intrinsic size, and rendered at the device pixel ratio of the view of
  /// [context] (or the first platform view). [delay] gives images and other
  /// asynchronous content time to load before the picture is taken.
  /// Everything created for the picture is disposed afterwards. Throws a
  /// [StateError] if no Flutter view can be found.
  ///
  /// See https://github.com/flutter/flutter/issues/40064.
  static Future<Uint8List> getFromWidget(
    Widget widget, {
    Duration delay = const Duration(milliseconds: 100),
    BuildContext? context,
    Size logicalSize = const Size(800, 600),
  }) async {
    final view = _getFlutterView(context: context);
    final devicePixelRatio = view.devicePixelRatio;
    final repaintBoundary = RenderRepaintBoundary();

    final renderView = RenderView(
      view: view,
      child: RenderPositionedBox(child: repaintBoundary),
      configuration: ViewConfiguration(
        physicalConstraints:
            BoxConstraints.tight(logicalSize) * devicePixelRatio,
        logicalConstraints: BoxConstraints.tight(logicalSize),
        devicePixelRatio: devicePixelRatio,
      ),
    );

    final pipelineOwner = PipelineOwner()..rootNode = renderView;
    renderView.prepareInitialFrame();

    final buildOwner = BuildOwner(focusManager: FocusManager());
    final rootElement = RenderObjectToWidgetAdapter<RenderBox>(
      container: repaintBoundary,
      child: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: IntrinsicHeight(child: IntrinsicWidth(child: widget)),
      ),
    ).attachToRenderTree(buildOwner);

    try {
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
      try {
        return await _encodePng(image);
      } finally {
        image.dispose();
      }
    } finally {
      // Take the temporary tree down so it releases the widget's resources.
      RenderObjectToWidgetAdapter<RenderBox>(container: repaintBoundary)
          .attachToRenderTree(buildOwner, rootElement);
      buildOwner.finalizeTree();
      pipelineOwner.rootNode = null;
      renderView.dispose();
      pipelineOwner.dispose();
    }
  }

  static Future<Uint8List> _encodePng(ui.Image image) async {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('Could not encode the image as PNG');
    return bytes.buffer.asUint8List();
  }

  static ui.FlutterView _getFlutterView({BuildContext? context}) {
    if (context != null) return View.of(context);
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) throw StateError('Could not find a Flutter view');
    return views.first;
  }
}
