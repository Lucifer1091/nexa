import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The colors, text styles and spacing used by [MyCell] and [MyCellGroup].
class MyCellStyle {
  /// Creates a style from the given values.
  ///
  /// When [context] is non-null, the style is filled with the theme defaults
  /// (see [defaultStyle]) after the given values are assigned, replacing them.
  MyCellStyle({
    this.context,
    this.leadingIconColor,
    this.trailingIconColor,
    this.titleStyle,
    this.requiredStyle,
    this.descriptionStyle,
    this.noteStyle,
    this.arrowColor,
    this.borderedColor,
    this.groupBorderedColor,
    this.backgroundColor,
    this.hoverColor,
    this.groupTitleStyle,
    this.padding,
    this.cardBorderRadius,
    this.cardPadding,
    this.titlePadding,
    this.titleBackgroundColor,
  }) {
    if (context != null) defaultStyle(context!);
  }

  /// Creates a style filled with the theme defaults of [context].
  MyCellStyle.style(BuildContext context) {
    defaultStyle(context);
  }

  /// The build context used to resolve the theme defaults.
  BuildContext? context;

  /// The color of the leading icon.
  Color? leadingIconColor;

  /// The color of the trailing icon.
  Color? trailingIconColor;

  /// The text style of the cell title.
  TextStyle? titleStyle;

  /// The text style of the asterisk shown for required cells.
  TextStyle? requiredStyle;

  /// The text style of the cell description.
  TextStyle? descriptionStyle;

  /// The text style of the cell note.
  TextStyle? noteStyle;

  /// The color of the trailing chevron.
  Color? arrowColor;

  /// The color of the separators and of a cell's bottom border.
  Color? borderedColor;

  /// The color of the outline drawn around a [MyCellGroup].
  Color? groupBorderedColor;

  /// The background color of a cell.
  Color? backgroundColor;

  /// The background color of a cell while hovered or pressed.
  Color? hoverColor;

  /// The text style of the group title.
  TextStyle? groupTitleStyle;

  /// The padding inside a cell.
  EdgeInsetsGeometry? padding;

  /// The corner radius of a group using [MyCellGroupTheme.card].
  BorderRadius? cardBorderRadius;

  /// The horizontal padding of a group using [MyCellGroupTheme.card].
  EdgeInsetsGeometry? cardPadding;

  /// The padding around the group title.
  EdgeInsetsGeometry? titlePadding;

  /// The background color behind the group title.
  Color? titleBackgroundColor;

  /// Assigns the theme-derived defaults of [context] to every property.
  void defaultStyle(BuildContext context) {
    backgroundColor = context.colorScheme.background;
    hoverColor = context.colorScheme.muted.scaleAlpha(0.8);
    leadingIconColor = context.colorScheme.primary;
    trailingIconColor = context.colorScheme.primary;
    titleStyle = context.textTheme.bodyLarge.copyWith(
      color: context.colorScheme.foreground,
    );
    requiredStyle = titleStyle?.copyWith(
      color: context.colorScheme.destructive,
    );
    descriptionStyle = context.textTheme.bodyMedium.copyWith(
      color: context.colorScheme.mutedForeground,
    );
    noteStyle = titleStyle!.copyWith(
      color: context.colorScheme.mutedForeground,
    );
    arrowColor = context.colorScheme.mutedForeground;
    groupBorderedColor = context.colorScheme.border;
    borderedColor = context.colorScheme.border;
    groupTitleStyle = context.textTheme.titleLarge.copyWith(
      color: context.colorScheme.foreground,
      fontWeight: FontWeight.w600,
    );
    padding = const EdgeInsets.all(16);
    cardBorderRadius = MyBorderRadius.large;
    cardPadding = const EdgeInsets.symmetric(horizontal: 16);
    titlePadding = const EdgeInsetsDirectional.only(
      start: 16,
      end: 16,
      top: 24,
      bottom: 8,
    );
    titleBackgroundColor = const Color.fromARGB(0, 184, 157, 157);
  }

  /// Returns a copy of this style with the given values replaced.
  MyCellStyle copyWith({
    BuildContext? context,
    Color? leadingIconColor,
    Color? trailingIconColor,
    TextStyle? titleStyle,
    TextStyle? requiredStyle,
    TextStyle? descriptionStyle,
    TextStyle? noteStyle,
    Color? arrowColor,
    Color? borderedColor,
    Color? groupBorderedColor,
    Color? backgroundColor,
    Color? hoverColor,
    TextStyle? groupTitleStyle,
    EdgeInsetsGeometry? padding,
    BorderRadius? cardBorderRadius,
    EdgeInsetsGeometry? cardPadding,
    EdgeInsetsGeometry? titlePadding,
    Color? titleBackgroundColor,
  }) {
    return MyCellStyle(
      context: context ?? this.context,
      leadingIconColor: leadingIconColor ?? this.leadingIconColor,
      trailingIconColor: trailingIconColor ?? this.trailingIconColor,
      titleStyle: titleStyle ?? this.titleStyle,
      requiredStyle: requiredStyle ?? this.requiredStyle,
      descriptionStyle: descriptionStyle ?? this.descriptionStyle,
      noteStyle: noteStyle ?? this.noteStyle,
      arrowColor: arrowColor ?? this.arrowColor,
      borderedColor: borderedColor ?? this.borderedColor,
      groupBorderedColor: groupBorderedColor ?? this.groupBorderedColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      hoverColor: hoverColor ?? this.hoverColor,
      groupTitleStyle: groupTitleStyle ?? this.groupTitleStyle,
      padding: padding ?? this.padding,
      cardBorderRadius: cardBorderRadius ?? this.cardBorderRadius,
      cardPadding: cardPadding ?? this.cardPadding,
      titlePadding: titlePadding ?? this.titlePadding,
      titleBackgroundColor: titleBackgroundColor ?? this.titleBackgroundColor,
    );
  }
}
