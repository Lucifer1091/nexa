import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The themed color styles of a [MyNoticeBar].
enum MyNoticeBarTheme {
  /// A blue informational style.
  info,

  /// A green success style.
  success,

  /// A warning style.
  warning,

  /// A red error style.
  error,
}

/// The colors, text style and padding of a [MyNoticeBar].
///
/// Use [MyNoticeBarStyle.generateTheme] to get the style of a
/// [MyNoticeBarTheme], or the default constructor for fully custom values.
/// Values left null fall back to themed defaults where a getter exists.
class MyNoticeBarStyle {
  /// Creates a style from explicit values.
  MyNoticeBarStyle({
    required this.context,
    this.backgroundColor,
    this.textStyle,
    this.leadingIconColor,
    this.trailingIconColor,
    this.padding,
  });

  /// Creates the style of [theme] for the brightness of [context].
  ///
  /// A null [theme] is treated like [MyNoticeBarTheme.info].
  MyNoticeBarStyle.generateTheme({
    required this.context,
    MyNoticeBarTheme? theme = MyNoticeBarTheme.info,
  }) {
    trailingIconColor = context.colorScheme.secondaryForeground;

    switch (theme) {
      case MyNoticeBarTheme.warning:
        if (context.colorScheme.brightness == Brightness.dark) {
          leadingIconColor = MyColors.warning.shade50;
          backgroundColor = MyColors.warning.shade900;
        } else {
          leadingIconColor = MyColors.warning;
          backgroundColor = MyColors.warning.shade50;
        }
      case MyNoticeBarTheme.error:
        if (context.colorScheme.brightness == Brightness.dark) {
          leadingIconColor = MyColors.error.shade50;
          backgroundColor = MyColors.error.shade700;
        } else {
          leadingIconColor = MyColors.error.shade500;
          backgroundColor = MyColors.error.shade50;
        }
      case MyNoticeBarTheme.success:
        if (context.colorScheme.brightness == Brightness.dark) {
          leadingIconColor = MyColors.green.shade50;
          backgroundColor = MyColors.green.shade900;
        } else {
          leadingIconColor = MyColors.green.shade600;
          backgroundColor = MyColors.green.shade50;
        }
      case MyNoticeBarTheme.info:
      case null:
        if (context.colorScheme.brightness == Brightness.dark) {
          leadingIconColor = MyColors.blue.shade50;
          backgroundColor = MyColors.blue.shade900;
        } else {
          leadingIconColor = MyColors.blue;
          backgroundColor = MyColors.blue.shade50;
        }
    }
  }

  /// The context used to resolve theme colors and text styles.
  BuildContext context;

  /// The background color of the bar.
  Color? backgroundColor;

  /// The color of the icon before the content (at the reading start).
  Color? leadingIconColor;

  /// The color of the icon after the content (at the reading end).
  Color? trailingIconColor;

  /// The padding inside the bar.
  ///
  /// If null, [getPadding] returns 13 at the top and bottom, 16 at the start
  /// and 12 at the end.
  EdgeInsetsGeometry? padding;

  /// The text style of the content.
  ///
  /// If null, [getTextStyle] returns the theme's body style in the foreground
  /// color.
  TextStyle? textStyle;

  /// The padding to use, which is [padding] or the default.
  EdgeInsetsGeometry get getPadding =>
      padding ??
      const EdgeInsetsDirectional.only(top: 13, bottom: 13, start: 16, end: 12);

  /// The text style to use, which is [textStyle] or the default.
  TextStyle get getTextStyle =>
      textStyle ??
      context.textTheme.bodyMedium.copyWith(
        color: context.colorScheme.foreground,
      );
}
