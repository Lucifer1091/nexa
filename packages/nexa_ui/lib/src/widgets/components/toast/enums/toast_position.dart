import 'package:material_ui/material_ui.dart';

/// The toast will start sliding from this direction
enum MyToastPosition {
  /// The toast slides in from the top edge.
  top,

  /// The toast slides in from the right edge.
  right,

  /// The toast slides in from the bottom edge.
  bottom,

  /// The toast slides in from the left edge.
  left;

  /// Tween with start and end offsets based on the toast start position
  Tween<Offset> tween() {
    switch (this) {
      case MyToastPosition.top:
        return Tween(begin: const Offset(0, -1), end: Offset.zero);
      case MyToastPosition.right:
        return Tween(begin: const Offset(1, 0), end: Offset.zero);
      case MyToastPosition.bottom:
        return Tween(begin: const Offset(0, 1), end: Offset.zero);
      case MyToastPosition.left:
        return Tween(begin: const Offset(-1, 0), end: Offset.zero);
    }
  }

  /// Dismiss direction according to the toast start position
  DismissDirection dismissDirection() {
    switch (this) {
      case MyToastPosition.top:
        return DismissDirection.up;
      case MyToastPosition.right:
        return DismissDirection.horizontal;
      case MyToastPosition.bottom:
        return DismissDirection.down;
      case MyToastPosition.left:
        return DismissDirection.horizontal;
    }
  }
}
