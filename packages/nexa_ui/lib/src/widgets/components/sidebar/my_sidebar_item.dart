import 'package:material_ui/material_ui.dart';

import '../badge/my_badge.dart';

/// Describes one item of a [MySideBar].
class MySideBarItem {
  /// Creates a [MySideBarItem].
  const MySideBarItem({
    this.badge,
    this.enabled = true,
    this.icon,
    this.textStyle,
    this.label = '',
    this.value = -1,
  });

  /// A badge shown at the upper right of the label.
  final MyBadge? badge;

  /// Whether the item can be selected.
  ///
  /// Disabled items are drawn in a muted color and ignore taps.
  final bool enabled;

  /// An icon shown before the label.
  final IconData? icon;

  /// The text of the item.
  final String label;

  /// The text style of the label while the item is not selected.
  final TextStyle? textStyle;

  /// The value that identifies the item in [MySideBar.onChanged] and
  /// [MySideBar.onSelected].
  ///
  /// It should be unique within the sidebar.
  final int value;
}
