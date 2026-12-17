import 'package:material_ui/material_ui.dart';

/// Returns focus to [node] (the node focused before a popup or dialog
/// opened) once the route that covered it has been popped, if it is still in
/// the tree and focusable.
///
/// Internal to nexa_ui; not exported.
void restoreFocusAfterPop(FocusNode? node) {
  if (node == null) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final BuildContext? context = node.context;
    if (context == null || !context.mounted || !node.canRequestFocus) return;
    node.requestFocus();
  });
  WidgetsBinding.instance.ensureVisualUpdate();
}
