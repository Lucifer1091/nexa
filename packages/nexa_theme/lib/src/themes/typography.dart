import 'package:flutter/widgets.dart';

/// A set of text styles that matches the Material text theme slots.
///
/// Use [MyTypography.geist] for the default Geist styles. Two typographies
/// with the same styles are equal.
@immutable
class MyTypography {
  /// The package that owns the bundled Geist font assets.
  static const String fontPackage = 'nexa_theme';

  static const String _sans = 'Geist';
  static const String _mono = 'GeistMono';

  /// The resolved family name for the bundled Geist Sans font.
  ///
  /// Use this value in APIs that only accept a font-family string. Prefer
  /// [geistSansStyle] when an API accepts a [TextStyle].
  static const String kDefaultFontFamily = 'packages/$fontPackage/$_sans';

  /// The resolved family name for the bundled Geist Mono font.
  ///
  /// Use this value in APIs that only accept a font-family string. Prefer
  /// [geistMonoStyle] when an API accepts a [TextStyle].
  static const String kDefaultFontFamilyMono = 'packages/$fontPackage/$_mono';

  /// A package-qualified base style for the bundled Geist Sans font.
  static const TextStyle geistSansStyle = TextStyle(
    fontFamily: _sans,
    package: fontPackage,
  );

  /// A package-qualified base style for the bundled Geist Mono font.
  static const TextStyle geistMonoStyle = TextStyle(
    fontFamily: _mono,
    package: fontPackage,
  );

  /// Creates typography from a text style for every slot.
  const MyTypography({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
  });

  /// Default Geist typography
  const MyTypography.geist({
    this.displayLarge = const TextStyle(
      fontSize: 57,
      height: 64 / 57,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.displayMedium = const TextStyle(
      fontSize: 45,
      height: 52 / 45,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.displaySmall = const TextStyle(
      fontSize: 36,
      height: 44 / 36,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.headlineLarge = const TextStyle(
      fontSize: 32,
      height: 40 / 32,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.headlineMedium = const TextStyle(
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.headlineSmall = const TextStyle(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.titleLarge = const TextStyle(
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w500,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.titleMedium = const TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w500,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.titleSmall = const TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.bodyLarge = const TextStyle(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.bodyMedium = const TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.bodySmall = const TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.labelLarge = const TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.labelMedium = const TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      fontFamily: _sans,
      package: fontPackage,
    ),
    this.labelSmall = const TextStyle(
      fontSize: 11,
      height: 16 / 11,
      fontWeight: FontWeight.w500,
      fontFamily: _sans,
      package: fontPackage,
    ),
  });

  /// Creates typography using a host or third-party font family.
  ///
  /// Leave [package] null for a font declared by the consuming application.
  /// Supply the owning package name when the font comes from another package.
  factory MyTypography.custom(String fontFamily, {String? package}) {
    const base = MyTypography.geist();
    TextStyle withCustomFont(TextStyle style) =>
        style._withFontFamily(fontFamily, package: package);

    return base.copyWith(
      displayLarge: withCustomFont(base.displayLarge),
      displayMedium: withCustomFont(base.displayMedium),
      displaySmall: withCustomFont(base.displaySmall),
      headlineLarge: withCustomFont(base.headlineLarge),
      headlineMedium: withCustomFont(base.headlineMedium),
      headlineSmall: withCustomFont(base.headlineSmall),
      titleLarge: withCustomFont(base.titleLarge),
      titleMedium: withCustomFont(base.titleMedium),
      titleSmall: withCustomFont(base.titleSmall),
      bodyLarge: withCustomFont(base.bodyLarge),
      bodyMedium: withCustomFont(base.bodyMedium),
      bodySmall: withCustomFont(base.bodySmall),
      labelLarge: withCustomFont(base.labelLarge),
      labelMedium: withCustomFont(base.labelMedium),
      labelSmall: withCustomFont(base.labelSmall),
    );
  }

  /// Internal scaling helper
  MyTypography scale(double factor) {
    return MyTypography(
      displayLarge: displayLarge.scale(factor),
      displayMedium: displayMedium.scale(factor),
      displaySmall: displaySmall.scale(factor),
      headlineLarge: headlineLarge.scale(factor),
      headlineMedium: headlineMedium.scale(factor),
      headlineSmall: headlineSmall.scale(factor),
      titleLarge: titleLarge.scale(factor),
      titleMedium: titleMedium.scale(factor),
      titleSmall: titleSmall.scale(factor),
      bodyLarge: bodyLarge.scale(factor),
      bodyMedium: bodyMedium.scale(factor),
      bodySmall: bodySmall.scale(factor),
      labelLarge: labelLarge.scale(factor),
      labelMedium: labelMedium.scale(factor),
      labelSmall: labelSmall.scale(factor),
    );
  }

  /// Returns a copy of this typography with the given styles replaced.
  MyTypography copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
  }) {
    return MyTypography(
      displayLarge: displayLarge ?? this.displayLarge,
      displayMedium: displayMedium ?? this.displayMedium,
      displaySmall: displaySmall ?? this.displaySmall,
      headlineLarge: headlineLarge ?? this.headlineLarge,
      headlineMedium: headlineMedium ?? this.headlineMedium,
      headlineSmall: headlineSmall ?? this.headlineSmall,
      titleLarge: titleLarge ?? this.titleLarge,
      titleMedium: titleMedium ?? this.titleMedium,
      titleSmall: titleSmall ?? this.titleSmall,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodySmall: bodySmall ?? this.bodySmall,
      labelLarge: labelLarge ?? this.labelLarge,
      labelMedium: labelMedium ?? this.labelMedium,
      labelSmall: labelSmall ?? this.labelSmall,
    );
  }

  /// Style of the largest display text.
  final TextStyle displayLarge;

  /// Style of medium display text.
  final TextStyle displayMedium;

  /// Style of small display text.
  final TextStyle displaySmall;

  /// Style of large headlines.
  final TextStyle headlineLarge;

  /// Style of medium headlines.
  final TextStyle headlineMedium;

  /// Style of small headlines.
  final TextStyle headlineSmall;

  /// Style of large titles.
  final TextStyle titleLarge;

  /// Style of medium titles.
  final TextStyle titleMedium;

  /// Style of small titles.
  final TextStyle titleSmall;

  /// Style of large body text.
  final TextStyle bodyLarge;

  /// Style of medium body text, the default text style.
  final TextStyle bodyMedium;

  /// Style of small body text.
  final TextStyle bodySmall;

  /// Style of large labels, for example on buttons.
  final TextStyle labelLarge;

  /// Style of medium labels.
  final TextStyle labelMedium;

  /// Style of small labels, for example captions.
  final TextStyle labelSmall;

  /// Linearly interpolates between [a] and [b] by [t].
  static MyTypography lerp(MyTypography a, MyTypography b, double t) {
    return MyTypography(
      displayLarge: TextStyle.lerp(a.displayLarge, b.displayLarge, t)!,
      displayMedium: TextStyle.lerp(a.displayMedium, b.displayMedium, t)!,
      displaySmall: TextStyle.lerp(a.displaySmall, b.displaySmall, t)!,
      headlineLarge: TextStyle.lerp(a.headlineLarge, b.headlineLarge, t)!,
      headlineMedium: TextStyle.lerp(a.headlineMedium, b.headlineMedium, t)!,
      headlineSmall: TextStyle.lerp(a.headlineSmall, b.headlineSmall, t)!,
      titleLarge: TextStyle.lerp(a.titleLarge, b.titleLarge, t)!,
      titleMedium: TextStyle.lerp(a.titleMedium, b.titleMedium, t)!,
      titleSmall: TextStyle.lerp(a.titleSmall, b.titleSmall, t)!,
      bodyLarge: TextStyle.lerp(a.bodyLarge, b.bodyLarge, t)!,
      bodyMedium: TextStyle.lerp(a.bodyMedium, b.bodyMedium, t)!,
      bodySmall: TextStyle.lerp(a.bodySmall, b.bodySmall, t)!,
      labelLarge: TextStyle.lerp(a.labelLarge, b.labelLarge, t)!,
      labelMedium: TextStyle.lerp(a.labelMedium, b.labelMedium, t)!,
      labelSmall: TextStyle.lerp(a.labelSmall, b.labelSmall, t)!,
    );
  }

  /// The styles in slot order, for [operator ==] and [hashCode].
  List<TextStyle> get _styles => [
    displayLarge,
    displayMedium,
    displaySmall,
    headlineLarge,
    headlineMedium,
    headlineSmall,
    titleLarge,
    titleMedium,
    titleSmall,
    bodyLarge,
    bodyMedium,
    bodySmall,
    labelLarge,
    labelMedium,
    labelSmall,
  ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MyTypography &&
        other.displayLarge == displayLarge &&
        other.displayMedium == displayMedium &&
        other.displaySmall == displaySmall &&
        other.headlineLarge == headlineLarge &&
        other.headlineMedium == headlineMedium &&
        other.headlineSmall == headlineSmall &&
        other.titleLarge == titleLarge &&
        other.titleMedium == titleMedium &&
        other.titleSmall == titleSmall &&
        other.bodyLarge == bodyLarge &&
        other.bodyMedium == bodyMedium &&
        other.bodySmall == bodySmall &&
        other.labelLarge == labelLarge &&
        other.labelMedium == labelMedium &&
        other.labelSmall == labelSmall;
  }

  @override
  int get hashCode => Object.hashAll(_styles);

  @override
  String toString() => 'MyTypography(bodyMedium: $bodyMedium)';
}

extension on TextStyle {
  TextStyle _withFontFamily(String fontFamily, {String? package}) {
    return TextStyle(
      inherit: inherit,
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      leadingDistribution: leadingDistribution,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      fontFeatures: fontFeatures,
      fontVariations: fontVariations,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
      debugLabel: debugLabel,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      package: package,
      overflow: overflow,
    );
  }

  TextStyle scale(double factor) {
    return copyWith(fontSize: fontSize != null ? fontSize! * factor : null);
  }
}
