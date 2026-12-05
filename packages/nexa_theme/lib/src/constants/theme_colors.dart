import 'package:material_ui/material_ui.dart';

import 'package:nexa_core/nexa_core.dart';

/// Static color palettes (swatches) and semantic color aliases.
class ThemeColors {
  ThemeColors._();

  /// Blue swatch, with shade 500 `0xFF219ED6`.
  static const blue = MaterialColor(0xFF219ED6, <int, Color>{
    50: Color(0xFFF1F9FE),
    100: Color(0xFFE3F1FB),
    200: Color(0xFFC0E4F7),
    300: Color(0xFF88CFF1),
    400: Color(0xFF41B3E6),
    500: Color(0xFF219ED6),
    600: Color(0xFF137EB6),
    700: Color(0xFF116593),
    800: Color(0xFF12567A),
    900: Color(0xFF154865),
    950: Color(0xFF0E2E43),
    1000: Color(0xff0B273B),
  });

  /// Green swatch, with shade 500 `0xFF22C55E`.
  static const green = MaterialColor(0xFF22C55E, <int, Color>{
    50: Color(0xFFF0FDF4),
    100: Color(0xFFDCFCE7),
    200: Color(0xFFBBF7D0),
    300: Color(0xFF86EFAC),
    400: Color(0xFF4ADE80),
    500: Color(0xFF22C55E),
    600: Color(0xFF16A34A),
    700: Color(0xFF15803D),
    800: Color(0xFF166534),
    900: Color(0xFF14532D),
    950: Color(0xFF052E16),
    1000: Color(0xff052613),
  });

  /// Red swatch, with shade 500 `0xFFF04438`.
  static const red = MaterialColor(0xFFF04438, <int, Color>{
    50: Color(0xFFFEF3F2),
    100: Color(0xFFFEE4E2),
    200: Color(0xFFFECDCA),
    300: Color(0xFFFDA29B),
    400: Color(0xFFF97066),
    500: Color(0xFFF04438),
    600: Color(0xFFD92D20),
    700: Color(0xFFB42318),
    800: Color(0xFF912018),
    900: Color(0xFF7A271A),
    950: Color(0xFF3A0903),
    1000: Color(0xFF260503),
  });

  /// Orange swatch, with shade 500 `0xFFF97316`.
  static const orange = MaterialColor(0xFFF97316, <int, Color>{
    50: Color(0xFFFFF7ED),
    100: Color(0xFFFFEDD5),
    200: Color(0xFFFED7AA),
    300: Color(0xFFFDBA74),
    400: Color(0xFFFB923C),
    500: Color(0xFFF97316),
    600: Color(0xFFEA580C),
    700: Color(0xFFC2410C),
    800: Color(0xFF9A3412),
    900: Color(0xFF7C2D12),
    950: Color(0xFF431407),
    1000: Color(0xFF281101),
  });

  /// Pink swatch, with shade 500 `0xFFEC4899`.
  static const pink = MaterialColor(0xFFEC4899, <int, Color>{
    50: Color(0xFFFDF2F7),
    100: Color(0xFFFCE7F1),
    200: Color(0xFFFBCFE5),
    300: Color(0xFFF9A8D0),
    400: Color(0xFFF472B2),
    500: Color(0xFFEC4899),
    600: Color(0xFFDB2780),
    700: Color(0xFFBE186A),
    800: Color(0xFF9D1759),
    900: Color(0xFF83184D),
    950: Color(0xFF410221),
    1000: Color(0xFF250414),
  });

  /// Purple swatch, with shade 500 `0xFFD946EF`.
  static const purple = MaterialColor(0xFFD946EF, <int, Color>{
    50: Color(0xFFFEF4FF),
    100: Color(0xFFFCE8FF),
    200: Color(0xFFF8D0FE),
    300: Color(0xFFF1ABFC),
    400: Color(0xFFE879F9),
    500: Color(0xFFD946EF),
    600: Color(0xFFBC26D3),
    700: Color(0xFF9C1CAF),
    800: Color(0xFF80198F),
    900: Color(0xFF691A75),
    950: Color(0xFF44044E),
    1000: Color(0xFF310539),
  });

  /// Indigo swatch, with shade 500 `0xFF8B5CF6`.
  static const indigo = MaterialColor(0xFF8B5CF6, <int, Color>{
    50: Color(0xFFF7F3FF),
    100: Color(0xFFEFE9FE),
    200: Color(0xFFE2D6FE),
    300: Color(0xFFCBB5FD),
    400: Color(0xFFAD8BFA),
    500: Color(0xFF8B5CF6),
    600: Color(0xFF713AED),
    700: Color(0xFF5E28D9),
    800: Color(0xFF4E21B6),
    900: Color(0xFF421D95),
    950: Color(0xFF2A1065),
    1000: Color(0xFF1B044E),
  });

  /// Sky blue swatch, with shade 500 `0xFF3B82F6`.
  static const sky = MaterialColor(0xFF3B82F6, <int, Color>{
    50: Color(0xFFEFF5FF),
    100: Color(0xFFDBE8FE),
    200: Color(0xFFBFD7FE),
    300: Color(0xFF93BBFD),
    400: Color(0xFF609AFA),
    500: Color(0xFF3B82F6),
    600: Color(0xFF2570EB),
    700: Color(0xFF1D64D8),
    800: Color(0xFF1E55AF),
    900: Color(0xFF1E478A),
    950: Color(0xFF172E54),
    1000: Color(0xFF03183A),
  });

  /// Lime swatch, with shade 500 `0xFF84CC16`.
  static const lime = MaterialColor(0xFF84CC16, <int, Color>{
    50: Color(0xFFF5FEE7),
    100: Color(0xFFE9FCCB),
    200: Color(0xFFD5F99D),
    300: Color(0xFFBAF264),
    400: Color(0xFFA0E635),
    500: Color(0xFF84CC16),
    600: Color(0xFF68A30D),
    700: Color(0xFF517C0F),
    800: Color(0xFF426212),
    900: Color(0xFF3A5314),
    950: Color(0xFF1E2E05),
    1000: Color(0xFF182504),
  });

  /// Yellow swatch, with shade 500 `0xFFEAB308`.
  static const yellow = MaterialColor(0xFFEAB308, <int, Color>{
    50: Color(0xFFFEF9E8),
    100: Color(0xFFFEF0C3),
    200: Color(0xFFFEE28A),
    300: Color(0xFFFDD147),
    400: Color(0xFFFAC215),
    500: Color(0xFFEAB308),
    600: Color(0xFFCA9A04),
    700: Color(0xFFA17C07),
    800: Color(0xFF85680E),
    900: Color(0xFF715A12),
    950: Color(0xFF423306),
    1000: Color(0xFF271E01),
  });

  /// Brown swatch, with shade 500 `0xFFB5805A`.
  static const brown = MaterialColor(0xFFB5805A, <int, Color>{
    50: Color(0xFFF9F4F1),
    100: Color(0xFFF2E9E3),
    200: Color(0xFFE4D1C3),
    300: Color(0xFFD3B39C),
    400: Color(0xFFC29675),
    500: Color(0xFFB5805A),
    600: Color(0xFFA9734C),
    700: Color(0xFF8D603F),
    800: Color(0xFF785136),
    900: Color(0xFF63432C),
    950: Color(0xFF352418),
    1000: Color(0xFF1C130D),
  });

  /// Zinc (neutral gray) swatch, with shade 500 `0xFF666670`.
  static const zinc = MaterialColor(0xFF666670, <int, Color>{
    50: Color(0xFFF9F9F9),
    100: Color(0xFFF2F2F3),
    200: Color(0xFFE0E0E3),
    300: Color(0xFFCECED3),
    400: Color(0xFF94949F),
    500: Color(0xFF666670),
    600: Color(0xFF484851),
    700: Color(0xFF37373E),
    800: Color(0xFF232325),
    900: Color(0xFF171719),
    950: Color(0xFF0D0D0E),
    1000: Color(0xFF090A0B),
  });

  /// Grey swatch, with shade 500 `0xFF6B7280`.
  static const grey = MaterialColor(0xFF6B7280, <int, Color>{
    50: Color(0xFFF9FAFB),
    100: Color(0xFFF3F4F6),
    200: Color(0xFFE5E7EB),
    300: Color(0xFFD1D5DB),
    400: Color(0xFF9CA3AF),
    500: Color(0xFF6B7280),
    600: Color(0xFF4B5563),
    700: Color(0xFF374151),
    800: Color(0xFF1F2937),
    900: Color(0xFF111827),
    950: Color(0xFF030712),
    1000: Color(0xFF090A0B),
  });

  /// All swatches of this class, in an unmodifiable list.
  static final List<MaterialColor> colors = List<MaterialColor>.unmodifiable([
    blue,
    green,
    red,
    orange,
    pink,
    purple,
    indigo,
    sky,
    lime,
    yellow,
    brown,
    zinc,
    grey,
  ]);

  /// The shade 500 of every swatch in [colors] except [grey], for color
  /// pickers.
  static final List<Color> picker = List<Color>.unmodifiable(
    colors.where((color) => color != grey).map((color) => color.shade500),
  );

  /// The swatch used for success states, an alias of [green].
  static const success = green;

  /// The swatch used for warning states, an alias of [orange].
  static const warning = orange;

  /// The swatch used for error states, an alias of [red].
  static const error = red;

  /// The swatch used for neutral states, an alias of [grey].
  static const neutral = grey;

  /// Returns the swatch in [colors] whose shade 500 has the ARGB value [color].
  ///
  /// Falls back to [sky] when none matches.
  static MaterialColor fromInt(int color) {
    return colors.firstWhereOrNull(
          (element) => element.shade500.toARGB32() == color,
        ) ??
        sky;
  }

  /// Returns the swatch in [colors] whose shade 500 equals [color].
  ///
  /// Falls back to [sky] when none matches.
  static MaterialColor fromColor(Color color) {
    return colors.firstWhereOrNull(
          (element) => element.shade500.toARGB32() == color.toARGB32(),
        ) ??
        sky;
  }
}
