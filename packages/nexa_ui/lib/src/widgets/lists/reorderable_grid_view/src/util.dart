// Internal: not exported from package:nexa_ui.
// ignore_for_file: public_member_api_docs

import 'dart:ui' as ui show Image;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';

Future<ui.Image?> takeScreenShot(State state) async {
  final renderObject = state.context.findRenderObject();
  if (renderObject is RenderRepaintBoundary) {
    final RenderRepaintBoundary renderRepaintBoundary = renderObject;
    final devicePixelRatio = MediaQuery.of(state.context).devicePixelRatio;
    return renderRepaintBoundary.toImage(pixelRatio: devicePixelRatio);
  }
  return null;
}
