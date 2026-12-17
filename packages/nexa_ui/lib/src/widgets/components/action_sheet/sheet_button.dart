import 'package:material_ui/material_ui.dart';

/// A pressable entry of an action sheet (an item or the cancel button).
///
/// One accessibility node per entry: a button with its text, badge and
/// enabled state merged. It is focusable and activated by Enter and Space,
/// and shows the theme's focus highlight. Internal; not exported.
class ActionSheetButton extends StatelessWidget {
  /// Creates an [ActionSheetButton] that calls [onTap] when pressed; a null
  /// [onTap] disables it.
  const ActionSheetButton({required this.child, this.onTap, super.key});

  /// Called when the entry is pressed.
  final VoidCallback? onTap;

  /// The content of the entry.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onTap != null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            child: child,
          ),
        ),
      ),
    );
  }
}
