import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../badge/my_badge.dart';

const double _kTabHeight = 48;

const double _kTextAndIconTabHeight = 72;

/// The size of a [MyTab].
enum MyTabSize {
  /// A 16 pixel label and a 22 pixel icon.
  large,

  /// A 14 pixel label and a 20 pixel icon.
  small,
}

/// A [Tab] with optional icon data, badge, margin and a disabled state.
///
/// ```dart
/// const MyTab(text: 'Home', iconData: Icons.home)
/// ```
class MyTab extends Tab {
  /// Creates a [MyTab].
  ///
  /// The tab height is 48, or 72 when it has both an icon and a label. It can
  /// be overridden with [height].
  const MyTab({
    super.key,
    super.text,
    super.icon,
    this.iconData,
    super.child,
    this.badge,
    super.height,
    this.textMargin,
    this.enabled = true,
    this.size = MyTabSize.small,
    super.iconMargin = const EdgeInsets.only(bottom: 4, right: 8),
  });

  /// Whether the tab reacts to taps.
  ///
  /// Defaults to true.
  final bool enabled;

  /// The icon shown when no [icon] widget is given, sized according to [size].
  final IconData? iconData;

  /// The badge shown on top of the tab, when its `enabled` flag is true.
  final MyBadgeConfig? badge;

  /// The margin around the label when a [badge] is shown.
  final EdgeInsetsGeometry? textMargin;

  /// The size of the label text and [iconData].
  ///
  /// Defaults to [MyTabSize.small].
  final MyTabSize size;

  @override
  Widget build(BuildContext context) {
    final double calculatedHeight;
    Widget label;

    final Widget? icon0 =
        icon ?? (iconData != null ? Icon(iconData, size: _getIconSize) : null);

    if (icon0 == null) {
      calculatedHeight = _kTabHeight;
      label = _buildLabelText(context);
    } else if (text == null && child == null) {
      calculatedHeight = _kTabHeight;
      label = icon0;
    } else {
      calculatedHeight = _kTextAndIconTabHeight;
      label = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          icon0,
          if (iconMargin != null)
            SizedBox(
              width: iconMargin?.horizontal,
              height: iconMargin?.vertical,
            ),
          _buildLabelText(context),
        ],
      );
    }

    if (badge != null && badge!.enabled) {
      label = MyBadgeWrapper(
        top: badge!.top ?? 0,
        right: badge!.right ?? 0,
        badge: badge!.badge,
        child: Padding(padding: textMargin ?? EdgeInsets.zero, child: label),
      );
    }

    return IgnorePointer(
      ignoring: !enabled,
      child: Container(
        alignment: Alignment.center,
        height: height ?? calculatedHeight,
        child: Center(widthFactor: 1, child: label),
      ),
    );
  }

  Widget _buildLabelText(BuildContext context) {
    if (child != null) {
      return DefaultTextStyle.merge(style: context.titleSmall, child: child!);
    }

    return Text(
      text!,
      softWrap: false,
      overflow: TextOverflow.fade,
      style: context.bodyMedium.copyWith(fontSize: _getFontSize),
    );
  }

  double get _getFontSize => switch (size) {
    MyTabSize.large => 16,
    MyTabSize.small => 14,
  };

  double get _getIconSize => switch (size) {
    MyTabSize.large => 22,
    MyTabSize.small => 20,
  };
}
