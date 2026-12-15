import 'package:material_ui/material_ui.dart';

/// Closes [route], the route an action sheet is shown in, and nothing else.
///
/// `Navigator.maybePop` would pop whatever route is on top, which is wrong
/// once a callback has pushed another route above the sheet. A current route
/// is popped (animated); a route that is no longer on top is removed. Does
/// nothing when [route] is `null` (the sheet is not shown in a route) or
/// already closing.
void closeActionSheetRoute(ModalRoute<Object?>? route) {
  if (route == null || !route.isActive) return;
  final navigator = route.navigator;
  if (navigator == null) return;
  if (route.isCurrent) {
    navigator.pop();
  } else {
    navigator.removeRoute(route);
  }
}
