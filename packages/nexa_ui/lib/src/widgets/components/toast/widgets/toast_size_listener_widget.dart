import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports the size of its child whenever it changes.
class ToastSizeListenerWidget extends SingleChildRenderObjectWidget {
  /// Creates a [ToastSizeListenerWidget] that calls [onSizeChanged] with the
  /// size of [child].
  const ToastSizeListenerWidget({
    required this.onSizeChanged,
    super.key,
    super.child,
  });

  /// Called with the new size of the child after it was laid out.
  final ValueChanged<Size> onSizeChanged;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderToastSizeListener(onSizeChanged);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderToastSizeListener renderObject,
  ) {
    renderObject.onSizeChanged = onSizeChanged;
  }
}

/// The render object of a [ToastSizeListenerWidget].
///
/// It calls [onSizeChanged] in the frame after its child changes size.
class RenderToastSizeListener extends RenderProxyBox {
  /// Creates a [RenderToastSizeListener] that reports to [onSizeChanged].
  RenderToastSizeListener(this.onSizeChanged);

  /// Called with the new size of the child after it was laid out.
  ValueChanged<Size> onSizeChanged;
  Size? _lastSize;

  @override
  void performLayout() {
    super.performLayout();

    final Size newSize = child?.size ?? Size.zero;
    if (_lastSize == newSize) return;

    _lastSize = newSize;
    WidgetsBinding.instance.addPostFrameCallback((_) => onSizeChanged(newSize));
  }
}
