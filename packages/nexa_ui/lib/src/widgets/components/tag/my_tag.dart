import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../text/a11y_tappable.dart';
import '../text/my_text.dart';
import './my_tag_styles.dart';

/// A label that shows a short text with an optional icon and close button.
///
/// It only displays state; use [MySelectTag] for a tag that can be toggled.
/// The look comes from [theme], [isOutline], [shape] and [size], or from a
/// complete [style].
///
/// ```dart
/// MyTag(
///   'New',
///   theme: MyTagTheme.primary,
///   shape: MyTagShape.round,
/// )
/// ```
class MyTag extends StatelessWidget {
  /// Creates a [MyTag] that shows [text].
  const MyTag(
    this.text, {
    this.theme,
    this.icon,
    this.iconWidget,
    this.textColor,
    this.backgroundColor,
    this.textStyle,
    this.fontWeight,
    this.style,
    this.size = MyTagSize.medium,
    this.padding,
    this.isOutline = false,
    this.shape = MyTagShape.square,
    this.enable = true,
    this.needCloseIcon = false,
    this.onCloseTap,
    this.overflow,
    this.fixedWidth,
    this.closeSemanticLabel,
    super.key,
  });

  /// The text shown in the tag.
  final String text;

  /// The color theme used when no [style] is given.
  ///
  /// Defaults to the neutral theme.
  final MyTagTheme? theme;

  /// The icon shown before the text.
  ///
  /// Ignored when [iconWidget] is set.
  final IconData? icon;

  /// A widget shown before the text, instead of [icon].
  final Widget? iconWidget;

  /// The color of the text.
  ///
  /// Defaults to the color of the tag style.
  final Color? textColor;

  /// The background color of the tag.
  ///
  /// Defaults to the background of the tag style.
  final Color? backgroundColor;

  /// The text style of the label.
  ///
  /// Defaults to a style that depends on [size].
  final TextStyle? textStyle;

  /// The font weight of the label.
  ///
  /// Defaults to the weight of the tag style.
  final FontWeight? fontWeight;

  /// A complete style that replaces the one generated from [theme],
  /// [isOutline], [shape] and [enable].
  final MyTagStyle? style;

  /// The size of the tag, which determines its text size and padding.
  ///
  /// Defaults to [MyTagSize.medium].
  final MyTagSize size;

  /// The padding inside the tag.
  ///
  /// Defaults to a padding that depends on [size].
  final EdgeInsetsGeometry? padding;

  /// Whether the tag is drawn with a border and background of the page instead
  /// of being filled.
  ///
  /// Defaults to false.
  final bool isOutline;

  /// The corner shape of the tag.
  ///
  /// Defaults to [MyTagShape.square].
  final MyTagShape shape;

  /// Whether the tag uses its normal style.
  ///
  /// When false, the disabled style is used. Defaults to true.
  final bool enable;

  /// Whether a close icon is shown after the text.
  ///
  /// Defaults to false.
  final bool needCloseIcon;

  /// How overflowing text is handled.
  ///
  /// Defaults to [TextOverflow.ellipsis].
  final TextOverflow? overflow;

  /// Called when the close icon is tapped.
  final VoidCallback? onCloseTap;

  /// The fixed width of the tag.
  ///
  /// When null the tag sizes itself to its content.
  final double? fixedWidth;

  /// The screen reader label of the close button.
  ///
  /// Defaults to `"Remove <text>"`, built from [text].
  final String? closeSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final innerStyle = _getInnerStyle(context);

    Widget child = MyText(
      text,
      overflow: overflow ?? TextOverflow.ellipsis,
      textColor: textColor ?? innerStyle.getTextColor,
      style: textStyle ?? innerStyle.style ?? _getFont(context),
      fontWeight: fontWeight ?? innerStyle.fontWeight,
    );

    final innerIcon = getIcon(innerStyle);

    if (innerIcon != null || needCloseIcon) {
      final children = <Widget>[];
      if (innerIcon != null) {
        children.add(
          Container(
            margin: const EdgeInsetsDirectional.only(end: 4),
            width: 14,
            height: 14,
            child: innerIcon,
          ),
        );
      }
      children.add(child);
      if (needCloseIcon) {
        children.add(
          // A dense inline control: the hit area keeps the icon's size so
          // the tag keeps its height.
          A11yTappable(
            onTap: onCloseTap,
            label: closeSemanticLabel ?? 'Remove $text',
            excludeChildSemantics: true,
            minTapTarget: false,
            shape: BoxShape.circle,
            child: Container(
              margin: const EdgeInsetsDirectional.only(start: 4),
              child: Icon(
                Icons.close_rounded,
                color: _getInnerStyle(context).textColor,
                size: 14,
              ),
            ),
          ),
        );
      }
      child = Row(mainAxisSize: MainAxisSize.min, children: children);
    }

    return Container(
      width: fixedWidth,
      padding: padding ?? _getPadding(innerStyle.border),
      decoration: BoxDecoration(
        color: backgroundColor ?? innerStyle.getBackgroundColor,
        border: Border.all(
          width: innerStyle.border,
          color: innerStyle.getBorderColor,
        ),
        borderRadius: innerStyle.getBorderRadius,
      ),
      child: Align(widthFactor: 1, child: child),
    );
  }

  /// Returns the icon widget of the tag, or null when it has none.
  ///
  /// The [iconWidget] is used if set, otherwise [icon] is drawn using the text
  /// color of [innerStyle].
  Widget? getIcon(MyTagStyle innerStyle) {
    if (iconWidget != null) return iconWidget;

    if (icon != null) {
      return RichText(
        overflow: TextOverflow.visible,
        text: TextSpan(
          text: String.fromCharCode(icon!.codePoint),
          style: TextStyle(
            inherit: false,
            color: innerStyle.textColor,
            height: 1,
            fontSize: _getIconSize(),
            fontFamily: icon!.fontFamily,
            package: icon!.fontPackage,
          ),
        ),
      );
    }
    return null;
  }

  MyTagStyle _getInnerStyle(BuildContext context) {
    if (style != null) return style!;

    if (!enable) {
      return MyTagStyle.generateDisableSelectStyle(context, isOutline, shape);
    }

    return isOutline
        ? MyTagStyle.generateOutlineStyleByTheme(context, theme, shape)
        : MyTagStyle.generateFillStyleByTheme(context, theme, shape);
  }

  TextStyle? _getFont(BuildContext context) {
    switch (size) {
      case MyTagSize.extraLarge:
        return context.textTheme.bodyMedium;
      case MyTagSize.large:
        return context.textTheme.bodyMedium;
      case MyTagSize.small:
        return context.textTheme.labelMedium;
      case MyTagSize.medium:
      case MyTagSize.custom:
        return context.textTheme.bodySmall;
    }
  }

  EdgeInsets _getPadding(double border) {
    var hPadding = 0.0;
    var vPadding = 0.0;
    switch (size) {
      case MyTagSize.extraLarge:
        hPadding = 16;
        vPadding = 9;
      case MyTagSize.large:
        hPadding = 8;
        vPadding = 3;
      case MyTagSize.medium:
        hPadding = 8;
        vPadding = 2;
      case MyTagSize.small:
        hPadding = 6;
        vPadding = 2;
      case MyTagSize.custom:
        return EdgeInsets.zero;
    }

    if (hPadding >= border) {
      hPadding = hPadding - border;
    } else {
      hPadding = 0;
    }

    if (vPadding >= border) {
      vPadding = vPadding - border;
    } else {
      vPadding = 0;
    }

    return EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding);
  }

  double _getIconSize() {
    switch (size) {
      case MyTagSize.extraLarge:
        return 16;
      case MyTagSize.large:
        return 16;
      case MyTagSize.medium:
        return 14;
      case MyTagSize.small:
        return 12;
      case MyTagSize.custom:
        return 14;
    }
  }
}
