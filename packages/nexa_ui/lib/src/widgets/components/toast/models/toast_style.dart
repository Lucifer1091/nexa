import 'package:material_ui/material_ui.dart';

/// The look of the container of a toast.
@immutable
class MyToastStyle {
  /// Creates a [MyToastStyle].
  const MyToastStyle({
    this.padding,
    this.titleLeadingGap = 5,
    this.titleTrailingGap = 5,
    this.backgroundColor,
    this.gradient,
    this.image,
    this.glassBlur,
    this.backgroundColorOpacity,
    this.boxShadow = const [
      BoxShadow(
        color: Color(0x10000000),
        blurRadius: 5,
        spreadRadius: 3,
        offset: Offset(2, 2),
      ),
    ],
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.border,
    this.progressBarColor,
    this.expandedTitle = true,
    this.widgetCrossAxisAlignment = CrossAxisAlignment.center,
  });

  /// The padding inside the toast.
  ///
  /// Defaults to 15 pixels on all sides when null.
  final EdgeInsetsGeometry? padding;

  /// The space between the leading widget and the title.
  ///
  /// Only applied when there is a leading widget. Defaults to 5.
  final double titleLeadingGap;

  /// The space between the title and the trailing widget.
  ///
  /// Only applied when there is a trailing widget. Defaults to 5.
  final double titleTrailingGap;

  /// The background color of the toast.
  ///
  /// Defaults to the theme popover color.
  final Color? backgroundColor;

  /// The gradient of the toast, painted over [backgroundColor].
  final Gradient? gradient;

  /// The background image, painted above [backgroundColor] and [gradient].
  final DecorationImage? image;

  /// The amount of blur behind the toast for a glass effect.
  ///
  /// When set, the background color is made translucent using
  /// [backgroundColorOpacity].
  final double? glassBlur;

  /// The opacity used for the background color when [glassBlur] is set.
  ///
  /// Defaults to 0.8.
  final double? backgroundColorOpacity;

  /// The shadows drawn behind the toast.
  ///
  /// Defaults to a soft shadow with 5 blur radius, 3 spread radius and a 2
  /// pixel offset.
  final List<BoxShadow>? boxShadow;

  /// The border radius of the toast.
  ///
  /// Defaults to a radius of 8.
  final BorderRadius borderRadius;

  /// The border of the toast.
  ///
  /// Defaults to none.
  final Border? border;

  /// The color of the progress bar.
  ///
  /// Defaults to the theme primary color.
  final Color? progressBarColor;

  /// Whether the title takes all the available width.
  ///
  /// Defaults to true. The title always expands when the progress bar is shown.
  final bool expandedTitle;

  /// The cross axis alignment of the leading, title and trailing widgets,
  /// which are laid out in a row.
  ///
  /// Defaults to [CrossAxisAlignment.center].
  final CrossAxisAlignment widgetCrossAxisAlignment;

  /// Returns a copy of this style with the given fields replaced.
  MyToastStyle copyWith({
    EdgeInsetsGeometry? padding,
    double? titleLeadingGap,
    double? titleTrailingGap,
    Color? backgroundColor,
    Gradient? gradient,
    DecorationImage? image,
    double? glassBlur,
    double? backgroundColorOpacity,
    List<BoxShadow>? boxShadow,
    BorderRadius? borderRadius,
    Border? border,
    Color? progressBarColor,
    bool? expandedTitle,
    CrossAxisAlignment? widgetCrossAxisAlignment,
  }) {
    return MyToastStyle(
      padding: padding ?? this.padding,
      titleLeadingGap: titleLeadingGap ?? this.titleLeadingGap,
      titleTrailingGap: titleTrailingGap ?? this.titleTrailingGap,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      gradient: gradient ?? this.gradient,
      image: image ?? this.image,
      glassBlur: glassBlur ?? this.glassBlur,
      backgroundColorOpacity:
          backgroundColorOpacity ?? this.backgroundColorOpacity,
      boxShadow: boxShadow ?? this.boxShadow,
      borderRadius: borderRadius ?? this.borderRadius,
      border: border ?? this.border,
      progressBarColor: progressBarColor ?? this.progressBarColor,
      expandedTitle: expandedTitle ?? this.expandedTitle,
      widgetCrossAxisAlignment:
          widgetCrossAxisAlignment ?? this.widgetCrossAxisAlignment,
    );
  }
}
