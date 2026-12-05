import 'package:flutter/widgets.dart';

import 'package:nexa_theme/nexa_theme.dart';

import '../common/my_border.dart';
import '../common/my_decoration.dart';

/// Lays out a label, [child], description and error message in a column.
///
/// The label, description and error styles come from [decoration] and fall
/// back to the theme.
class MyInputDecorator extends StatelessWidget {
  /// Creates a [MyInputDecorator].
  const MyInputDecorator({
    super.key,
    this.child,
    this.label,
    this.error,
    this.description,
    this.decoration,
  });

  /// The input widget shown below the label.
  final Widget? child;

  /// The widget shown above [child], usually a label text.
  final Widget? label;

  /// The widget shown below [child] when there is an error.
  final Widget? error;

  /// The widget shown below [child] to describe it.
  final Widget? description;

  /// The decoration that supplies the styles, paddings and error state.
  ///
  /// Defaults to a border of the theme border color.
  final MyDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    final theme = MyTheme.of(context);
    final effectiveDecoration =
        decoration ??
        MyDecoration(border: MyBorder.all(color: theme.colorScheme.border));

    final hasError = effectiveDecoration.hasError ?? false;

    final defaultErrorStyle = theme.typography.bodyMedium.copyWith(
      fontWeight: FontWeight.w500,
      color: theme.colorScheme.destructive,
    );

    final defaultLabelStyle = theme.typography.bodyMedium.copyWith(
      fontWeight: FontWeight.w500,
      color: theme.colorScheme.foreground,
    );

    final effectiveErrorStyle =
        effectiveDecoration.errorStyle ?? defaultErrorStyle;

    final effectiveLabelStyle = switch (hasError) {
      true => effectiveDecoration.errorLabelStyle ?? defaultErrorStyle,
      false => effectiveDecoration.labelStyle ?? defaultLabelStyle,
    };

    final effectiveDescriptionStyle =
        (effectiveDecoration.descriptionStyle ?? theme.typography.bodyMedium)
            .fallback(color: theme.colorScheme.mutedForeground);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding:
                effectiveDecoration.labelPadding ??
                const EdgeInsets.only(bottom: 8),
            child: DefaultTextStyle(style: effectiveLabelStyle, child: label!),
          ),
        ?child,
        if (description != null)
          Padding(
            padding:
                effectiveDecoration.descriptionPadding ??
                const EdgeInsets.only(top: 8),
            child: DefaultTextStyle(
              style: effectiveDescriptionStyle,
              child: description!,
            ),
          ),
        if (error != null)
          Padding(
            padding:
                effectiveDecoration.errorPadding ??
                const EdgeInsets.only(top: 8),
            child: DefaultTextStyle(style: effectiveErrorStyle, child: error!),
          ),
      ],
    );
  }
}

/// Adds [fallback] to [TextStyle].
extension TextStyleExtension on TextStyle {
  /// Returns a new TextStyle where any null property is replaced by the
  /// corresponding property if passed as a parameter. If both are null, the
  /// property remains null.
  TextStyle fallback({
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    TextLeadingDistribution? leadingDistribution,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<FontFeature>? fontFeatures,
    List<FontVariation>? fontVariations,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
    String? debugLabel,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    TextOverflow? overflow,
  }) {
    T? fallback<T>(T? currentValue, T? newValue) {
      return currentValue == null && newValue != null ? newValue : currentValue;
    }

    return TextStyle(
      color: fallback(this.color, color),
      backgroundColor: fallback(this.backgroundColor, backgroundColor),
      fontSize: fallback(this.fontSize, fontSize),
      fontWeight: fallback(this.fontWeight, fontWeight),
      fontStyle: fallback(this.fontStyle, fontStyle),
      letterSpacing: fallback(this.letterSpacing, letterSpacing),
      wordSpacing: fallback(this.wordSpacing, wordSpacing),
      textBaseline: fallback(this.textBaseline, textBaseline),
      height: fallback(this.height, height),
      leadingDistribution: fallback(
        this.leadingDistribution,
        leadingDistribution,
      ),
      locale: fallback(this.locale, locale),
      foreground: fallback(this.foreground, foreground),
      background: fallback(this.background, background),
      shadows: fallback(this.shadows, shadows),
      fontFeatures: fallback(this.fontFeatures, fontFeatures),
      fontVariations: fallback(this.fontVariations, fontVariations),
      decoration: fallback(this.decoration, decoration),
      decorationColor: fallback(this.decorationColor, decorationColor),
      decorationStyle: fallback(this.decorationStyle, decorationStyle),
      decorationThickness: fallback(
        this.decorationThickness,
        decorationThickness,
      ),
      debugLabel: fallback(this.debugLabel, debugLabel),
      fontFamily: fallback(this.fontFamily, fontFamily),
      fontFamilyFallback: fallback(this.fontFamilyFallback, fontFamilyFallback),
      overflow: fallback(this.overflow, overflow),
    );
  }
}
