import 'package:material_ui/material_ui.dart';

import '../badge/my_badge.dart';
import 'my_action_sheet.dart';

/// A single action in a [MyActionSheet].
class MyActionSheetItem {
  /// Creates an item labelled [label].
  MyActionSheetItem({
    required this.label,
    this.textStyle,
    this.icon,
    this.badge,
    this.disabled = false,
    this.iconSize,
    this.group,
  });

  /// The text shown for the item.
  final String label;

  /// The style applied to [label].
  ///
  /// In the list layout its color and font size also apply to [icon].
  final TextStyle? textStyle;

  /// The widget shown next to (list) or above (grid, group) the label.
  final Widget? icon;

  /// A badge shown beside the label in the list layout, or at the icon's top
  /// end corner (the upper right in a left-to-right layout) in the other
  /// layouts.
  final MyBadge? badge;

  /// Whether the item is dimmed and ignores taps.
  final bool disabled;

  /// The size of the box holding [icon].
  ///
  /// Defaults to 24 in the list layout and 40 in the others.
  final double? iconSize;

  /// Group, used for multi-line scroll grid with description.
  /// Only effective when [MyActionSheet.theme] equals
  /// [MyActionSheetTheme.group].
  /// If this value is not set, the entire [MyActionSheetItem] will be ignored and
  /// not displayed.
  final String? group;
}
