# nexa_theme

The design tokens of the nexa family: 26 color schemes in light and dark,
composable from a base and an accent color; Geist and Geist Mono typography
(bundled, no network fetch); `BuildContext` shortcuts; and the translatable
strings that nexa components show.

Part of the [nexa](https://pub.dev/packages/nexa) family. Most apps use it
through [nexa_ui](https://pub.dev/packages/nexa_ui), whose `MyUILayer` installs
the theme for you.

## Install

```sh
flutter pub add nexa_theme
```

## Usage

```dart
import 'package:nexa_theme/nexa_theme.dart';

// A named scheme, or a base (7 neutrals) combined with an accent (26 colors).
final blue = MyColorScheme.fromName('blue');
final custom = MyColorScheme.fromParts(
  base: MyBaseColor.zinc,
  accent: MyAccentColor.violet,
  brightness: Brightness.dark,
);

MyTheme(
  data: MyThemeData(colorScheme: custom),
  child: MaterialApp(
    theme: custom.toMaterialTheme(), // Material widgets match the tokens
    home: const HomePage(),
  ),
);

// Anywhere below:
context.theme.colorScheme.primary;
context.textTheme.titleLarge; // Geist text styles
```

- **Typography:** `MyTypography.geist()` (default), `MyTypography.custom(...)`
  for your own font family, and `scale`/`copyWith` to adjust it.
- **Animated switching:** `MyThemeAnimation` interpolates between schemes.
- **Colors:** `MyColorScheme.toColorMap`/`fromJson` for storing a scheme,
  plus color helpers (`'#1565C0'.fromHex()`, `lighten`, `darken`, `mix`).
- **Translations:** `MyTranslations` holds every user-visible string in
  English by default. Provide others per locale with a
  `MyTranslationsResolver` (via `MyUILayer` in nexa_ui, or
  `MyLocalizationsDelegate`).

Geist and Geist Mono ship as variable fonts (one upright and one italic file
each, about 700 KB in all) that cover every weight from 100 to 900. Their
font families are `packages/nexa_theme/Geist` and
`packages/nexa_theme/GeistMono`.

See [example/main.dart](example/main.dart).

## License

MIT. See [LICENSE](LICENSE). Geist is licensed under the SIL Open Font
License 1.1; see LICENSE for the notice.
