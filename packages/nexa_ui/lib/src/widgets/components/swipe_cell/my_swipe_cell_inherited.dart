import 'package:cupertino_ui/cupertino_ui.dart';

import 'my_swipe_cell.dart';
import 'my_swipe_cell_action.dart';

/// Gives the content of a [MySwipeCell] access to the cell's controller and
/// callbacks.
///
/// Obtain it with [MySwipeCellInherited.of].
class MySwipeCellInherited extends InheritedWidget {
  /// Creates a [MySwipeCellInherited].
  const MySwipeCellInherited({
    required super.child,
    required this.onTap,
    required this.onAction,
    required this.duration,
    required this.controller,
    super.key,
  });

  /// The duration of the open and close animations of the cell.
  final Duration duration;

  /// Closes the other cells of the group when the cell's content is tapped.
  ///
  /// The content must call it itself; it only has an effect when
  /// [MySwipeCell.closeWhenTapped] is true.
  final void Function() onTap;

  /// Called when [action] is tapped; returns whether the action opened a
  /// confirmation instead of being performed.
  final bool Function(MySwipeCellAction action) onAction;

  /// The controller of the cell.
  final MySwipeCellController controller;

  @override
  bool updateShouldNotify(covariant MySwipeCellInherited oldWidget) {
    return true;
  }

  /// Returns the nearest [MySwipeCellInherited] above [context], or null.
  static MySwipeCellInherited? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MySwipeCellInherited>();
  }
}
