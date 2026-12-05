import 'package:cupertino_ui/cupertino_ui.dart';

import 'td_swipe_cell.dart';
import 'td_swipe_cell_action.dart';

class TDSwipeCellInherited extends InheritedWidget {
  const TDSwipeCellInherited({
    required super.child,
    required this.onTap,
    required this.onAction,
    required this.duration,
    required this.controller,
    super.key,
  });

  final Duration duration;
  final void Function() onTap;
  final bool Function(TDSwipeCellAction action) onAction;
  final MySwipeCellController controller;

  @override
  bool updateShouldNotify(covariant TDSwipeCellInherited oldWidget) {
    return true;
  }

  static TDSwipeCellInherited? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<TDSwipeCellInherited>();
  }
}
