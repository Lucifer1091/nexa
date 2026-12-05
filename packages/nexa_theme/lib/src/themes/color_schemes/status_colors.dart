import 'package:flutter/widgets.dart';

/// Default warning and success colors shared by the built-in color schemes.
abstract final class MyStatusColorDefaults {
  /// Warning color in light themes.
  static const Color warningLight = Color(0xFFFBBF24);

  /// Text and icon color on [warningLight].
  static const Color warningForegroundLight = Color(0xFF451A03);

  /// Warning color in dark themes.
  static const Color warningDark = Color(0xFF78350F);

  /// Text and icon color on [warningDark].
  static const Color warningForegroundDark = Color(0xFFFFFBEB);

  /// Success color in light themes.
  static const Color successLight = Color(0xFF4ADE80);

  /// Text and icon color on [successLight].
  static const Color successForegroundLight = Color(0xFF052E16);

  /// Success color in dark themes.
  static const Color successDark = Color(0xFF14532D);

  /// Text and icon color on [successDark].
  static const Color successForegroundDark = Color(0xFFF0FDF4);
}
