// Internal: not exported from package:nexa_ui.
// ignore_for_file: public_member_api_docs

import 'dart:ui' as ui show Image;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

Future<ui.Image?> takeScreenShot(State state, {required double pixelRatio}) {
  final renderObject = state.context.findRenderObject();
  if (renderObject is RenderRepaintBoundary) {
    return renderObject.toImage(pixelRatio: pixelRatio);
  }
  return Future<ui.Image?>.value();
}
