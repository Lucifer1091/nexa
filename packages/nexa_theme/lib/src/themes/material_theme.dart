import 'package:material_ui/material_ui.dart';

import 'color_scheme.dart';
import 'typography.dart';

/// Converts a [MyTypography] to Material types.
extension MyTypographyMaterialExtension on MyTypography {
  /// Returns a Material [TextTheme] with the same text styles.
  ///
  /// If [color] is given, it is applied to every style.
  TextTheme toMaterialTextTheme({Color? color}) {
    TextStyle applyColor(TextStyle style) =>
        color == null ? style : style.copyWith(color: color);

    return TextTheme(
      displayLarge: applyColor(displayLarge),
      displayMedium: applyColor(displayMedium),
      displaySmall: applyColor(displaySmall),
      headlineLarge: applyColor(headlineLarge),
      headlineMedium: applyColor(headlineMedium),
      headlineSmall: applyColor(headlineSmall),
      titleLarge: applyColor(titleLarge),
      titleMedium: applyColor(titleMedium),
      titleSmall: applyColor(titleSmall),
      bodyLarge: applyColor(bodyLarge),
      bodyMedium: applyColor(bodyMedium),
      bodySmall: applyColor(bodySmall),
      labelLarge: applyColor(labelLarge),
      labelMedium: applyColor(labelMedium),
      labelSmall: applyColor(labelSmall),
    );
  }
}

/// Converts a [MyColorScheme] to Material types.
extension MyColorSchemeMaterialExtension on MyColorScheme {
  /// Returns a Material [ColorScheme] derived from this scheme.
  ///
  /// The colors are seeded from [primary], then overridden with this scheme's
  /// tokens: primary, secondary, accent (as tertiary), destructive (as error)
  /// and their `*Foreground` colors; background, card, popover and muted as
  /// the surface and its container levels; border as outline and outline
  /// variant. The scrim is black and the surface tint transparent. The
  /// remaining roles, such as the `*Container` colors, come from the seed.
  ColorScheme toMaterialColorScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    );

    return base.copyWith(
      primary: primary,
      onPrimary: primaryForeground,
      secondary: secondary,
      onSecondary: secondaryForeground,
      tertiary: accent,
      onTertiary: accentForeground,
      error: destructive,
      onError: destructiveForeground,
      surface: background,
      onSurface: foreground,
      surfaceTint: Colors.transparent,
      // Material 3 cards, dialogs, menus, sheets and navigation bars draw on
      // these levels; derive them from the scheme instead of the seed palette.
      surfaceContainerLowest: background,
      surfaceContainerLow: card,
      surfaceContainer: popover,
      surfaceContainerHigh: popover,
      surfaceContainerHighest: muted,
      onSurfaceVariant: mutedForeground,
      outline: border,
      outlineVariant: border,
      // Overlays dim the screen with a translucent scrim, so it must be black.
      scrim: Colors.black,
    );
  }

  /// Returns a Material 3 [ThemeData] built from this scheme and [typography].
  ///
  /// [typography] defaults to [MyTypography.geist]. Text is colored with
  /// [foreground], and the scaffold, canvas, card, divider, splash, highlight
  /// and app bar colors are taken from this scheme.
  ThemeData toMaterialTheme({
    MyTypography typography = const MyTypography.geist(),
  }) {
    final colorScheme = toMaterialColorScheme();
    final textTheme = typography.toMaterialTextTheme(color: foreground);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: card,
      dividerColor: border,
      splashColor: selection.withValues(alpha: 0.16),
      highlightColor: selection.withValues(alpha: 0.08),
      textTheme: textTheme,
      primaryTextTheme: typography.toMaterialTextTheme(
        color: primaryForeground,
      ),
      iconTheme: IconThemeData(color: foreground),
      primaryIconTheme: IconThemeData(color: primaryForeground),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: foreground),
        titleTextStyle: typography.titleLarge.copyWith(color: foreground),
      ),
      fontFamily: typography.bodyMedium.fontFamily,
    );
  }
}
