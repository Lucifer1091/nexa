import 'dart:ui' as ui show TextHeightBehavior;

import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// A [Text] that is styled from the theme and takes common style options as
/// flat parameters.
///
/// The effective style is the theme body style, merged with the inherited
/// [DefaultTextStyle], then the flat parameters such as [textColor], then
/// [style]. Nothing is shown when neither text nor a span is given.
///
/// ```dart
/// const MyText('Hello', fontWeight: FontWeight.w600, maxLines: 1)
/// ```
class MyText extends StatelessWidget {
  /// Creates a [MyText] that shows [text].
  const MyText(
    this.text, {
    this.fontSize,
    this.fontWeight,
    this.fontFamily,
    this.textColor,
    this.isTextThrough = false,
    this.lineThroughColor,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.backgroundColor,
    this.selectionColor,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    super.key,
  }) : textSpan = null;

  /// Creates a [MyText] that shows the rich [textSpan].
  const MyText.rich(
    this.textSpan, {
    this.fontSize,
    this.fontWeight,
    this.fontFamily,
    this.textColor,
    this.isTextThrough = false,
    this.lineThroughColor,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.backgroundColor,
    this.selectionColor,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    super.key,
  }) : text = null;

  /// The font size in logical pixels.
  final double? fontSize;

  /// The font weight.
  final FontWeight? fontWeight;

  /// The font family.
  final String? fontFamily;

  /// The color of the text.
  final Color? textColor;

  /// Whether the text is struck through.
  ///
  /// Defaults to false.
  final bool isTextThrough;

  /// The color of the strike-through line, used when [isTextThrough] is true.
  final Color? lineThroughColor;

  /// The text style that is merged over the flat style parameters.
  final TextStyle? style;

  /// The text to display, null when created with [MyText.rich].
  final String? text;

  /// The strut style that sets the minimum line height.
  final StrutStyle? strutStyle;

  /// How the text is aligned horizontally.
  final TextAlign? textAlign;

  /// The text direction.
  ///
  /// Defaults to the ambient directionality.
  final TextDirection? textDirection;

  /// The background color behind the text.
  ///
  /// A background color on [style] takes precedence.
  final Color? backgroundColor;

  /// The color of the text selection highlight.
  final Color? selectionColor;

  /// The locale used to choose among glyph variants.
  final Locale? locale;

  /// Whether the text wraps at soft line breaks.
  ///
  /// Defaults to true.
  final bool? softWrap;

  /// How visual overflow is handled.
  final TextOverflow? overflow;

  /// A linear text scale factor.
  ///
  /// When null the ambient [TextScaler] (from [MediaQuery], which carries the
  /// user's accessibility text size) is used.
  final double? textScaler;

  /// The maximum number of lines the text may span.
  final int? maxLines;

  /// An alternative semantics label for the text.
  final String? semanticsLabel;

  /// Whether the line width is that of the longest line or of the parent.
  final TextWidthBasis? textWidthBasis;

  /// How the paragraph height is applied to the first and last line.
  final ui.TextHeightBehavior? textHeightBehavior;

  /// The rich text to display, null when created with the default constructor.
  final MyTextSpan? textSpan;

  @override
  Widget build(BuildContext context) {
    final bgColor = style?.backgroundColor ?? backgroundColor;

    if (text == null && textSpan == null) {
      return const SizedBox.shrink();
    }

    final textWidget = _getRawText(context: context);

    if (bgColor == null) return textWidget;

    return ColoredBox(color: bgColor, child: textWidget);
  }

  Text _getRawText({required BuildContext context, TextStyle? textStyle}) {
    final effectiveTextStyle = textStyle ?? _getTextStyle(context);

    if (textSpan == null) {
      return Text(
        text!,
        key: key,
        style: effectiveTextStyle,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler != null ? TextScaler.linear(textScaler!) : null,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );
    } else {
      return Text.rich(
        textSpan!,
        style: effectiveTextStyle,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler != null ? TextScaler.linear(textScaler!) : null,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );
    }
  }

  TextStyle _getTextStyle(BuildContext context) {
    final defaults = context.textTheme.bodyMedium;
    final baseStyle = defaults.copyWith(color: context.colorScheme.foreground);
    final inheritedStyle = DefaultTextStyle.of(context).style;
    final parameterStyle = TextStyle(
      overflow: overflow,
      color: textColor,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontFamily: fontFamily,
      decoration: isTextThrough ? TextDecoration.lineThrough : null,
      decorationColor: isTextThrough ? lineThroughColor : null,
    );

    return baseStyle.merge(inheritedStyle).merge(parameterStyle).merge(style);
  }
}

/// Extension of TextSpan, flattens some parameters in TextStyle.
class MyTextSpan extends TextSpan {
  /// Creates a [MyTextSpan] with flat style parameters.
  ///
  /// The style is the theme body style from [context], when given, merged with
  /// the flat parameters and then [style].
  MyTextSpan({
    BuildContext? context,
    double? fontSize,
    FontWeight? fontWeight,
    String? fontFamily,
    Color? textColor,
    bool isTextThrough = false,
    Color? lineThroughColor,
    super.text,
    super.children,
    TextStyle? style,
    super.recognizer,
    super.mouseCursor,
    super.onEnter,
    super.onExit,
    super.semanticsLabel,
  }) : super(
         style: _getTextStyle(
           context,
           style,
           fontSize,
           fontWeight,
           fontFamily,
           textColor,
           isTextThrough,
           lineThroughColor,
         ),
       );

  static TextStyle _getTextStyle(
    BuildContext? context,
    TextStyle? style,
    double? fontSize,
    FontWeight? fontWeight,
    String? fontFamily,
    Color? textColor,
    bool isTextThrough,
    Color? lineThroughColor,
  ) {
    final defaults =
        context?.textTheme.bodyMedium ?? MyTypography.geist().bodyMedium;
    final baseStyle = defaults.copyWith(color: context?.colorScheme.foreground);
    final inheritedStyle = context == null
        ? null
        : DefaultTextStyle.of(context).style;
    final parameterStyle = TextStyle(
      color: textColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontFamily: fontFamily,
      decoration: isTextThrough ? TextDecoration.lineThrough : null,
      decorationColor: isTextThrough ? lineThroughColor : null,
    );

    return baseStyle.merge(inheritedStyle).merge(parameterStyle).merge(style);
  }
}
