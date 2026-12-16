import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The color theme of a tag.
enum MyTagTheme {
  /// A neutral tag.
  defaults,

  /// A tag in the primary color.
  primary,

  /// A tag in the warning color.
  warning,

  /// A tag in the destructive color.
  danger,

  /// A tag in the success color.
  success,
}

/// The size of a tag.
enum MyTagSize {
  /// A small tag with a 12 pixel icon.
  small,

  /// A medium tag with a 14 pixel icon.
  medium,

  /// A large tag with a 16 pixel icon.
  large,

  /// An extra large tag with a 16 pixel icon and generous padding.
  extraLarge,

  /// A tag without padding, for custom layouts.
  custom,
}

/// The corner shape of a tag.
enum MyTagShape {
  /// Slightly rounded corners.
  square,

  /// Fully rounded corners.
  round,

  /// A tag with rounded corners on the reading-end side only (the right in
  /// left-to-right layouts, the left in right-to-left layouts).
  mark,
}

/// The colors, text style and shape that a [MyTag] is drawn with.
///
/// Use the named constructors to generate a style from the theme.
class MyTagStyle {
  /// Creates a [MyTagStyle] from explicit values.
  MyTagStyle({
    required this.context,
    this.textColor,
    this.backgroundColor,
    this.style,
    this.fontWeight,
    this.border = 0,
    this.borderColor,
    this.borderRadius,
  });

  /// Creates a filled style for [theme] and [shape].
  ///
  /// The tag is filled with the color of [theme], or a neutral color when
  /// [theme] is null or [MyTagTheme.defaults].
  MyTagStyle.generateFillStyleByTheme(
    this.context,
    MyTagTheme? theme,
    MyTagShape shape,
  ) {
    switch (theme) {
      case MyTagTheme.primary:
        textColor = Colors.white;
        backgroundColor = context.colorScheme.primary;
      case MyTagTheme.warning:
        textColor = Colors.white;
        backgroundColor = MyColors.warning;
      case MyTagTheme.danger:
        textColor = Colors.white;
        backgroundColor = context.colorScheme.destructive;
      case MyTagTheme.success:
        textColor = Colors.white;
        backgroundColor = MyColors.success;
      case MyTagTheme.defaults:
      case null:
        textColor = context.colorScheme.secondaryForeground;
        backgroundColor = context.colorScheme.secondary;
    }

    switch (shape) {
      case MyTagShape.square:
        borderRadius = MyBorderRadius.small;
      case MyTagShape.round:
        borderRadius = MyBorderRadius.round;
      case MyTagShape.mark:
        borderRadius = BorderRadiusDirectional.only(
          topEnd: MyRadi.round,
          bottomEnd: MyRadi.round,
        );
    }

    borderColor = backgroundColor;
  }

  /// Creates an outlined style for [theme] and [shape].
  ///
  /// The tag has a one pixel border and text in the color of [theme].
  MyTagStyle.generateOutlineStyleByTheme(
    this.context,
    MyTagTheme? theme,
    MyTagShape shape,
  ) {
    switch (theme) {
      case MyTagTheme.primary:
        borderColor = context.colorScheme.primary;
        textColor = context.colorScheme.primary;
        backgroundColor = context.colorScheme.background;
      case MyTagTheme.warning:
        borderColor = MyColors.warning;
        textColor = MyColors.warning;
        backgroundColor = context.colorScheme.background;
      case MyTagTheme.danger:
        borderColor = context.colorScheme.destructive;
        textColor = context.colorScheme.destructive;
        backgroundColor = context.colorScheme.background;
      case MyTagTheme.success:
        borderColor = MyColors.success;
        textColor = MyColors.success;
        backgroundColor = context.colorScheme.background;
      case MyTagTheme.defaults:
      case null:
        borderColor = context.colorScheme.border;
        textColor = context.colorScheme.foreground;
        backgroundColor = context.colorScheme.background;
    }

    switch (shape) {
      case MyTagShape.square:
        borderRadius = MyBorderRadius.small;
      case MyTagShape.round:
        borderRadius = MyBorderRadius.round;
      case MyTagShape.mark:
        borderRadius = BorderRadiusDirectional.only(
          topEnd: MyRadi.round,
          bottomEnd: MyRadi.round,
        );
    }

    border = 1;
  }

  /// Creates the style of a disabled tag with the given [shape].
  ///
  /// The tag has a border when [isOutline] is true.
  MyTagStyle.generateDisableSelectStyle(
    this.context,
    bool isOutline,
    MyTagShape shape,
  ) {
    borderColor = context.colorScheme.muted;
    textColor = context.colorScheme.mutedForeground;
    backgroundColor = context.colorScheme.muted;

    switch (shape) {
      case MyTagShape.square:
        borderRadius = MyBorderRadius.small;
      case MyTagShape.round:
        borderRadius = MyBorderRadius.round;
      case MyTagShape.mark:
        borderRadius = BorderRadiusDirectional.only(
          topEnd: MyRadi.round,
          bottomEnd: MyRadi.round,
        );
    }
    border = isOutline ? 1 : 0;
  }

  /// The context used to look up theme colors.
  BuildContext context;

  /// The color of the text.
  Color? textColor;

  /// The background color.
  Color? backgroundColor;

  /// The color of the border.
  Color? borderColor;

  /// The corner radius.
  BorderRadiusGeometry? borderRadius;

  /// The text style of the label.
  TextStyle? style;

  /// The font weight of the label.
  FontWeight? fontWeight;

  /// The width of the border in logical pixels.
  double border = 0;

  /// The [textColor], or white when it is null.
  Color get getTextColor => textColor ?? Colors.white;

  /// The [backgroundColor], or the theme primary color when it is null.
  Color get getBackgroundColor =>
      backgroundColor ?? context.colorScheme.primary;

  /// The [borderColor], or transparent when it is null.
  Color get getBorderColor => borderColor ?? Colors.transparent;

  /// The [borderRadius], or square corners when it is null.
  BorderRadiusGeometry get getBorderRadius =>
      borderRadius ?? BorderRadius.circular(0);
}
