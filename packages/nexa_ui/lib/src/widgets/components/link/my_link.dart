import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../text/my_text.dart';

/// How a [MyLink] is decorated.
///
/// [basic] shows only the text, [withUnderline] underlines it, and [withPrefix]
/// and [withSuffix] show an icon before or after it.
enum MyLinkType {
  /// Only the text.
  basic,

  /// The text is underlined.
  withUnderline,

  /// An icon is shown before the text.
  withPrefix,

  /// An icon is shown after the text.
  withSuffix,
}

/// The color style of a [MyLink] (see [MyLink.getColor]).
enum MyLinkStyle {
  /// The default foreground color.
  defaults,

  /// The primary theme color.
  primary,

  /// A destructive (error) color.
  danger,

  /// A warning color.
  warning,

  /// A success color.
  success,
}

/// The size of a [MyLink], which sets its default font size, icon size and gap.
enum MyLinkSize {
  /// 12 logical pixel text and icon.
  small,

  /// 14 logical pixel text and icon.
  medium,

  /// 16 logical pixel text and icon.
  large,
}

/// A tappable text link with an optional icon.
///
/// The link does not open [uri] itself; it passes [uri] to [onTap].
///
/// Screen readers announce it as a link (with [uri] as its target), and it
/// can be focused and activated with the keyboard. The prefix and suffix icons
/// are decorative.
///
/// ```dart
/// MyLink(
///   text: 'Terms of service',
///   uri: Uri.parse('https://example.com/terms'),
///   type: MyLinkType.withUnderline,
///   onTap: (uri) => debugPrint('$uri'),
/// )
/// ```
class MyLink extends StatelessWidget {
  /// Creates a [MyLink] that displays [text].
  const MyLink({
    required this.text,
    this.enabled = true,
    super.key,
    this.uri,
    this.icon,
    this.onTap,
    this.type = MyLinkType.basic,
    this.style = MyLinkStyle.defaults,
    this.size = MyLinkSize.medium,
    this.color,
    this.iconSize,
    this.fontSize,
    this.gap,
  });

  /// Whether the link reacts to taps.
  ///
  /// A disabled link is drawn in a muted color. Defaults to true.
  final bool enabled;

  /// The text of the link.
  final String text;

  /// The URI passed to [onTap] when the link is tapped.
  final Uri? uri;

  /// How the link is decorated. Defaults to [MyLinkType.basic].
  final MyLinkType type;

  /// The color style of the link. Defaults to [MyLinkStyle.defaults].
  final MyLinkStyle style;

  /// The size of the link. Defaults to [MyLinkSize.medium].
  final MyLinkSize size;

  /// The icon shown for [MyLinkType.withPrefix] and [MyLinkType.withSuffix].
  ///
  /// If null, a link icon is used for the prefix and an external-link icon for
  /// the suffix.
  final Icon? icon;

  /// The color of the text and the default icon.
  ///
  /// If null, the color is derived from [style] and [enabled].
  final Color? color;

  /// The size of the default icon.
  ///
  /// If null, it depends on [size]: 12, 14 or 16.
  final double? iconSize;

  /// The font size of the text.
  ///
  /// If null, it depends on [size]: 12, 14 or 16.
  final double? fontSize;

  /// The space between the text and the icon.
  ///
  /// If null, it depends on [size]: 7, 8 or 9.
  final double? gap;

  /// Called with [uri] when the link is tapped while [enabled].
  final ValueChanged<Uri?>? onTap;

  @override
  Widget build(BuildContext context) {
    if (type == MyLinkType.withPrefix) {
      return Row(
        spacing: _getGap(context),
        children: [_getDefaultIcon(context), _buildLink(context)],
      );
    } else if (type == MyLinkType.withSuffix) {
      return Row(
        spacing: _getGap(context),
        children: [_buildLink(context), _getDefaultIcon(context)],
      );
    }

    return _buildLink(context);
  }

  /// Returns the color of the text and default icon for the current theme.
  ///
  /// Returns [color] if set; otherwise the color of [style], muted when the
  /// link is not [enabled].
  Color getColor(BuildContext context) {
    if (color != null) return color!;

    final colorMap = {
      true: {
        MyLinkStyle.primary: context.colorScheme.primary,
        MyLinkStyle.danger: context.colorScheme.destructive,
        MyLinkStyle.warning: MyColors.warning,
        MyLinkStyle.success: MyColors.success,
        MyLinkStyle.defaults: context.colorScheme.foreground,
      },
      false: {
        MyLinkStyle.primary: context.colorScheme.mutedForeground,
        MyLinkStyle.danger: context.themed(
          MyColors.error.shade300,
          MyColors.error.shade700,
        ),
        MyLinkStyle.warning: context.themed(
          MyColors.warning.shade300,
          MyColors.warning.shade700,
        ),
        MyLinkStyle.success: context.themed(
          MyColors.green.shade300,
          MyColors.green.shade700,
        ),
        MyLinkStyle.defaults: context.colorScheme.mutedForeground,
      },
    };

    return colorMap[enabled]?[style] ?? context.colorScheme.foreground;
  }

  Widget _getDefaultIcon(BuildContext context) {
    return icon ??
        Icon(
          type == MyLinkType.withPrefix
              ? LucideIcons.link
              : LucideIcons.squareArrowOutUpRight,
          size: _getIconSize(context),
          color: getColor(context),
        );
  }

  Widget _buildLink(BuildContext context) {
    // Screen readers announce a link (with its uri when given), not a
    // button. Links are exempt from the minimum tap target size.
    return Semantics(
      container: true,
      link: true,
      linkUrl: uri,
      enabled: enabled,
      child: _buildInkWell(context),
    );
  }

  Widget _buildInkWell(BuildContext context) {
    return InkWell(
      onTap: !enabled ? null : () => onTap?.call(uri),
      child: MyText(
        text,
        style: TextStyle(
          fontSize: _getFontSize(context),
          color: getColor(context),
          decoration: type == MyLinkType.withUnderline
              ? TextDecoration.underline
              : null,
          decorationColor: getColor(context),
        ),
      ),
    );
  }

  double _getIconSize(BuildContext context) {
    return iconSize ??
        switch (size) {
          MyLinkSize.large => 16,
          MyLinkSize.medium => 14,
          MyLinkSize.small => 12,
        };
  }

  double _getFontSize(BuildContext context) {
    return fontSize ??
        switch (size) {
          MyLinkSize.large => 16,
          MyLinkSize.medium => 14,
          MyLinkSize.small => 12,
        };
  }

  double _getGap(BuildContext context) {
    return gap ??
        switch (size) {
          MyLinkSize.large => 9,
          MyLinkSize.medium => 8,
          MyLinkSize.small => 7,
        };
  }
}
