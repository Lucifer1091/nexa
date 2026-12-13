import 'package:material_ui/material_ui.dart';

/// String hex parser for [Color].
extension MyStringToColor on String {
  /// Parses this hex string into a [Color].
  ///
  /// Accepted formats, with or without a leading `#` and surrounding spaces:
  /// - `RGB` and `ARGB` shorthand, where each digit is doubled (`#fa0` is
  ///   `#ffaa00`)
  /// - `RRGGBB`
  /// - `AARRGGBB` (alpha first, as in Flutter's `Color(0xAARRGGBB)`; CSS puts
  ///   alpha last)
  ///
  /// When alpha is omitted, it is opaque. Throws a [FormatException] for any
  /// other input.
  ///
  /// Example:
  /// ```dart
  /// final brand = '#1565C0'.fromHex();
  /// final semiTransparent = '801565C0'.fromHex();
  /// final orange = '#fa0'.fromHex();
  /// ```
  Color fromHex() {
    final trimmed = trim();
    var digits = trimmed.startsWith('#') ? trimmed.substring(1) : trimmed;
    if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(digits)) {
      throw FormatException('Invalid hex color', this);
    }
    if (digits.length == 3 || digits.length == 4) {
      digits = digits.split('').map((digit) => '$digit$digit').join();
    }
    if (digits.length == 6) digits = 'ff$digits';
    if (digits.length != 8) throw FormatException('Invalid hex color', this);
    return Color(int.parse(digits, radix: 16));
  }
}

/// Color transformations and serialization helpers.
extension MyColorExtension on Color {
  int _to8Bit(double channel) => (channel * 255.0).round().clamp(0, 255);

  /// Returns the same color with alpha multiplied by [factor].
  ///
  /// The result is clamped to the valid alpha range (`0.0..1.0`).
  Color scaleAlpha(double factor) =>
      withValues(alpha: (a * factor).clamp(0.0, 1.0));

  /// Converts this color to an 8-digit upper-case hex string, alpha first
  /// (`#AARRGGBB`), which [MyStringToColor.fromHex] reads back.
  ///
  /// Set [leadingHashSign] to `false` to omit `#`. CSS expects alpha last
  /// (`#RRGGBBAA`), so this string is not a CSS color unless it is opaque
  /// and the alpha is dropped.
  ///
  /// Example:
  /// ```dart
  /// final hex = Colors.blue.toHex(); // #FF2196F3
  /// ```
  String toHex({bool leadingHashSign = true}) {
    final hex = [
      _to8Bit(a),
      _to8Bit(r),
      _to8Bit(g),
      _to8Bit(b),
    ].map((channel) => channel.toRadixString(16).padLeft(2, '0')).join();
    return '${leadingHashSign ? '#' : ''}${hex.toUpperCase()}';
  }

  /// Returns a lighter color by increasing HSL lightness by [percentage].
  ///
  /// [percentage] must be in range `0.0..1.0`.
  Color lighten([double percentage = .1]) {
    assert(
      percentage >= 0 && percentage <= 1,
      'Percentage must be between 0 and 1',
    );
    final hsl = HSLColor.fromColor(this);
    return hsl
        .withLightness((hsl.lightness + percentage).clamp(0.0, 1.0))
        .toColor();
  }

  /// Returns a darker color by decreasing HSL lightness by [percentage].
  ///
  /// [percentage] must be in range `0.0..1.0`.
  Color darken([double percentage = .1]) {
    assert(
      percentage >= 0 && percentage <= 1,
      'Percentage must be between 0 and 1',
    );
    final hsl = HSLColor.fromColor(this);
    return hsl
        .withLightness((hsl.lightness - percentage).clamp(0.0, 1.0))
        .toColor();
  }

  /// Interpolates this color toward [another] by [amount].
  ///
  /// `0.0` returns this color and `1.0` returns [another].
  Color mix(Color another, double amount) => Color.lerp(this, another, amount)!;

  /// Returns `true` when [perceivedBrightness] is below `128`.
  bool get isDark => perceivedBrightness < 128.0;

  /// Returns `true` when this color is not [isDark].
  bool get isLight => !isDark;

  /// Perceived brightness from `0` to `255`, using the YIQ-weighted RGB
  /// formula. For relative luminance use [computeLuminance].
  double get perceivedBrightness =>
      (_to8Bit(r) * 299 + _to8Bit(g) * 587 + _to8Bit(b) * 114) / 1000;
}
