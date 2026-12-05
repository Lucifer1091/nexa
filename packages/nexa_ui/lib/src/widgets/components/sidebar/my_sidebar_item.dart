import 'package:material_ui/material_ui.dart';

import '../badge/my_badge.dart';

class MySideBarItem {
  const MySideBarItem({
    this.badge,
    this.enabled = true,
    this.icon,
    this.textStyle,
    this.label = '',
    this.value = -1,
  });

  final MyBadge? badge;

  final bool enabled;

  final IconData? icon;

  final String label;

  final TextStyle? textStyle;

  final int value;
}
