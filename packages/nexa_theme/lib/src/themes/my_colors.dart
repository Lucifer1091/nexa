import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:nexa_core/nexa_core.dart';

import '../extensions/misc/color.dart';

/// Static color constants and color palettes (swatches) of the design system,
/// with helpers to look them up.
class MyColors {
  MyColors._();

  /// Opaque black.
  static const black = Color(0xff000000);

  /// Opaque white.
  static const white = Color(0xffffffff);

  /// Fully transparent black.
  static const transparent = Color(0x00000000);

  /// Color for success states.
  static const success = Color(0xff16a34a);

  /// Color for warning states, an alias of [orange].
  static const warning = orange;

  /// Color for error states, an alias of [red].
  static const error = red;

  /// Scrim color drawn behind modal surfaces in light themes.
  static const lightScrim = Color(0x4C000000);

  /// Scrim color drawn behind modal surfaces in dark themes.
  static const darkScrim = Color(0xCC000000);

  /// All swatches of this class, from [slate] to [rose].
  static const List<MaterialColor> values = [
    slate,
    gray,
    zinc,
    neutral,
    stone,
    mauve,
    olive,
    mist,
    taupe,
    red,
    orange,
    amber,
    yellow,
    lime,
    green,
    emerald,
    teal,
    cyan,
    sky,
    blue,
    indigo,
    violet,
    purple,
    fuchsia,
    pink,
    rose,
  ];

  /// Maps the display name of each swatch in [values] to the swatch.
  Map<String, MaterialColor> names = {
    'Slate': MyColors.slate,
    'Gray': MyColors.gray,
    'Zinc': MyColors.zinc,
    'Neutral': MyColors.neutral,
    'Stone': MyColors.stone,
    'Mauve': MyColors.mauve,
    'Olive': MyColors.olive,
    'Mist': MyColors.mist,
    'Taupe': MyColors.taupe,
    'Red': MyColors.red,
    'Orange': MyColors.orange,
    'Amber': MyColors.amber,
    'Yellow': MyColors.yellow,
    'Lime': MyColors.lime,
    'Green': MyColors.green,
    'Emerald': MyColors.emerald,
    'Teal': MyColors.teal,
    'Cyan': MyColors.cyan,
    'Sky': MyColors.sky,
    'Blue': MyColors.blue,
    'Indigo': MyColors.indigo,
    'Violet': MyColors.violet,
    'Purple': MyColors.purple,
    'Fuchsia': MyColors.fuchsia,
    'Pink': MyColors.pink,
    'Rose': MyColors.rose,
  };

  /// Returns a random swatch from [values].
  ///
  /// [random] is the source of randomness. If it is null, a generator seeded
  /// with [seed] is used.
  static MaterialColor random([math.Random? random, int? seed]) {
    return values.random(random, seed);
  }

  /// Returns the swatch of [values] counted from the end, so `0` is the last
  /// one ([rose]).
  ///
  /// Throws a [RangeError] if [selected] is out of range.
  static MaterialColor pick(int selected) {
    return values.elementAt(values.length - selected - 1);
  }

  /// Like [pick], but returns `null` when [selected] is out of range.
  static MaterialColor? pickOrNull(int selected) {
    return values.elementAtOrNull(values.length - selected - 1);
  }

  /// Returns the swatch of [values] at [index].
  ///
  /// Throws a [RangeError] if [index] is out of range.
  static MaterialColor get(int index) {
    return values.elementAt(index);
  }

  /// Like [get], but returns `null` when [index] is out of range.
  static MaterialColor? getOrNull(int index) {
    return values.elementAtOrNull(index);
  }

  /// Returns the swatch in [values] whose shade 500 equals [color].
  ///
  /// Throws a [StateError] if there is none.
  static MaterialColor fromColor(Color color) {
    return values.firstWhere(
      (element) => element.shade500.toARGB32() == color.toARGB32(),
    );
  }

  /// Returns the swatch in [values] whose shade 500 matches the hex string
  /// [hex].
  ///
  /// Throws a [StateError] if there is none.
  static MaterialColor fromHex(String hex) {
    return fromColor(hex.fromHex());
  }

  /// The slate swatch, with shade 500 `0xff64748b`.
  static const slate = MaterialColor(0xff64748b, {
    50: Color(0xfff8fafc),
    100: Color(0xfff1f5f9),
    200: Color(0xffe2e8f0),
    300: Color(0xffcbd5e1),
    400: Color(0xff94a3b8),
    500: Color(0xff64748b),
    600: Color(0xff475569),
    700: Color(0xff334155),
    800: Color(0xff1e293b),
    900: Color(0xff0f172a),
    950: Color(0xff020617),
  });

  /// The gray swatch, with shade 500 `0xff6b7280`.
  static const gray = MaterialColor(0xff6b7280, {
    50: Color(0xfff9fafb),
    100: Color(0xfff3f4f6),
    200: Color(0xffe5e7eb),
    300: Color(0xffd1d5db),
    400: Color(0xff9ca3af),
    500: Color(0xff6b7280),
    600: Color(0xff4b5563),
    700: Color(0xff374151),
    800: Color(0xff1f2937),
    900: Color(0xff111827),
    950: Color(0xff030712),
  });

  /// The zinc swatch, with shade 500 `0xff71717a`.
  static const zinc = MaterialColor(0xff71717a, {
    50: Color(0xfffafafa),
    100: Color(0xfff4f4f5),
    200: Color(0xffe4e4e7),
    300: Color(0xffd4d4d8),
    400: Color(0xffa1a1aa),
    500: Color(0xff71717a),
    600: Color(0xff52525b),
    700: Color(0xff3f3f46),
    800: Color(0xff27272a),
    900: Color(0xff18181b),
    950: Color(0xff09090b),
  });

  /// The neutral swatch, with shade 500 `0xff737373`.
  static const neutral = MaterialColor(0xff737373, {
    50: Color(0xfffafafa),
    100: Color(0xfff5f5f5),
    200: Color(0xffe5e5e5),
    300: Color(0xffd4d4d4),
    400: Color(0xffa3a3a3),
    500: Color(0xff737373),
    600: Color(0xff525252),
    700: Color(0xff404040),
    800: Color(0xff262626),
    900: Color(0xff171717),
    950: Color(0xff0a0a0a),
  });

  /// The stone swatch, with shade 500 `0xff78716c`.
  static const stone = MaterialColor(0xff78716c, {
    50: Color(0xfffafaf9),
    100: Color(0xfff5f5f4),
    200: Color(0xffe7e5e4),
    300: Color(0xffd6d3d1),
    400: Color(0xffa8a29e),
    500: Color(0xff78716c),
    600: Color(0xff57534e),
    700: Color(0xff44403c),
    800: Color(0xff292524),
    900: Color(0xff1c1917),
    950: Color(0xff0c0a09),
  });

  /// The mauve swatch, with shade 500 `0xff81758b`.
  static const mauve = MaterialColor(0xff81758b, {
    50: Color(0xfffafafb),
    100: Color(0xfff4f2f6),
    200: Color(0xffe5e1e8),
    300: Color(0xffd0c9d5),
    400: Color(0xffa69bae),
    500: Color(0xff81758b),
    600: Color(0xff675d70),
    700: Color(0xff524959),
    800: Color(0xff3d3642),
    900: Color(0xff2a252e),
    950: Color(0xff161218),
  });

  /// The olive swatch, with shade 500 `0xff6c8072`.
  static const olive = MaterialColor(0xff6c8072, {
    50: Color(0xfff9faf9),
    100: Color(0xfff1f4f2),
    200: Color(0xffdee5e0),
    300: Color(0xffc4cfc8),
    400: Color(0xff94a599),
    500: Color(0xff6c8072),
    600: Color(0xff56675b),
    700: Color(0xff435147),
    800: Color(0xff313c35),
    900: Color(0xff222a24),
    950: Color(0xff101512),
  });

  /// The mist swatch, with shade 500 `0xff648085`.
  static const mist = MaterialColor(0xff648085, {
    50: Color(0xfff9fafb),
    100: Color(0xfff0f4f5),
    200: Color(0xffdce5e6),
    300: Color(0xffc1cfd2),
    400: Color(0xff8da5a9),
    500: Color(0xff648085),
    600: Color(0xff4f676b),
    700: Color(0xff3d5155),
    800: Color(0xff2d3c3f),
    900: Color(0xff1e2a2c),
    950: Color(0xff0e1517),
  });

  /// The taupe swatch, with shade 500 `0xff867865`.
  static const taupe = MaterialColor(0xff867865, {
    50: Color(0xfffbfaf9),
    100: Color(0xfff5f3f0),
    200: Color(0xffe7e2dc),
    300: Color(0xffd3cbc0),
    400: Color(0xffaa9e8d),
    500: Color(0xff867865),
    600: Color(0xff6c6050),
    700: Color(0xff554b3e),
    800: Color(0xff40382d),
    900: Color(0xff2c271f),
    950: Color(0xff17130e),
  });

  /// The red swatch, with shade 500 `0xffef4444`.
  static const red = MaterialColor(0xffef4444, {
    50: Color(0xfffef2f2),
    100: Color(0xfffee2e2),
    200: Color(0xfffecaca),
    300: Color(0xfffca5a5),
    400: Color(0xfff87171),
    500: Color(0xffef4444),
    600: Color(0xffdc2626),
    700: Color(0xffb91c1c),
    800: Color(0xff991b1b),
    900: Color(0xff7f1d1d),
    950: Color(0xff450a0a),
  });

  /// The orange swatch, with shade 500 `0xfff97316`.
  static const orange = MaterialColor(0xfff97316, {
    50: Color(0xfffff7ed),
    100: Color(0xffffedd5),
    200: Color(0xfffed7aa),
    300: Color(0xfffdba74),
    400: Color(0xfffb923c),
    500: Color(0xfff97316),
    600: Color(0xffea580c),
    700: Color(0xffc2410c),
    800: Color(0xff9a3412),
    900: Color(0xff7c2d12),
    950: Color(0xff431407),
  });

  /// The amber swatch, with shade 500 `0xfff59e0b`.
  static const amber = MaterialColor(0xfff59e0b, {
    50: Color(0xfffffbeb),
    100: Color(0xfffef3c7),
    200: Color(0xfffde68a),
    300: Color(0xfffcd34d),
    400: Color(0xfffbbf24),
    500: Color(0xfff59e0b),
    600: Color(0xffd97706),
    700: Color(0xffb45309),
    800: Color(0xff92400e),
    900: Color(0xff78350f),
    950: Color(0xff451a03),
  });

  /// The yellow swatch, with shade 500 `0xffeab308`.
  static const yellow = MaterialColor(0xffeab308, {
    50: Color(0xfffefce8),
    100: Color(0xfffef9c3),
    200: Color(0xfffef08a),
    300: Color(0xfffde047),
    400: Color(0xfffacc15),
    500: Color(0xffeab308),
    600: Color(0xffca8a04),
    700: Color(0xffa16207),
    800: Color(0xff854d0e),
    900: Color(0xff713f12),
    950: Color(0xff422006),
  });

  /// The lime swatch, with shade 500 `0xff84cc16`.
  static const lime = MaterialColor(0xff84cc16, {
    50: Color(0xfff7fee7),
    100: Color(0xffecfccb),
    200: Color(0xffd9f99d),
    300: Color(0xffbef264),
    400: Color(0xffa3e635),
    500: Color(0xff84cc16),
    600: Color(0xff65a30d),
    700: Color(0xff4d7c0f),
    800: Color(0xff3f6212),
    900: Color(0xff365314),
    950: Color(0xff1a2e05),
  });

  /// The green swatch, with shade 500 `0xff22c55e`.
  static const green = MaterialColor(0xff22c55e, {
    50: Color(0xfff0fdf4),
    100: Color(0xffdcfce7),
    200: Color(0xffbbf7d0),
    300: Color(0xff86efac),
    400: Color(0xff4ade80),
    500: Color(0xff22c55e),
    600: Color(0xff16a34a),
    700: Color(0xff15803d),
    800: Color(0xff166534),
    900: Color(0xff14532d),
    950: Color(0xff052e16),
  });

  /// The emerald swatch, with shade 500 `0xff10b981`.
  static const emerald = MaterialColor(0xff10b981, {
    50: Color(0xffecfdf5),
    100: Color(0xffd1fae5),
    200: Color(0xffa7f3d0),
    300: Color(0xff6ee7b7),
    400: Color(0xff34d399),
    500: Color(0xff10b981),
    600: Color(0xff059669),
    700: Color(0xff047857),
    800: Color(0xff065f46),
    900: Color(0xff064e3b),
    950: Color(0xff022c22),
  });

  /// The teal swatch, with shade 500 `0xff14b8a6`.
  static const teal = MaterialColor(0xff14b8a6, {
    50: Color(0xfff0fdfa),
    100: Color(0xffccfbf1),
    200: Color(0xff99f6e4),
    300: Color(0xff5eead4),
    400: Color(0xff2dd4bf),
    500: Color(0xff14b8a6),
    600: Color(0xff0d9488),
    700: Color(0xff0f766e),
    800: Color(0xff115e59),
    900: Color(0xff134e4a),
    950: Color(0xff042f2e),
  });

  /// The cyan swatch, with shade 500 `0xff06b6d4`.
  static const cyan = MaterialColor(0xff06b6d4, {
    50: Color(0xffecfeff),
    100: Color(0xffcffafe),
    200: Color(0xffa5f3fc),
    300: Color(0xff67e8f9),
    400: Color(0xff22d3ee),
    500: Color(0xff06b6d4),
    600: Color(0xff0891b2),
    700: Color(0xff0e7490),
    800: Color(0xff155e75),
    900: Color(0xff164e63),
    950: Color(0xff083344),
  });

  /// The sky swatch, with shade 500 `0xff0ea5e9`.
  static const sky = MaterialColor(0xff0ea5e9, {
    50: Color(0xfff0f9ff),
    100: Color(0xffe0f2fe),
    200: Color(0xffbae6fd),
    300: Color(0xff7dd3fc),
    400: Color(0xff38bdf8),
    500: Color(0xff0ea5e9),
    600: Color(0xff0284c7),
    700: Color(0xff0369a1),
    800: Color(0xff075985),
    900: Color(0xff0c4a6e),
    950: Color(0xff082f49),
  });

  /// The blue swatch, with shade 500 `0xff3b82f6`.
  static const blue = MaterialColor(0xff3b82f6, {
    50: Color(0xffeff6ff),
    100: Color(0xffdbeafe),
    200: Color(0xffbfdbfe),
    300: Color(0xff93c5fd),
    400: Color(0xff60a5fa),
    500: Color(0xff3b82f6),
    600: Color(0xff2563eb),
    700: Color(0xff1d4ed8),
    800: Color(0xff1e40af),
    900: Color(0xff1e3a8a),
    950: Color(0xff172554),
  });

  /// The indigo swatch, with shade 500 `0xff6366f1`.
  static const indigo = MaterialColor(0xff6366f1, {
    50: Color(0xffeef2ff),
    100: Color(0xffe0e7ff),
    200: Color(0xffc7d2fe),
    300: Color(0xffa5b4fc),
    400: Color(0xff818cf8),
    500: Color(0xff6366f1),
    600: Color(0xff4f46e5),
    700: Color(0xff4338ca),
    800: Color(0xff3730a3),
    900: Color(0xff312e81),
    950: Color(0xff1e1b4b),
  });

  /// The violet swatch, with shade 500 `0xff8b5cf6`.
  static const violet = MaterialColor(0xff8b5cf6, {
    50: Color(0xfff5f3ff),
    100: Color(0xffede9fe),
    200: Color(0xffddd6fe),
    300: Color(0xffc4b5fd),
    400: Color(0xffa78bfa),
    500: Color(0xff8b5cf6),
    600: Color(0xff7c3aed),
    700: Color(0xff6d28d9),
    800: Color(0xff5b21b6),
    900: Color(0xff4c1d95),
    950: Color(0xff1e1b4b),
  });

  /// The purple swatch, with shade 500 `0xffa855f7`.
  static const purple = MaterialColor(0xffa855f7, {
    50: Color(0xfffaf5ff),
    100: Color(0xfff3e8ff),
    200: Color(0xffe9d5ff),
    300: Color(0xffd8b4fe),
    400: Color(0xffc084fc),
    500: Color(0xffa855f7),
    600: Color(0xff9333ea),
    700: Color(0xff7e22ce),
    800: Color(0xff6b21a8),
    900: Color(0xff581c87),
    950: Color(0xff3b0764),
  });

  /// The fuchsia swatch, with shade 500 `0xffd946ef`.
  static const fuchsia = MaterialColor(0xffd946ef, {
    50: Color(0xfffdf4ff),
    100: Color(0xfffae8ff),
    200: Color(0xfff5d0fe),
    300: Color(0xfff0abfc),
    400: Color(0xffe879f9),
    500: Color(0xffd946ef),
    600: Color(0xffc026d3),
    700: Color(0xffa21caf),
    800: Color(0xff86198f),
    900: Color(0xff701a75),
    950: Color(0xff4a044e),
  });

  /// The pink swatch, with shade 500 `0xffec4899`.
  static const pink = MaterialColor(0xffec4899, {
    50: Color(0xfffdf2f8),
    100: Color(0xfffce7f3),
    200: Color(0xfffbcfe8),
    300: Color(0xfff9a8d4),
    400: Color(0xfff472b6),
    500: Color(0xffec4899),
    600: Color(0xffdb2777),
    700: Color(0xffbe185d),
    800: Color(0xff9d174d),
    900: Color(0xff831843),
    950: Color(0xff500724),
  });

  /// The rose swatch, with shade 500 `0xfff43f5e`.
  static const rose = MaterialColor(0xfff43f5e, {
    50: Color(0xfffff1f2),
    100: Color(0xffffe4e6),
    200: Color(0xfffecdd3),
    300: Color(0xfffda4af),
    400: Color(0xfffb7185),
    500: Color(0xfff43f5e),
    600: Color(0xffe11d48),
    700: Color(0xffbe123c),
    800: Color(0xff9f1239),
    900: Color(0xff881337),
    950: Color(0xff4c0519),
  });
}
