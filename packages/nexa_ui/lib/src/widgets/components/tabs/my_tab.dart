import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../badge/my_badge.dart';

const double _kTabHeight = 48;

const double _kTextAndIconTabHeight = 72;

/// Stands in for the [Icon] built from [MyTab.iconData], so that [Tab]'s
/// "text, child or icon" assert and its [Tab.preferredSize] see an icon while
/// the constructor stays const. [MyTab.icon] never returns it.
class _IconDataPlaceholder extends StatelessWidget {
  const _IconDataPlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

const Widget _kIconDataPlaceholder = _IconDataPlaceholder();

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
  /// At least one of [text], [child], [icon] and [iconData] must be non-null;
  /// [iconData] alone gives an icon-only tab. [icon] wins over [iconData].
  ///
  /// The tab height is 48, or 72 when it has both an icon (from [icon] or
  /// [iconData]) and a label. It can be overridden with [height]. An icon from
  /// [iconData] counts as an icon for [preferredSize] too.
  const MyTab({
    super.key,
    super.text,
    Widget? icon,
    this.iconData,
    super.child,
    this.badge,
    super.height,
    this.textMargin,
    this.enabled = true,
    this.size = MyTabSize.small,
    super.iconMargin = const EdgeInsetsDirectional.only(bottom: 4, end: 8),
  }) : super(icon: icon ?? (iconData == null ? null : _kIconDataPlaceholder));

  /// Whether the tab reacts to taps.
  ///
  /// Defaults to true.
  final bool enabled;

  /// The icon shown when no [icon] widget is given, sized according to [size].
  final IconData? iconData;

  /// The icon of the tab: the `icon` widget passed to the constructor or, when
  /// there is none, an [Icon] built from [iconData] and sized according to
  /// [size].
  @override
  Widget? get icon {
    final Widget? icon = super.icon;
    if (!identical(icon, _kIconDataPlaceholder)) return icon;
    return Icon(iconData, size: _getIconSize);
  }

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

    final Widget? tabIcon = icon;

    if (tabIcon == null) {
      calculatedHeight = _kTabHeight;
      label = _buildLabelText(context);
    } else if (text == null && child == null) {
      calculatedHeight = _kTabHeight;
      label = tabIcon;
    } else {
      calculatedHeight = _kTextAndIconTabHeight;
      label = Row(
        // Shrink-wrapped with a flexible label, so large text is ellipsized
        // inside the tab instead of overflowing it.
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          tabIcon,
          if (iconMargin != null)
            SizedBox(
              width: iconMargin?.horizontal,
              height: iconMargin?.vertical,
            ),
          Flexible(child: _buildLabelText(context)),
        ],
      );
    }

    if (badge != null && badge!.enabled) {
      label = MyBadgeWrapper(
        // The tab bar merges each tab into one node itself.
        mergeSemantics: false,
        top: badge!.top ?? 0,
        end: badge!.end ?? 0,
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
    // The tab bar animates the label style (labelStyle and
    // unselectedLabelStyle, plus the label colors) through DefaultTextStyle.
    // The theme style only fills in what that inherited style leaves unset.
    final inherited = DefaultTextStyle.of(context).style
        .copyWith(inherit: true);
    if (child != null) {
      return DefaultTextStyle.merge(
        style: context.textTheme.titleSmall.merge(inherited),
        child: child!,
      );
    }

    return Text(
      text!,
      softWrap: false,
      overflow: TextOverflow.fade,
      style: context.textTheme.bodyMedium
          .copyWith(fontSize: _getFontSize)
          .merge(inherited),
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
