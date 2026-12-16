import 'package:material_ui/material_ui.dart';

/// The edge a toast starts sliding in from.
///
/// [start] and [end] follow the ambient [Directionality]: in a left-to-right
/// layout [start] is the left edge and [end] the right edge; in right-to-left
/// they swap.
enum MyToastPosition {
  /// The toast slides in from the top edge.
  top,

  /// The toast slides in from the reading-end edge (the right in
  /// left-to-right).
  end,

  /// The toast slides in from the bottom edge.
  bottom,

  /// The toast slides in from the reading-start edge (the left in
  /// left-to-right).
  start;

  /// Tween with start and end offsets based on the toast start position.
  ///
  /// The offsets are for a left-to-right layout. Give the [SlideTransition]
  /// that uses them the ambient [TextDirection] so [start] and [end] are
  /// mirrored in right-to-left.
  Tween<Offset> tween() {
    switch (this) {
      case MyToastPosition.top:
        return Tween(begin: const Offset(0, -1), end: Offset.zero);
      case MyToastPosition.end:
        return Tween(begin: const Offset(1, 0), end: Offset.zero);
      case MyToastPosition.bottom:
        return Tween(begin: const Offset(0, 1), end: Offset.zero);
      case MyToastPosition.start:
        return Tween(begin: const Offset(-1, 0), end: Offset.zero);
    }
  }

  /// Dismiss direction according to the toast start position
  DismissDirection dismissDirection() {
    switch (this) {
      case MyToastPosition.top:
        return DismissDirection.up;
      case MyToastPosition.end:
        return DismissDirection.horizontal;
      case MyToastPosition.bottom:
        return DismissDirection.down;
      case MyToastPosition.start:
        return DismissDirection.horizontal;
    }
  }
}
