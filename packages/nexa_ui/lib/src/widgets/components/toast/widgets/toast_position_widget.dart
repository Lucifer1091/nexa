import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Positions a toast on the screen at an alignment, inside the safe area.
///
/// Bottom-aligned toasts are also lifted above the on-screen keyboard (the
/// bottom view insets of the [MediaQuery]).
///
/// The toast width is limited to [newMaxWidth] (320 by default) and its
/// height to [newMaxHeight] (40% of the screen height by default).
class ToastPositionWidget extends StatelessWidget {
  /// Creates a [ToastPositionWidget] that aligns [child] using [alignment]
  /// and [padding].
  const ToastPositionWidget({
    required this.alignment,
    required this.padding,
    required this.child,
    super.key,
    this.newMaxWidth,
    this.newMaxHeight,
  });

  /// The alignment on the screen where the toast is placed.
  final AlignmentGeometry alignment;

  /// The padding around the toast.
  final EdgeInsetsGeometry padding;

  /// The width of the toast, which is also its minimum width.
  ///
  /// Defaults to 320.
  final double? newMaxWidth;

  /// The maximum height of the toast in logical pixels.
  ///
  /// Defaults to 40% of the screen height.
  final double? newMaxHeight;

  /// The toast to position.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Defining the constraints for the toast
    final size = MediaQuery.sizeOf(context);

    final double maxHeight = newMaxHeight ?? size.height * .4;
    final double minHeight = math.min(20, maxHeight);

    final width = newMaxWidth ?? 320;

    // Keep bottom toasts above the on-screen keyboard.
    // The vertical part of the alignment does not depend on the direction.
    final double keyboardInset = alignment.resolve(TextDirection.ltr).y > 0
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0;

    // SafeArea is used to avoid the status bar and the bottom navigation bar of the device
    final Widget positioned = SafeArea(
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: padding,
          // Wrapping with the material so that it will adapt material design
          // Otherwise, the widget will look bulky/horrible
          child: Material(
            // Providing transparent color to make the toast background transparent
            // when dismissed by the user, otherwise the background will be white
            // and the toast behind it will not be visible while dismissing by sliding the toast
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: minHeight,
                minWidth: width,
                maxHeight: maxHeight,
                maxWidth: width,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );

    if (keyboardInset <= 0) return positioned;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: positioned,
    );
  }
}
