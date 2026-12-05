import 'package:material_ui/material_ui.dart';

import 'package:nexa_core/nexa_core.dart';

import './color_schemes/amber.dart';
import './color_schemes/blue.dart';
import './color_schemes/brown.dart';
import './color_schemes/cyan.dart';
import './color_schemes/emerald.dart';
import './color_schemes/fuchsia.dart';
import './color_schemes/gold.dart';
import './color_schemes/green.dart';
import './color_schemes/indigo.dart';
import './color_schemes/lime.dart';
import './color_schemes/mauve.dart';
import './color_schemes/mist.dart';
import './color_schemes/neutral.dart';
import './color_schemes/olive.dart';
import './color_schemes/orange.dart';
import './color_schemes/pink.dart';
import './color_schemes/purple.dart';
import './color_schemes/red.dart';
import './color_schemes/rose.dart';
import './color_schemes/sky.dart';
import './color_schemes/stone.dart';
import './color_schemes/taupe.dart';
import './color_schemes/teal.dart';
import './color_schemes/violet.dart';
import './color_schemes/yellow.dart';
import './color_schemes/zinc.dart';

/// The neutral palettes that can be used as the base of a [MyColorScheme], see
/// [MyColorScheme.fromParts].
enum MyBaseColor {
  /// A pure gray palette.
  neutral,

  /// A warm gray palette.
  stone,

  /// A cool gray palette.
  zinc,

  /// A gray palette with a purple tint.
  mauve,

  /// A gray palette with a green tint.
  olive,

  /// A gray palette with a teal tint.
  mist,

  /// A gray palette with a brown tint.
  taupe,
}

/// The accent palettes that can be combined with a [MyBaseColor], see
/// [MyColorScheme.fromParts].
enum MyAccentColor {
  /// A pure gray palette.
  neutral,

  /// A warm gray palette.
  stone,

  /// A cool gray palette.
  zinc,

  /// A gray palette with a purple tint.
  mauve,

  /// A gray palette with a green tint.
  olive,

  /// A gray palette with a teal tint.
  mist,

  /// A gray palette with a brown tint.
  taupe,

  /// A red accent.
  red,

  /// An orange accent.
  orange,

  /// An amber accent.
  amber,

  /// A yellow accent.
  yellow,

  /// A lime accent.
  lime,

  /// A green accent.
  green,

  /// An emerald accent.
  emerald,

  /// A teal accent.
  teal,

  /// A cyan accent.
  cyan,

  /// A sky blue accent.
  sky,

  /// A blue accent.
  blue,

  /// An indigo accent.
  indigo,

  /// A violet accent.
  violet,

  /// A purple accent.
  purple,

  /// A fuchsia accent.
  fuchsia,

  /// A pink accent.
  pink,

  /// A rose accent.
  rose,

  /// A brown accent.
  brown,

  /// A gold accent.
  gold,
}

/// A set of color tokens that defines the look of a design system theme.
///
/// The tokens follow the shadcn/ui naming: surfaces come with a matching
/// `*Foreground` color used for content drawn on top of them. Built-in schemes
/// are available through [MyColorScheme.fromName] and
/// [MyColorScheme.fromParts].
class MyColorScheme {
  /// Creates a color scheme from every color token.
  const MyColorScheme({
    required this.brightness,
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardForeground,
    required this.popover,
    required this.popoverForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.warning,
    required this.warningForeground,
    required this.success,
    required this.successForeground,
    required this.border,
    required this.input,
    required this.ring,
    required this.selection,
    required this.chart1,
    required this.chart2,
    required this.chart3,
    required this.chart4,
    required this.chart5,
  });

  /// Creates the built-in scheme called [name] for [brightness].
  ///
  /// [name] is case-insensitive and must be one of [schemes], otherwise an
  /// [Exception] is thrown.
  factory MyColorScheme.fromName(
    String name, {
    Brightness brightness = Brightness.light,
  }) {
    return switch (name.lowercase) {
      'amber' =>
        brightness == Brightness.light
            ? const MyAmberColorScheme.light()
            : const MyAmberColorScheme.dark(),
      'blue' =>
        brightness == Brightness.light
            ? const MyBlueColorScheme.light()
            : const MyBlueColorScheme.dark(),
      'brown' =>
        brightness == Brightness.light
            ? const MyBrownColorScheme.light()
            : const MyBrownColorScheme.dark(),
      'cyan' =>
        brightness == Brightness.light
            ? const MyCyanColorScheme.light()
            : const MyCyanColorScheme.dark(),
      'emerald' =>
        brightness == Brightness.light
            ? const MyEmeraldColorScheme.light()
            : const MyEmeraldColorScheme.dark(),
      'fuchsia' =>
        brightness == Brightness.light
            ? const MyFuchsiaColorScheme.light()
            : const MyFuchsiaColorScheme.dark(),
      'gold' =>
        brightness == Brightness.light
            ? const MyGoldColorScheme.light()
            : const MyGoldColorScheme.dark(),
      'green' =>
        brightness == Brightness.light
            ? const MyGreenColorScheme.light()
            : const MyGreenColorScheme.dark(),
      'indigo' =>
        brightness == Brightness.light
            ? const MyIndigoColorScheme.light()
            : const MyIndigoColorScheme.dark(),
      'lime' =>
        brightness == Brightness.light
            ? const MyLimeColorScheme.light()
            : const MyLimeColorScheme.dark(),
      'mauve' =>
        brightness == Brightness.light
            ? const MyMauveColorScheme.light()
            : const MyMauveColorScheme.dark(),
      'mist' =>
        brightness == Brightness.light
            ? const MyMistColorScheme.light()
            : const MyMistColorScheme.dark(),
      'neutral' =>
        brightness == Brightness.light
            ? const MyNeutralColorScheme.light()
            : const MyNeutralColorScheme.dark(),
      'olive' =>
        brightness == Brightness.light
            ? const MyOliveColorScheme.light()
            : const MyOliveColorScheme.dark(),
      'orange' =>
        brightness == Brightness.light
            ? const MyOrangeColorScheme.light()
            : const MyOrangeColorScheme.dark(),
      'pink' =>
        brightness == Brightness.light
            ? const MyPinkColorScheme.light()
            : const MyPinkColorScheme.dark(),
      'purple' =>
        brightness == Brightness.light
            ? const MyPurpleColorScheme.light()
            : const MyPurpleColorScheme.dark(),
      'red' =>
        brightness == Brightness.light
            ? const MyRedColorScheme.light()
            : const MyRedColorScheme.dark(),
      'rose' =>
        brightness == Brightness.light
            ? const MyRoseColorScheme.light()
            : const MyRoseColorScheme.dark(),
      'sky' =>
        brightness == Brightness.light
            ? const MySkyColorScheme.light()
            : const MySkyColorScheme.dark(),
      'stone' =>
        brightness == Brightness.light
            ? const MyStoneColorScheme.light()
            : const MyStoneColorScheme.dark(),
      'taupe' =>
        brightness == Brightness.light
            ? const MyTaupeColorScheme.light()
            : const MyTaupeColorScheme.dark(),
      'teal' =>
        brightness == Brightness.light
            ? const MyTealColorScheme.light()
            : const MyTealColorScheme.dark(),
      'violet' =>
        brightness == Brightness.light
            ? const MyVioletColorScheme.light()
            : const MyVioletColorScheme.dark(),
      'yellow' =>
        brightness == Brightness.light
            ? const MyYellowColorScheme.light()
            : const MyYellowColorScheme.dark(),
      'zinc' =>
        brightness == Brightness.light
            ? const MyZincColorScheme.light()
            : const MyZincColorScheme.dark(),
      _ => throw Exception('Unknown color scheme: $name'),
    };
  }

  /// Creates a scheme from the neutral [base] palette, optionally tinted by
  /// [accent].
  ///
  /// When [accent] is given, its primary, primaryForeground, selection and
  /// chart colors replace those of the base scheme.
  factory MyColorScheme.fromParts({
    required MyBaseColor base,
    MyAccentColor? accent,
    Brightness brightness = Brightness.light,
  }) {
    final baseScheme = MyColorScheme.fromName(
      base.name,
      brightness: brightness,
    );
    if (accent == null) return baseScheme;

    final accentScheme = MyColorScheme.fromName(
      accent.name,
      brightness: brightness,
    );

    return baseScheme.copyWith(
      primary: accentScheme.primary,
      primaryForeground: accentScheme.primaryForeground,
      selection: accentScheme.selection,
      chart1: accentScheme.chart1,
      chart2: accentScheme.chart2,
      chart3: accentScheme.chart3,
      chart4: accentScheme.chart4,
      chart5: accentScheme.chart5,
    );
  }

  /// Creates a scheme from the map produced by [toJson].
  ///
  /// The `brightness` entry falls back to [Brightness.light] when it is missing
  /// or unknown.
  MyColorScheme.fromJson(Map<String, dynamic> json)
    : background = json._col('background'),
      foreground = json._col('foreground'),
      card = json._col('card'),
      cardForeground = json._col('cardForeground'),
      popover = json._col('popover'),
      popoverForeground = json._col('popoverForeground'),
      primary = json._col('primary'),
      primaryForeground = json._col('primaryForeground'),
      secondary = json._col('secondary'),
      secondaryForeground = json._col('secondaryForeground'),
      muted = json._col('muted'),
      mutedForeground = json._col('mutedForeground'),
      accent = json._col('accent'),
      accentForeground = json._col('accentForeground'),
      destructive = json._col('destructive'),
      destructiveForeground = json._col('destructiveForeground'),
      warning = json._col('warning'),
      warningForeground = json._col('warningForeground'),
      success = json._col('success'),
      successForeground = json._col('successForeground'),
      border = json._col('border'),
      input = json._col('input'),
      ring = json._col('ring'),
      selection = json._col('selection'),
      chart1 = json._col('chart1'),
      chart2 = json._col('chart2'),
      chart3 = json._col('chart3'),
      chart4 = json._col('chart4'),
      chart5 = json._col('chart5'),
      brightness =
          Brightness.values
              .where((element) => element.name == json['brightness'])
              .firstOrNull ??
          Brightness.light;

  /// Creates a scheme from a map of token names to colors, as produced by
  /// [toColorMap], for the given [brightness].
  MyColorScheme.fromColors({
    required Map<String, Color> colors,
    required Brightness brightness,
  }) : this(
         brightness: brightness,
         background: colors._col('background'),
         foreground: colors._col('foreground'),
         card: colors._col('card'),
         cardForeground: colors._col('cardForeground'),
         popover: colors._col('popover'),
         popoverForeground: colors._col('popoverForeground'),
         primary: colors._col('primary'),
         primaryForeground: colors._col('primaryForeground'),
         secondary: colors._col('secondary'),
         secondaryForeground: colors._col('secondaryForeground'),
         muted: colors._col('muted'),
         mutedForeground: colors._col('mutedForeground'),
         accent: colors._col('accent'),
         accentForeground: colors._col('accentForeground'),
         destructive: colors._col('destructive'),
         destructiveForeground: colors._col('destructiveForeground'),
         warning: colors._col('warning'),
         warningForeground: colors._col('warningForeground'),
         success: colors._col('success'),
         successForeground: colors._col('successForeground'),
         border: colors._col('border'),
         input: colors._col('input'),
         ring: colors._col('ring'),
         selection: colors._col('selection'),
         chart1: colors._col('chart1'),
         chart2: colors._col('chart2'),
         chart3: colors._col('chart3'),
         chart4: colors._col('chart4'),
         chart5: colors._col('chart5'),
       );

  /// Whether this scheme is meant for a light or a dark theme.
  final Brightness brightness;

  /// Background color of pages and the app as a whole.
  final Color background;

  /// Default color of text and icons drawn on [background].
  final Color foreground;

  /// Background color of cards.
  final Color card;

  /// Color of text and icons drawn on [card].
  final Color cardForeground;

  /// Background color of popovers, dropdowns, menus and dialogs.
  final Color popover;

  /// Color of text and icons drawn on [popover].
  final Color popoverForeground;

  /// Main brand color, used for primary buttons and key interactive elements.
  final Color primary;

  /// Color of text and icons drawn on [primary].
  final Color primaryForeground;

  /// Background color of secondary buttons and less prominent surfaces.
  final Color secondary;

  /// Color of text and icons drawn on [secondary].
  final Color secondaryForeground;

  /// Background color of subdued areas such as tabs, skeletons and
  /// disabled-looking surfaces.
  final Color muted;

  /// Color of secondary text, hints and placeholders.
  final Color mutedForeground;

  /// Background color of hovered or highlighted items such as menu entries and
  /// ghost buttons.
  final Color accent;

  /// Color of text and icons drawn on [accent].
  final Color accentForeground;

  /// Color for dangerous or erroneous actions and states, such as delete
  /// buttons and error messages.
  final Color destructive;

  /// Color of text and icons drawn on [destructive].
  final Color destructiveForeground;

  /// Color for warning states.
  final Color warning;

  /// Color of text and icons drawn on [warning].
  final Color warningForeground;

  /// Color for success states.
  final Color success;

  /// Color of text and icons drawn on [success].
  final Color successForeground;

  /// Color of borders and dividers.
  final Color border;

  /// Border color of input fields.
  final Color input;

  /// Color of the focus ring drawn around focused elements.
  final Color ring;

  /// Color of the text selection highlight.
  final Color selection;

  /// First color of the chart palette.
  final Color chart1;

  /// Second color of the chart palette.
  final Color chart2;

  /// Third color of the chart palette.
  final Color chart3;

  /// Fourth color of the chart palette.
  final Color chart4;

  /// Fifth color of the chart palette.
  final Color chart5;

  /// Returns the scheme as a map of token names to hex strings (`#AARRGGBB`),
  /// plus the `brightness` name.
  ///
  /// The result can be restored with [MyColorScheme.fromJson].
  Map<String, String> toJson() {
    return {
      'background': _hexFromColor(background),
      'foreground': _hexFromColor(foreground),
      'card': _hexFromColor(card),
      'cardForeground': _hexFromColor(cardForeground),
      'popover': _hexFromColor(popover),
      'popoverForeground': _hexFromColor(popoverForeground),
      'primary': _hexFromColor(primary),
      'primaryForeground': _hexFromColor(primaryForeground),
      'secondary': _hexFromColor(secondary),
      'secondaryForeground': _hexFromColor(secondaryForeground),
      'muted': _hexFromColor(muted),
      'mutedForeground': _hexFromColor(mutedForeground),
      'accent': _hexFromColor(accent),
      'accentForeground': _hexFromColor(accentForeground),
      'destructive': _hexFromColor(destructive),
      'destructiveForeground': _hexFromColor(destructiveForeground),
      'warning': _hexFromColor(warning),
      'warningForeground': _hexFromColor(warningForeground),
      'success': _hexFromColor(success),
      'successForeground': _hexFromColor(successForeground),
      'border': _hexFromColor(border),
      'input': _hexFromColor(input),
      'ring': _hexFromColor(ring),
      'selection': _hexFromColor(selection),
      'chart1': _hexFromColor(chart1),
      'chart2': _hexFromColor(chart2),
      'chart3': _hexFromColor(chart3),
      'chart4': _hexFromColor(chart4),
      'chart5': _hexFromColor(chart5),
      'brightness': brightness.name,
    };
  }

  /// Returns the scheme as a map of token names to [Color]s, without
  /// brightness.
  ///
  /// The result can be restored with [MyColorScheme.fromColors].
  Map<String, Color> toColorMap() {
    return {
      'background': background,
      'foreground': foreground,
      'card': card,
      'cardForeground': cardForeground,
      'popover': popover,
      'popoverForeground': popoverForeground,
      'primary': primary,
      'primaryForeground': primaryForeground,
      'secondary': secondary,
      'secondaryForeground': secondaryForeground,
      'muted': muted,
      'mutedForeground': mutedForeground,
      'accent': accent,
      'accentForeground': accentForeground,
      'destructive': destructive,
      'destructiveForeground': destructiveForeground,
      'warning': warning,
      'warningForeground': warningForeground,
      'success': success,
      'successForeground': successForeground,
      'border': border,
      'input': input,
      'ring': ring,
      'selection': selection,
      'chart1': chart1,
      'chart2': chart2,
      'chart3': chart3,
      'chart4': chart4,
      'chart5': chart5,
    };
  }

  /// Creates a copy of this [MyColorScheme] but with the given fields
  /// replaced with the new values.
  MyColorScheme copyWith({
    Brightness? brightness,
    Color? background,
    Color? foreground,
    Color? card,
    Color? cardForeground,
    Color? popover,
    Color? popoverForeground,
    Color? primary,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? muted,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? destructive,
    Color? destructiveForeground,
    Color? warning,
    Color? warningForeground,
    Color? success,
    Color? successForeground,
    Color? border,
    Color? input,
    Color? ring,
    Color? selection,
    Color? chart1,
    Color? chart2,
    Color? chart3,
    Color? chart4,
    Color? chart5,
  }) {
    return MyColorScheme(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      card: card ?? this.card,
      cardForeground: cardForeground ?? this.cardForeground,
      popover: popover ?? this.popover,
      popoverForeground: popoverForeground ?? this.popoverForeground,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      destructive: destructive ?? this.destructive,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      warning: warning ?? this.warning,
      warningForeground: warningForeground ?? this.warningForeground,
      success: success ?? this.success,
      successForeground: successForeground ?? this.successForeground,
      border: border ?? this.border,
      input: input ?? this.input,
      ring: ring ?? this.ring,
      selection: selection ?? this.selection,
      chart1: chart1 ?? this.chart1,
      chart2: chart2 ?? this.chart2,
      chart3: chart3 ?? this.chart3,
      chart4: chart4 ?? this.chart4,
      chart5: chart5 ?? this.chart5,
    );
  }

  /// Linearly interpolates between [a] and [b] by [t], color by color.
  ///
  /// The brightness of [a] is used while [t] is below 0.5, otherwise that of
  /// [b].
  static MyColorScheme lerp(MyColorScheme a, MyColorScheme b, double t) {
    return MyColorScheme(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: Color.lerp(a.background, b.background, t)!,
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
      card: Color.lerp(a.card, b.card, t)!,
      cardForeground: Color.lerp(a.cardForeground, b.cardForeground, t)!,
      popover: Color.lerp(a.popover, b.popover, t)!,
      popoverForeground: Color.lerp(
        a.popoverForeground,
        b.popoverForeground,
        t,
      )!,
      primary: Color.lerp(a.primary, b.primary, t)!,
      primaryForeground: Color.lerp(
        a.primaryForeground,
        b.primaryForeground,
        t,
      )!,
      secondary: Color.lerp(a.secondary, b.secondary, t)!,
      secondaryForeground: Color.lerp(
        a.secondaryForeground,
        b.secondaryForeground,
        t,
      )!,
      muted: Color.lerp(a.muted, b.muted, t)!,
      mutedForeground: Color.lerp(a.mutedForeground, b.mutedForeground, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      accentForeground: Color.lerp(a.accentForeground, b.accentForeground, t)!,
      destructive: Color.lerp(a.destructive, b.destructive, t)!,
      destructiveForeground: Color.lerp(
        a.destructiveForeground,
        b.destructiveForeground,
        t,
      )!,
      warning: Color.lerp(a.warning, b.warning, t)!,
      warningForeground: Color.lerp(
        a.warningForeground,
        b.warningForeground,
        t,
      )!,
      success: Color.lerp(a.success, b.success, t)!,
      successForeground: Color.lerp(
        a.successForeground,
        b.successForeground,
        t,
      )!,
      border: Color.lerp(a.border, b.border, t)!,
      input: Color.lerp(a.input, b.input, t)!,
      ring: Color.lerp(a.ring, b.ring, t)!,
      selection: Color.lerp(a.selection, b.selection, t)!,
      chart1: Color.lerp(a.chart1, b.chart1, t)!,
      chart2: Color.lerp(a.chart2, b.chart2, t)!,
      chart3: Color.lerp(a.chart3, b.chart3, t)!,
      chart4: Color.lerp(a.chart4, b.chart4, t)!,
      chart5: Color.lerp(a.chart5, b.chart5, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyColorScheme &&
        runtimeType == other.runtimeType &&
        brightness == other.brightness &&
        other.background == background &&
        other.foreground == foreground &&
        other.card == card &&
        other.cardForeground == cardForeground &&
        other.popover == popover &&
        other.popoverForeground == popoverForeground &&
        other.primary == primary &&
        other.primaryForeground == primaryForeground &&
        other.secondary == secondary &&
        other.secondaryForeground == secondaryForeground &&
        other.muted == muted &&
        other.mutedForeground == mutedForeground &&
        other.accent == accent &&
        other.accentForeground == accentForeground &&
        other.destructive == destructive &&
        other.destructiveForeground == destructiveForeground &&
        other.warning == warning &&
        other.warningForeground == warningForeground &&
        other.success == success &&
        other.successForeground == successForeground &&
        other.border == border &&
        other.input == input &&
        other.ring == ring &&
        other.selection == selection &&
        chart1 == other.chart1 &&
        chart2 == other.chart2 &&
        chart3 == other.chart3 &&
        chart4 == other.chart4 &&
        chart5 == other.chart5;
  }

  @override
  int get hashCode {
    return brightness.hashCode ^
        background.hashCode ^
        foreground.hashCode ^
        card.hashCode ^
        cardForeground.hashCode ^
        popover.hashCode ^
        popoverForeground.hashCode ^
        primary.hashCode ^
        primaryForeground.hashCode ^
        secondary.hashCode ^
        secondaryForeground.hashCode ^
        muted.hashCode ^
        mutedForeground.hashCode ^
        accent.hashCode ^
        accentForeground.hashCode ^
        destructive.hashCode ^
        destructiveForeground.hashCode ^
        warning.hashCode ^
        warningForeground.hashCode ^
        success.hashCode ^
        successForeground.hashCode ^
        border.hashCode ^
        input.hashCode ^
        ring.hashCode ^
        selection.hashCode ^
        chart1.hashCode ^
        chart2.hashCode ^
        chart3.hashCode ^
        chart4.hashCode ^
        chart5.hashCode;
  }

  @override
  String toString() {
    return 'ColorScheme{brightness: $brightness, background: $background, '
        'foreground: $foreground, card: $card, '
        'cardForeground: $cardForeground, popover: $popover, '
        'popoverForeground: $popoverForeground, primary: $primary, '
        'primaryForeground: $primaryForeground, secondary: $secondary, '
        'secondaryForeground: $secondaryForeground, muted: $muted, '
        'mutedForeground: $mutedForeground, accent: $accent, '
        'accentForeground: $accentForeground, destructive: $destructive, '
        'destructiveForeground: $destructiveForeground, warning: $warning, '
        'warningForeground: $warningForeground, success: $success, '
        'successForeground: $successForeground, border: $border, '
        'input: $input, ring: $ring, selection: $selection, chart1: $chart1, '
        'chart2: $chart2, chart3: $chart3, chart4: $chart4, chart5: $chart5}';
  }

  /// Names of the built-in color schemes accepted by [MyColorScheme.fromName].
  static const List<String> schemes = <String>[
    'amber',
    'blue',
    'brown',
    'cyan',
    'emerald',
    'fuchsia',
    'gold',
    'green',
    'indigo',
    'lime',
    'mauve',
    'mist',
    'neutral',
    'olive',
    'orange',
    'pink',
    'purple',
    'red',
    'rose',
    'sky',
    'stone',
    'taupe',
    'teal',
    'violet',
    'yellow',
    'zinc',
  ];

  /// The palettes that can be used as the base in [MyColorScheme.fromParts].
  static const List<MyBaseColor> baseColors = MyBaseColor.values;

  /// The palettes that can be used as the accent in [MyColorScheme.fromParts].
  static const List<MyAccentColor> accentColors = MyAccentColor.values;
}

String _hexFromColor(Color color) {
  return '#${color.toARGB32().toRadixString(16).toUpperCase()}';
}

extension _MapColorGetter on Map<String, Color> {
  Color _col(String name) {
    final Color? color = this[name];
    assert(color != null, 'ColorScheme: Missing color for $name');
    return color!;
  }
}

extension _DynamicMapColorGetter on Map<String, dynamic> {
  Color _col(String name) {
    String? value = this[name]?.toString();
    assert(value != null, 'ColorScheme: Missing color for $name');

    if (value!.startsWith('#')) value = value.substring(1);

    if (value.length == 6) value = 'FF$value';

    final parse = int.tryParse(value, radix: 16);

    assert(parse != null, 'ColorScheme: Invalid hex color value $value');
    return Color(parse!);
  }
}
