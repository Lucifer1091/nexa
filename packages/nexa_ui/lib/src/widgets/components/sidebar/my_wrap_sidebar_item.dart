import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../badge/my_badge.dart';
import '../text/my_text.dart';
import './my_sidebar.dart';

/// A single row of a [MySideBar], drawn for the given [style].
///
/// Used internally by [MySideBar]; it only reports taps through [onTap].
class MyWrapSideBarItem extends StatelessWidget {
  /// Creates a [MyWrapSideBarItem].
  const MyWrapSideBarItem({
    required this.enabled,
    required this.style,
    super.key,
    this.badge,
    this.icon,
    this.label = '',
    this.contentPadding,
    this.textStyle,
    this.selectedTextStyle,
    this.value = -1,
    this.selected = false,
    this.selectedColor,
    this.topAdjacent = false,
    this.bottomAdjacent = false,
    this.onTap,
    this.selectedBgColor,
    this.unSelectedBgColor,
  });

  /// A badge shown at the upper right of the label.
  final MyBadge? badge;

  /// Whether the item can be selected; disabled items are drawn muted.
  final bool enabled;

  /// An icon shown before the label.
  final IconData? icon;

  /// The text of the item.
  final String label;

  /// The padding inside the item in [MySideBarStyle.normal].
  ///
  /// Defaults to 16 horizontally and 12 vertically.
  final EdgeInsetsGeometry? contentPadding;

  /// The label text styles when the item is unselected ([textStyle]) and when
  /// it is selected ([selectedTextStyle]).
  final TextStyle? textStyle, selectedTextStyle;

  /// The value that identifies the item.
  final int value;

  /// Whether the item is selected.
  final bool selected;

  /// The color of the selected item's icon, label and marker line; defaults to
  /// the theme's primary color.
  final Color? selectedColor;

  /// The background color of the selected item in [MySideBarStyle.normal].
  final Color? selectedBgColor;

  /// The background color of unselected items in [MySideBarStyle.normal].
  final Color? unSelectedBgColor;

  /// Whether the item directly above is the selected one.
  ///
  /// In [MySideBarStyle.normal] this rounds the top right corner.
  final bool topAdjacent;

  /// Whether the item directly below is the selected one.
  ///
  /// In [MySideBarStyle.normal] this rounds the bottom right corner.
  final bool bottomAdjacent;

  /// Called when the item is tapped.
  final VoidCallback? onTap;

  /// The visual style of the item.
  final MySideBarStyle style;

  /// The width of the marker line shown beside the selected item.
  static const double preLineWidth = 3.0;

  @override
  Widget build(BuildContext context) {
    // One announcement per item: label, badge, selected and enabled state.
    // The ink well makes it focusable and activatable with Enter and Space.
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onTap : null,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            child: ConstrainedBox(
              // A tap target of at least 48 logical pixels at any text size.
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: style == MySideBarStyle.normal
                  ? renderNormalItem(context)
                  : renderOutlineItem(context),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the item in [MySideBarStyle.normal].
  Widget renderNormalItem(BuildContext context) {
    final selectedBg = selectedBgColor ?? context.colorScheme.background;
    return DecoratedBox(
      decoration: BoxDecoration(color: selectedBg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected
              ? selectedBg
              : (unSelectedBgColor ?? context.colorScheme.secondary),
          borderRadius: bottomAdjacent || topAdjacent
              ? bottomAdjacent
                    ? const BorderRadiusDirectional.only(
                        bottomEnd: MyRadi.large,
                      )
                    : const BorderRadiusDirectional.only(topEnd: MyRadi.large)
              : null,
        ),
        child: Row(
          children: [
            renderPreLine(context),
            Expanded(
              child: Padding(
                padding:
                    contentPadding ??
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: renderMainContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the item in [MySideBarStyle.outline].
  Widget renderOutlineItem(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Container(
        decoration: BoxDecoration(color: context.colorScheme.secondary),
        padding: const EdgeInsets.all(8),
        child: Container(
          decoration: BoxDecoration(
            color: selected && enabled ? context.colorScheme.background : null,
            borderRadius: MyBorderRadius.medium,
          ),
          padding: const EdgeInsets.all(8),
          child: renderMainContent(context),
        ),
      ),
    );
  }

  /// Builds the icon and the label of the item.
  Widget renderMainContent(BuildContext context) {
    return Row(
      children: [
        renderIcon(context),
        Expanded(child: renderLabel(context)),
      ],
    );
  }

  /// Builds the marker line shown beside the selected item.
  Widget renderPreLine(BuildContext context) {
    return Visibility(
      visible: enabled && selected,
      replacement: const SizedBox(width: preLineWidth),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: preLineWidth,
            height: 16,
            decoration: BoxDecoration(
              color: selectedTextStyle != null
                  ? selectedTextStyle?.color
                  : (selectedColor ?? context.colorScheme.primary),
              borderRadius: MyBorderRadius.small,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the icon of the item.
  Widget renderIcon(BuildContext context) {
    return Visibility(
      visible: icon != null,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 2),
        child: Icon(
          icon,
          size: 20,
          color: !enabled
              ? context.colorScheme.mutedForeground
              : selected
              ? selectedTextStyle != null
                    ? selectedTextStyle?.color
                    : (selectedColor ?? context.colorScheme.primary)
              : context.colorScheme.secondaryForeground,
        ),
      ),
    );
  }

  /// Builds the label of the item, with its badge.
  Widget renderLabel(BuildContext context) {
    return MyBadgeWrapper(
      badge: badge,
      // The item merges its label, badge and state into one node itself.
      mergeSemantics: false,
      top: 0,
      end: badge?.type == MyBadgeType.redPoint ? 4 : -4,
      child: MyText(
        label,
        style: selected
            ? (selectedTextStyle ?? context.textTheme.bodyLarge)
            : textStyle,
        fontWeight: selected && enabled ? FontWeight.w600 : FontWeight.w400,
        softWrap: true,
        textColor: !enabled
            ? context.colorScheme.mutedForeground
            : selected
            ? selectedColor ?? context.colorScheme.primary
            : context.colorScheme.secondaryForeground,
        //
      ),
    );
  }
}
