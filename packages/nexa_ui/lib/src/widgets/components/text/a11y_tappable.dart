// Internal: not exported from package:nexa_ui.
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../builders/focusable_control_builder.dart';

/// Makes [child] an accessible tappable control.
///
/// Gives it one semantics node (a button by default, with [label],
/// [selected], [expanded] and [enabled]), keyboard focus with Enter and Space
/// activation, a focus ring drawn over [child] while focused from the
/// keyboard, and, when [minTapTarget] is set, a hit area of at least
/// [kMinInteractiveDimension] square with [child] centred in it.
///
/// Internal to the components that use it; not exported.
class A11yTappable extends StatelessWidget {
  /// Creates an accessible tappable around [child].
  const A11yTappable({
    required this.child,
    required this.onTap,
    super.key,
    this.label,
    this.value,
    this.onLongPress,
    this.button = true,
    this.link = false,
    this.selected,
    this.expanded,
    this.onTapHint,
    this.enabled = true,
    this.minTapTarget = true,
    this.excludeChildSemantics = false,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  /// The visible control.
  final Widget child;

  /// Called on tap, Enter or Space. The control is disabled when neither it
  /// nor [onLongPress] is set.
  final VoidCallback? onTap;

  /// The semantics label; merged with the child's own labels unless
  /// [excludeChildSemantics] is set.
  final String? label;

  /// The semantics value, such as a percentage.
  final String? value;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether the node is announced as a button.
  final bool button;

  /// Whether the node is announced as a link.
  final bool link;

  /// The selected state, or null for none.
  final bool? selected;

  /// The expanded state, or null for none.
  final bool? expanded;

  /// What a tap does, read as "double tap to ..." on Android.
  final String? onTapHint;

  /// Whether the control reacts to input.
  final bool enabled;

  /// Whether the hit area grows to [kMinInteractiveDimension] square.
  final bool minTapTarget;

  /// Whether the semantics of [child] are dropped in favour of [label].
  final bool excludeChildSemantics;

  /// The corner radius of the focus ring.
  final BorderRadiusGeometry? borderRadius;

  /// The shape of the focus ring.
  final BoxShape shape;

  Widget _content(BuildContext context, {required bool focused}) {
    Widget content = excludeChildSemantics
        ? ExcludeSemantics(child: child)
        : child;
    content = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: focused
          ? BoxDecoration(
              shape: shape,
              borderRadius: shape == BoxShape.circle ? null : borderRadius,
              border: Border.all(color: context.colorScheme.ring, width: 2),
            )
          : const BoxDecoration(),
      child: content,
    );
    if (minTapTarget) {
      content = ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: kMinInteractiveDimension,
          minHeight: kMinInteractiveDimension,
        ),
        child: Align(widthFactor: 1, heightFactor: 1, child: content),
      );
    }
    return content;
  }

  @override
  Widget build(BuildContext context) {
    final bool active = enabled && (onTap != null || onLongPress != null);
    return Semantics(
      container: true,
      button: button && !link ? true : null,
      link: link ? true : null,
      enabled: active,
      selected: selected,
      expanded: expanded,
      label: label,
      value: value,
      onTapHint: onTapHint,
      // A disabled control takes no focus, gestures or semantics actions.
      child: !active
          ? _content(context, focused: false)
          : MyFocusableControlBuilder(
              onPressed: onTap,
              onLongPressed: onLongPress,
              hitTestBehavior: HitTestBehavior.opaque,
              builder: (context, control) =>
                  _content(context, focused: control.showFocusHighlight),
            ),
    );
  }
}
