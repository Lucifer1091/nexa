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
    this.leftIconColor,
    this.rightIconColor,
    this.padding,
  });

  /// Creates the style of [theme] for the brightness of [context].
  ///
  /// A null [theme] is treated like [MyNoticeBarTheme.info].
  MyNoticeBarStyle.generateTheme({
    required this.context,
    MyNoticeBarTheme? theme = MyNoticeBarTheme.info,
  }) {
    rightIconColor = context.colorScheme.secondaryForeground;

    switch (theme) {
      case MyNoticeBarTheme.warning:
        if (context.colorScheme.brightness == Brightness.dark) {
          leftIconColor = MyColors.warning.shade50;
          backgroundColor = MyColors.warning.shade900;
        } else {
          leftIconColor = MyColors.warning;
          backgroundColor = MyColors.warning.shade50;
        }
      case MyNoticeBarTheme.error:
        if (context.colorScheme.brightness == Brightness.dark) {
          leftIconColor = MyColors.error.shade50;
          backgroundColor = MyColors.error.shade700;
        } else {
          leftIconColor = MyColors.error.shade500;
          backgroundColor = MyColors.error.shade50;
        }
      case MyNoticeBarTheme.success:
        if (context.colorScheme.brightness == Brightness.dark) {
          leftIconColor = MyColors.green.shade50;
          backgroundColor = MyColors.green.shade900;
        } else {
          leftIconColor = MyColors.green.shade600;
          backgroundColor = MyColors.green.shade50;
        }
      case MyNoticeBarTheme.info:
      case null:
        if (context.colorScheme.brightness == Brightness.dark) {
          leftIconColor = MyColors.blue.shade50;
          backgroundColor = MyColors.blue.shade900;
        } else {
          leftIconColor = MyColors.blue;
          backgroundColor = MyColors.blue.shade50;
        }
    }
  }

  /// The context used to resolve theme colors and text styles.
  BuildContext context;

  /// The background color of the bar.
  Color? backgroundColor;

  /// The color of the icon before the content.
  Color? leftIconColor;

  /// The color of the icon after the content.
  Color? rightIconColor;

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
      const EdgeInsets.only(top: 13, bottom: 13, left: 16, right: 12);

  /// The text style to use, which is [textStyle] or the default.
  TextStyle get getTextStyle =>
      textStyle ??
      context.textTheme.bodyMedium.copyWith(
        color: context.colorScheme.foreground,
      );
}
