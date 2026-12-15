import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A [Stack] that lets overflowing children receive pointer events.
class MyOverflowableStack extends Stack {
  /// Creates an [MyOverflowableStack].
  const MyOverflowableStack({
    super.key,
    super.alignment,
    super.textDirection,
    super.fit,
    super.clipBehavior = Clip.none,
    super.children,
  });

  @override
  RenderStack createRenderObject(BuildContext context) {
    return _RenderOverflowableStack(
      alignment: alignment,
      textDirection: textDirection ?? Directionality.of(context),
      fit: fit,
      clipBehavior: clipBehavior,
    );
  }
}

class _RenderOverflowableStack extends RenderStack {
  _RenderOverflowableStack({
    super.alignment,
    super.textDirection,
    super.fit,
    super.clipBehavior = Clip.none,
  });

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (hitTestChildren(result, position: position) || hitTestSelf(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
