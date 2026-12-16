import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

/// A chevron that points up when [isExpanded] and down otherwise, without
/// animating between the two.
class MyNonAnimatedExpandIcon extends StatelessWidget {
  /// Creates an expand indicator.
  const MyNonAnimatedExpandIcon({
    required this.isExpanded,
    required this.padding,
    super.key,
  });

  /// Whether the chevron points up (expanded) rather than down.
  final bool isExpanded;

  /// The padding around the icon.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: padding,
      iconSize: 16,
      onPressed: null,
      icon: isExpanded
          ? Icon(
              LucideIcons.chevronUp,
              color: context.colorScheme.mutedForeground,
            )
          : Icon(
              LucideIcons.chevronDown,
              color: context.colorScheme.mutedForeground,
            ),
    );
  }
}
