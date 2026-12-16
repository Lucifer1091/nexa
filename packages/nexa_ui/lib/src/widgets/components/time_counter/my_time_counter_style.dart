import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The direction in which a [MyTimeCounter] counts.
enum MyTimeCounterDirection {
  /// The counter counts down from the time to zero.
  down,

  /// The counter counts up from zero to the time.
  up,
}

/// The size of a [MyTimeCounter].
enum MyTimeCounterSize {
  /// A small counter.
  small,

  /// A medium counter.
  medium,

  /// A large counter.
  large,
}

/// The look of the time boxes of a [MyTimeCounter].
enum MyTimeCounterTheme {
  /// Plain text without a box.
  defaultTheme,

  /// Each number sits in a circle.
  round,

  /// Each number sits in a rounded square.
  square,
}

/// The sizes, colors and spacing used to draw a [MyTimeCounter].
///
/// Use [MyTimeCounterStyle.generateStyle] to derive a style from the theme.
class MyTimeCounterStyle {
  /// Creates a [MyTimeCounterStyle] from explicit values.
  MyTimeCounterStyle({
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.decoration,
    this.fontSize,
    this.fontHeight,
    this.fontWeight,
    this.color,
    this.splitFontSize,
    this.splitFontHeight,
    this.splitFontWeight,
    this.splitColor,
    this.space,
  });

  /// Creates the style for [size] and [theme] from the current theme.
  ///
  /// When [splitWithUnit] is true the separators use the muted foreground
  /// color.
  MyTimeCounterStyle.generateStyle(
    BuildContext context, {
    MyTimeCounterSize? size,
    MyTimeCounterTheme? theme,
    bool? splitWithUnit,
  }) {
    late TextStyle? font;
    switch (size ?? MyTimeCounterSize.medium) {
      case MyTimeCounterSize.small:
        if (theme == MyTimeCounterTheme.defaultTheme) {
          width = height = null;
          font = context.textTheme.bodyMedium;
          fontSize = splitFontSize = font.fontSize ?? 14;
          fontHeight = splitFontHeight = font.height ?? (22 / fontSize!);
        } else {
          width = height = 20;
          font = context.textTheme.bodySmall;
          fontSize = splitFontSize = font.fontSize ?? 12;
          fontHeight = splitFontHeight = null;
        }
        space = 2;
      case MyTimeCounterSize.medium:
        if (theme == MyTimeCounterTheme.defaultTheme) {
          width = height = null;
          font = context.textTheme.bodyLarge;
          fontSize = splitFontSize = font.fontSize ?? 16;
          fontHeight = splitFontHeight = font.height ?? (24 / fontSize!);
        } else {
          width = height = 24;
          font = context.textTheme.bodyMedium;
          fontSize = splitFontSize = font.fontSize ?? 14;
          fontHeight = splitFontHeight = null;
        }
        space = 4;
      case MyTimeCounterSize.large:
        if (theme == MyTimeCounterTheme.defaultTheme) {
          width = height = null;
          font = context.textTheme.titleSmall;
          fontSize = splitFontSize = font.fontSize ?? 18;
          fontHeight = splitFontHeight = font.height ?? (26 / fontSize!);
        } else {
          width = height = 28;
          font = context.textTheme.bodyLarge;
          fontSize = splitFontSize = font.fontSize ?? 16;
          fontHeight = splitFontHeight = null;
        }
        space = 6;
    }

    switch (theme ?? MyTimeCounterTheme.defaultTheme) {
      case MyTimeCounterTheme.round:
        decoration = BoxDecoration(
          shape: BoxShape.circle,
          color: context.colorScheme.destructive,
        );
        color = context.colorScheme.destructiveForeground;
        splitColor = context.colorScheme.destructive;
      case MyTimeCounterTheme.square:
        decoration = BoxDecoration(
          borderRadius: MyBorderRadius.small,
          color: context.colorScheme.destructive,
        );
        color = context.colorScheme.destructiveForeground;
        splitColor = context.colorScheme.destructive;
      case MyTimeCounterTheme.defaultTheme:
        decoration = null;
        color = splitColor = context.colorScheme.foreground;
        width = null;
        height = null;
    }

    if (splitWithUnit ?? false) {
      splitColor = context.colorScheme.mutedForeground;
    }
  }

  /// The width of each number box.
  double? width;

  /// The height of each number box.
  double? height;

  /// The padding of each number box.
  EdgeInsetsGeometry? padding;

  /// The margin of each number box.
  EdgeInsetsGeometry? margin;

  /// The decoration of each number box.
  BoxDecoration? decoration;

  /// The font size of the numbers.
  double? fontSize;

  /// The line height of the numbers as a multiple of the font size.
  double? fontHeight;

  /// The font weight of the numbers.
  FontWeight? fontWeight;

  /// The color of the numbers.
  Color? color;

  /// The font size of the separators.
  double? splitFontSize;

  /// The line height of the separators as a multiple of the font size.
  double? splitFontHeight;

  /// The font weight of the separators.
  FontWeight? splitFontWeight;

  /// The color of the separators.
  Color? splitColor;

  /// The horizontal space around each separator.
  double? space;
}
