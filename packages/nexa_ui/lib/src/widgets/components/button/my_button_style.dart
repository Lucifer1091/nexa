import 'package:material_ui/material_ui.dart';

import 'package:nexa_theme/nexa_theme.dart';

/// The colors, border and text decoration of a [MyButton].
///
/// Instances are produced by the named constructors for each [MyButtonType], or
/// built by hand for [MyButton.style].
class MyButtonStyle {
  /// Creates a style from explicit values; omitted values are left null.
  MyButtonStyle({
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.textColor,
    this.decoration,
  });

  /// Creates the style of a [MyButtonType.primary] button for the given
  /// [states].
  MyButtonStyle.primary(BuildContext context, Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final disabled = states.contains(WidgetState.disabled);

    if (disabled) {
      backgroundColor = context.colorScheme.mutedForeground;
    } else if (hovered || pressed) {
      backgroundColor = context.colorScheme.primary.scaleAlpha(0.8);
    }

    backgroundColor ??= context.colorScheme.primary;
    borderColor ??= backgroundColor;
    textColor ??= context.colorScheme.primaryForeground;
  }

  /// Creates the style of a [MyButtonType.secondary] button for the given
  /// [states].
  MyButtonStyle.secondary(BuildContext context, Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final disabled = states.contains(WidgetState.disabled);

    if (disabled) {
      backgroundColor = context.colorScheme.primaryForeground;
      textColor = context.colorScheme.mutedForeground;
    } else if (hovered || pressed) {
      backgroundColor = context.colorScheme.secondary.scaleAlpha(0.8);
    }

    backgroundColor ??= context.colorScheme.secondary;
    borderColor ??= backgroundColor;
    textColor ??= context.colorScheme.secondaryForeground;
  }

  /// Creates the style of a [MyButtonType.destructive] button for the given
  /// [states].
  MyButtonStyle.destructive(BuildContext context, Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final disabled = states.contains(WidgetState.disabled);

    if (disabled) {
      backgroundColor = context.colorScheme.primaryForeground;
      textColor = context.colorScheme.mutedForeground;
    } else if (hovered || pressed) {
      backgroundColor = context.colorScheme.destructive.scaleAlpha(0.8);
    }

    backgroundColor ??= context.colorScheme.destructive;
    textColor ??= context.colorScheme.destructiveForeground;
    borderColor ??= backgroundColor;
  }

  /// Creates the style of a [MyButtonType.outline] button for the given
  /// [states].
  MyButtonStyle.outline(BuildContext context, Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final disabled = states.contains(WidgetState.disabled);

    if (disabled) {
      backgroundColor = context.colorScheme.border.withValues(alpha: 0);
      borderColor = context.colorScheme.border;
      textColor = context.colorScheme.mutedForeground;
    } else if (hovered || pressed) {
      backgroundColor = context.colorScheme.muted.scaleAlpha(0.8);
      borderColor = context.colorScheme.muted.scaleAlpha(0.8);
    }

    backgroundColor ??= context.colorScheme.muted.withValues(alpha: 0);
    borderColor ??= context.colorScheme.input;
    borderWidth = 1;
    textColor ??= context.colorScheme.foreground;
  }

  /// Creates the style of a [MyButtonType.ghost] button for the given [states].
  MyButtonStyle.ghost(BuildContext context, Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final disabled = states.contains(WidgetState.disabled);

    if (disabled) {
      backgroundColor = context.colorScheme.muted.withValues(alpha: 0);
      textColor = context.colorScheme.mutedForeground;
    } else if (hovered || pressed) {
      backgroundColor = context.colorScheme.muted.scaleAlpha(0.8);
      borderColor = context.colorScheme.muted.scaleAlpha(0.8);
    }

    backgroundColor ??= context.colorScheme.muted.withValues(alpha: 0);
    borderColor ??= backgroundColor;
    textColor ??= context.colorScheme.foreground;
  }

  /// Creates the style of a [MyButtonType.text] button for the given [states].
  MyButtonStyle.text(BuildContext context, Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);

    if (hovered || pressed) {
      textColor = context.colorScheme.primary;
    }

    textColor ??= context.colorScheme.mutedForeground;
  }

  /// Creates the style of a [MyButtonType.link] button for the given [states].
  MyButtonStyle.link(BuildContext context, Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    final disabled = states.contains(WidgetState.disabled);

    if (disabled) {
      textColor = context.colorScheme.mutedForeground;
    } else if (hovered || pressed) {
      decoration = TextDecoration.underline;
    }

    textColor ??= context.colorScheme.foreground;
    decoration ??= TextDecoration.none;
  }

  /// The fill color of the button.
  Color? backgroundColor;

  /// The color of the border; falls back to the theme's border color.
  Color? borderColor;

  /// The color of the text and icon.
  Color? textColor;

  /// The decoration of the text, such as an underline.
  TextDecoration? decoration;

  /// The width of the border; no border is drawn when null or 0.
  double? borderWidth;

  /// The corner radius; when null the radius is derived from [MyButton.shape].
  BorderRadius? radius;

  /// Returns a copy of this style with the given values replaced.
  MyButtonStyle copyWith({
    Color? backgroundColor,
    Color? borderColor,
    Color? textColor,
    TextDecoration? decoration,
    double? borderWidth,
    BorderRadius? radius,
  }) {
    return MyButtonStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      textColor: textColor ?? this.textColor,
      decoration: decoration ?? this.decoration,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
    );
  }
}
