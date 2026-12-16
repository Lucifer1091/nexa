import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Makes its [child] draggable around the screen with a pan gesture.
///
/// The dialog is first laid out invisibly to measure it, then centered when
/// [autoCenter] is `true`. [MyDialog.show] wraps its content in this widget
/// when `draggable` is set.
class MyDraggableDialog extends StatefulWidget {
  /// Creates a [MyDraggableDialog].
  const MyDraggableDialog({
    super.key,
    this.onDrag,
    this.child,
    this.autoCenter = true,
    this.enableDragAnimation = true,
    this.keepInBounds = true,
    this.dialogStart,
    this.dialogTop,
  });

  /// Called with the new start and top offset while the dialog is dragged.
  ///
  /// `x` is measured from the reading-start edge of the screen: the left in
  /// a left-to-right layout, the right in right-to-left.
  final void Function(double x, double y)? onDrag;

  /// The dialog content.
  ///
  /// A 100 by 100 empty box is shown when `null`.
  final Widget? child;

  /// Whether the dialog fades slightly while it is being dragged.
  final bool enableDragAnimation;

  /// Whether the dialog is centered on the screen initially.
  final bool autoCenter;

  /// Whether dragging is limited so the dialog stays within the screen.
  final bool keepInBounds;

  /// The initial offset from the reading-start edge of the screen (the left
  /// in a left-to-right layout, the right in right-to-left), used when it is
  /// not auto centered.
  ///
  /// Only applies together with [dialogTop].
  final double? dialogStart;

  /// The initial top offset, used when it is not auto centered.
  ///
  /// Only applies together with [dialogStart].
  final double? dialogTop;

  @override
  MyDraggableDialogState createState() => MyDraggableDialogState();
}

/// The state of a [MyDraggableDialog].
class MyDraggableDialogState extends State<MyDraggableDialog> {
  bool _dragging = false;
  double _xOffset = -1;
  double _yOffset = -1;
  Size _dialogSize = Size.zero;

  /// The key used to measure the size of the dialog content.
  final widgetKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(postFrameCallback);
  }

  /// Measures the dialog content after the first frame.
  void postFrameCallback(_) {
    final context = widgetKey.currentContext;
    if (context == null) return;

    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null && _dialogSize == Size.zero) {
      _dialogSize = renderBox.size;
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    // The horizontal offset is measured from the reading start.
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    if (_dialogSize != Size.zero && widget.autoCenter && _xOffset == -1) {
      _xOffset = (screenSize.width - _dialogSize.width) / 2;
      _yOffset = (screenSize.height - _dialogSize.height) / 2;
    } else {
      if (_xOffset == -1 &&
          widget.dialogStart != null &&
          widget.dialogTop != null) {
        _xOffset = widget.dialogStart!;
        _yOffset = widget.dialogTop!;
      }
    }

    return Opacity(
      opacity: (widget.autoCenter && _dialogSize == Size.zero) ? 0 : 1,
      child: Stack(
        children: [
          PositionedDirectional(
            start: _xOffset == -1 ? 0 : _xOffset,
            top: _yOffset == -1 ? 0 : _yOffset,
            child: GestureDetector(
              onPanStart: (_) {
                if (mounted) setState(() => _dragging = true);
              },
              onPanUpdate: (details) {
                if (!mounted) return;

                _xOffset += rtl ? -details.delta.dx : details.delta.dx;
                _yOffset += details.delta.dy;

                if (widget.keepInBounds && _dialogSize != Size.zero) {
                  final maxX = screenSize.width - _dialogSize.width;
                  final maxY = screenSize.height - _dialogSize.height;

                  // Only clamp if dialog fits within screen
                  if (maxX > 0) {
                    _xOffset = _xOffset.clamp(0.0, maxX);
                  } else {
                    // Dialog is wider than screen — stick to 0
                    _xOffset = 0.0;
                  }

                  if (maxY > 0) {
                    _yOffset = _yOffset.clamp(0.0, maxY);
                  } else {
                    // Dialog is taller than screen — stick to 0
                    _yOffset = 0.0;
                  }
                }

                widget.onDrag?.call(_xOffset, _yOffset);
                setState(() {});
              },
              onPanEnd: (_) {
                if (widget.keepInBounds && _dialogSize != Size.zero) {
                  final maxX = screenSize.width - _dialogSize.width;
                  final maxY = screenSize.height - _dialogSize.height;

                  // Only clamp if dialog fits within screen
                  if (maxX > 0) {
                    _xOffset = _xOffset.clamp(0.0, maxX);
                  } else {
                    // Dialog is wider than screen — stick to 0
                    _xOffset = 0.0;
                  }

                  if (maxY > 0) {
                    _yOffset = _yOffset.clamp(0.0, maxY);
                  } else {
                    // Dialog is taller than screen — stick to 0
                    _yOffset = 0.0;
                  }
                }

                if (mounted) setState(() => _dragging = false);
              },
              child: AnimatedOpacity(
                duration: Duration(milliseconds: _dragging ? 0 : 400),
                opacity: _dragging && widget.enableDragAnimation ? 0.8 : 1.0,
                child: LayoutBuilder(
                  key: widgetKey,
                  builder: (_, _) {
                    return widget.child ??
                        const SizedBox(height: 100, width: 100);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
