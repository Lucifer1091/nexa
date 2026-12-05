import 'package:flutter/widgets.dart';

import './my_border.dart';

/// Describes the borders, text styles and background of a decorated widget.
///
/// A primary border is drawn around the child, while the secondary borders are
/// drawn outward from it (used for focus rings). Each border has a normal,
/// focused and error variant. Use [merge] to layer one decoration over another
/// and [MyDecoration.none] to remove all borders.
@immutable
class MyDecoration {
  /// Creates a [MyDecoration].
  ///
  /// [canMerge] controls whether another decoration may be merged into this one
  /// (see [merge]).
  const MyDecoration({
    this._canMerge = true,
    this.border,
    this.focusedBorder,
    this.errorBorder,
    this.secondaryBorder,
    this.secondaryFocusedBorder,
    this.secondaryErrorBorder,
    this.labelStyle,
    this.errorLabelStyle,
    this.errorStyle,
    this.descriptionStyle,
    this.labelPadding,
    this.descriptionPadding,
    this.errorPadding,
    this.fallbackToBorder,
    this.color,
    this.image,
    this.shadows,
    this.gradient,
    this.backgroundBlendMode,
    this.shape,
    this.hasError,
    this.fallbackToLabelStyle,
    this.disableSecondaryBorder,
  });

  // Internal flag for merge semantics.
  final bool _canMerge;

  /// Whether [merge] combines another decoration into this one.
  ///
  /// When false on the decoration passed to [merge], that decoration replaces
  /// the
  /// current one completely.
  bool get canMerge => _canMerge;

  /// A decoration without any borders that does not merge with others.
  static const MyDecoration none = MyDecoration(
    canMerge: false,
    border: MyBorder.none,
    focusedBorder: MyBorder.none,
    errorBorder: MyBorder.none,
    secondaryBorder: MyBorder.none,
    secondaryFocusedBorder: MyBorder.none,
    secondaryErrorBorder: MyBorder.none,
  );

  /// The text style of the label.
  final TextStyle? labelStyle;

  /// The text style of the label while [hasError] is true.
  final TextStyle? errorLabelStyle;

  /// The border around the child in its normal state.
  final MyBorder? border;

  /// The border around the child while it is focused.
  final MyBorder? focusedBorder;

  /// The border around the child while [hasError] is true.
  final MyBorder? errorBorder;

  /// The outward border drawn around [border] in the normal state.
  final MyBorder? secondaryBorder;

  /// The outward border drawn around the child while it is focused.
  final MyBorder? secondaryFocusedBorder;

  /// The outward border drawn around the child while [hasError] is true.
  final MyBorder? secondaryErrorBorder;

  /// The text style of the error message.
  final TextStyle? errorStyle;

  /// The text style of the description.
  final TextStyle? descriptionStyle;

  /// The padding around the label.
  final EdgeInsetsGeometry? labelPadding;

  /// The padding around the description.
  final EdgeInsetsGeometry? descriptionPadding;

  /// The padding around the error message.
  final EdgeInsetsGeometry? errorPadding;

  /// The background color.
  final Color? color;

  /// The background image.
  final DecorationImage? image;

  /// The shadows painted behind the child.
  final List<BoxShadow>? shadows;

  /// The background gradient.
  final Gradient? gradient;

  /// The blend mode used to composite the background.
  final BlendMode? backgroundBlendMode;

  /// The shape of the box, rectangle by default.
  final BoxShape? shape;

  /// Whether the decorated widget is in an error state.
  final bool? hasError;

  /// Whether the secondary borders are hidden.
  final bool? disableSecondaryBorder;

  /// Whether to fallback to [border] if no [focusedBorder]/[errorBorder] provided.
  /// Also applies to secondary borders.
  final bool? fallbackToBorder;

  /// Whether to fallback to [labelStyle] if no [errorLabelStyle] provided.
  final bool? fallbackToLabelStyle;

  /// Linearly interpolates between [a] and [b] at position [t].
  ///
  /// Returns null when both are null. Lists and enum-like fields switch from
  /// [a] to
  /// [b] when [t] reaches 0.5.
  static MyDecoration? lerp(MyDecoration? a, MyDecoration? b, double t) {
    if (a == null && b == null) return null;

    return MyDecoration(
      labelStyle: TextStyle.lerp(a?.labelStyle, b?.labelStyle, t),
      errorLabelStyle: TextStyle.lerp(
        a?.errorLabelStyle,
        b?.errorLabelStyle,
        t,
      ),
      border: MyBorder.lerp(a?.border, b?.border, t),
      focusedBorder: MyBorder.lerp(a?.focusedBorder, b?.focusedBorder, t),
      errorBorder: MyBorder.lerp(a?.errorBorder, b?.errorBorder, t),
      secondaryBorder: MyBorder.lerp(a?.secondaryBorder, b?.secondaryBorder, t),
      secondaryFocusedBorder: MyBorder.lerp(
        a?.secondaryFocusedBorder,
        b?.secondaryFocusedBorder,
        t,
      ),
      secondaryErrorBorder: MyBorder.lerp(
        a?.secondaryErrorBorder,
        b?.secondaryErrorBorder,
        t,
      ),
      errorStyle: TextStyle.lerp(a?.errorStyle, b?.errorStyle, t),
      descriptionStyle: TextStyle.lerp(
        a?.descriptionStyle,
        b?.descriptionStyle,
        t,
      ),
      labelPadding: EdgeInsetsGeometry.lerp(
        a?.labelPadding,
        b?.labelPadding,
        t,
      ),
      descriptionPadding: EdgeInsetsGeometry.lerp(
        a?.descriptionPadding,
        b?.descriptionPadding,
        t,
      ),
      errorPadding: EdgeInsetsGeometry.lerp(
        a?.errorPadding,
        b?.errorPadding,
        t,
      ),
      color: Color.lerp(a?.color, b?.color, t),
      image: DecorationImage.lerp(a?.image, b?.image, t),
      // Keep list/enum-ish fields simple to avoid unintended mutations.
      shadows: t < 0.5 ? a?.shadows : b?.shadows,
      gradient: Gradient.lerp(a?.gradient, b?.gradient, t),
      backgroundBlendMode: t < 0.5
          ? a?.backgroundBlendMode
          : b?.backgroundBlendMode,
      shape: t < 0.5 ? a?.shape : b?.shape,
      hasError: t < 0.5 ? a?.hasError : b?.hasError,
      disableSecondaryBorder: t < 0.5
          ? a?.disableSecondaryBorder
          : b?.disableSecondaryBorder,
      fallbackToBorder: t < 0.5 ? a?.fallbackToBorder : b?.fallbackToBorder,
      fallbackToLabelStyle: t < 0.5
          ? a?.fallbackToLabelStyle
          : b?.fallbackToLabelStyle,
    );
  }

  /// Returns a copy with the given fields replaced.
  MyDecoration copyWith({
    TextStyle? labelStyle,
    TextStyle? errorLabelStyle,
    MyBorder? border,
    MyBorder? focusedBorder,
    MyBorder? errorBorder,
    MyBorder? secondaryBorder,
    MyBorder? secondaryFocusedBorder,
    MyBorder? secondaryErrorBorder,
    TextStyle? errorStyle,
    TextStyle? descriptionStyle,
    EdgeInsetsGeometry? labelPadding,
    EdgeInsetsGeometry? descriptionPadding,
    EdgeInsetsGeometry? errorPadding,
    Color? color,
    DecorationImage? image,
    List<BoxShadow>? shadows,
    Gradient? gradient,
    BlendMode? backgroundBlendMode,
    BoxShape? shape,
    bool? hasError,
    bool? disableSecondaryBorder,
    bool? fallbackToBorder,
    bool? fallbackToLabelStyle,
    bool? canMerge, // allow overriding the flag as well
  }) {
    return MyDecoration(
      canMerge: canMerge ?? _canMerge,
      labelStyle: labelStyle ?? this.labelStyle,
      errorLabelStyle: errorLabelStyle ?? this.errorLabelStyle,
      border: border ?? this.border,
      focusedBorder: focusedBorder ?? this.focusedBorder,
      errorBorder: errorBorder ?? this.errorBorder,
      secondaryBorder: secondaryBorder ?? this.secondaryBorder,
      secondaryFocusedBorder:
          secondaryFocusedBorder ?? this.secondaryFocusedBorder,
      secondaryErrorBorder: secondaryErrorBorder ?? this.secondaryErrorBorder,
      errorStyle: errorStyle ?? this.errorStyle,
      descriptionStyle: descriptionStyle ?? this.descriptionStyle,
      labelPadding: labelPadding ?? this.labelPadding,
      descriptionPadding: descriptionPadding ?? this.descriptionPadding,
      errorPadding: errorPadding ?? this.errorPadding,
      color: color ?? this.color,
      image: image ?? this.image,
      shadows: shadows ?? this.shadows,
      gradient: gradient ?? this.gradient,
      backgroundBlendMode: backgroundBlendMode ?? this.backgroundBlendMode,
      shape: shape ?? this.shape,
      hasError: hasError ?? this.hasError,
      disableSecondaryBorder:
          disableSecondaryBorder ?? this.disableSecondaryBorder,
      fallbackToBorder: fallbackToBorder ?? this.fallbackToBorder,
      fallbackToLabelStyle: fallbackToLabelStyle ?? this.fallbackToLabelStyle,
    );
  }

  /// Returns this decoration with the fields of [other] layered on top.
  ///
  /// Text styles and borders are merged, all other fields are replaced by those
  /// of
  /// [other]. Returns this when [other] is null, and [other] when its
  /// [canMerge]
  /// is false.
  MyDecoration merge(MyDecoration? other) {
    if (other == null) return this;
    if (!other.canMerge) return other;

    return copyWith(
      labelStyle: labelStyle?.merge(other.labelStyle) ?? other.labelStyle,
      errorLabelStyle:
          errorLabelStyle?.merge(other.errorLabelStyle) ??
          other.errorLabelStyle,
      border: border?.merge(other.border) ?? other.border,
      focusedBorder:
          focusedBorder?.merge(other.focusedBorder) ?? other.focusedBorder,
      errorBorder: errorBorder?.merge(other.errorBorder) ?? other.errorBorder,
      secondaryBorder:
          secondaryBorder?.merge(other.secondaryBorder) ??
          other.secondaryBorder,
      secondaryFocusedBorder:
          secondaryFocusedBorder?.merge(other.secondaryFocusedBorder) ??
          other.secondaryFocusedBorder,
      secondaryErrorBorder:
          secondaryErrorBorder?.merge(other.secondaryErrorBorder) ??
          other.secondaryErrorBorder,
      errorStyle: errorStyle?.merge(other.errorStyle) ?? other.errorStyle,
      descriptionStyle:
          descriptionStyle?.merge(other.descriptionStyle) ??
          other.descriptionStyle,
      labelPadding: other.labelPadding,
      descriptionPadding: other.descriptionPadding,
      errorPadding: other.errorPadding,
      color: other.color,
      image: other.image,
      shadows: other.shadows,
      gradient: other.gradient,
      backgroundBlendMode: other.backgroundBlendMode,
      shape: other.shape,
      hasError: other.hasError,
      disableSecondaryBorder: other.disableSecondaryBorder,
      fallbackToBorder: other.fallbackToBorder,
      fallbackToLabelStyle: other.fallbackToLabelStyle,
      canMerge: _canMerge, // preserve current's canMerge unless explicitly set
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;

    return other is MyDecoration &&
        other.labelStyle == labelStyle &&
        other.errorLabelStyle == errorLabelStyle &&
        other.border == border &&
        other.focusedBorder == focusedBorder &&
        other.errorBorder == errorBorder &&
        other.secondaryBorder == secondaryBorder &&
        other.secondaryFocusedBorder == secondaryFocusedBorder &&
        other.secondaryErrorBorder == secondaryErrorBorder &&
        other.errorStyle == errorStyle &&
        other.descriptionStyle == descriptionStyle &&
        other.labelPadding == labelPadding &&
        other.descriptionPadding == descriptionPadding &&
        other.errorPadding == errorPadding &&
        other.color == color &&
        other.image == image &&
        other.shadows == shadows &&
        other.gradient == gradient &&
        other.backgroundBlendMode == backgroundBlendMode &&
        other.shape == shape &&
        other.hasError == hasError &&
        other.disableSecondaryBorder == disableSecondaryBorder &&
        other.fallbackToBorder == fallbackToBorder &&
        other.fallbackToLabelStyle == fallbackToLabelStyle &&
        other._canMerge == _canMerge;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      labelStyle,
      errorLabelStyle,
      border,
      focusedBorder,
      errorBorder,
      secondaryBorder,
      secondaryFocusedBorder,
      secondaryErrorBorder,
      errorStyle,
      descriptionStyle,
      labelPadding,
      descriptionPadding,
      errorPadding,
      color,
      image,
      shadows,
      gradient,
      backgroundBlendMode,
      shape,
      hasError,
      disableSecondaryBorder,
      fallbackToBorder,
      fallbackToLabelStyle,
      _canMerge,
    ]);
  }

  @override
  String toString() {
    return 'MyDecoration('
        'border: $border, focusedBorder: $focusedBorder, errorBorder: $errorBorder, '
        'secondaryBorder: $secondaryBorder, secondaryFocusedBorder: $secondaryFocusedBorder, '
        'secondaryErrorBorder: $secondaryErrorBorder, labelStyle: $labelStyle, '
        'errorLabelStyle: $errorLabelStyle, errorStyle: $errorStyle, '
        'descriptionStyle: $descriptionStyle, labelPadding: $labelPadding, '
        'descriptionPadding: $descriptionPadding, errorPadding: $errorPadding, '
        'fallbackToBorder: $fallbackToBorder, color: $color, image: $image, '
        'shadows: $shadows, gradient: $gradient, backgroundBlendMode: $backgroundBlendMode, '
        'shape: $shape, hasError: $hasError, fallbackToLabelStyle: $fallbackToLabelStyle, '
        'disableSecondaryBorder: $disableSecondaryBorder, canMerge: $_canMerge'
        ')';
  }
}
