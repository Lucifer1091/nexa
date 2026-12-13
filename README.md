# nexa

A Flutter design system and app toolkit, split into focused packages. This
repository is a [Dart pub workspace](https://dart.dev/tools/pub/workspaces):
each package under `packages/` is published to pub.dev on its own, and
`apps/gallery` is the interactive component catalog.

> Work in progress: nexa is being split out of the private `common_tools`
> package. See [MIGRATION.md](MIGRATION.md) to move an app over.

| Package | What it contains | Needs Flutter |
|---|---|---|
| [nexa_core](packages/nexa_core) | Extensions, utilities, `Either`, `MyPickedFile` | no |
| [nexa_network](packages/nexa_network) | `MyNetworkClient` and its Dio implementation | no |
| [nexa_theme](packages/nexa_theme) | Color schemes, Geist typography, translations | yes |
| [nexa_ui](packages/nexa_ui) | Components, layout, overlays, `MyUILayer` | yes |
| [nexa_services](packages/nexa_services) | Biometrics, file and image picking, URL launching | yes |
| [nexa](packages/nexa) | All of the above in one import | yes |

Requires Flutter 3.50+ and Dart 3.14+.

## Install the UI layer

Use `MyUILayer` from `MaterialApp.builder`. It installs the animated theme,
the toast and loading overlays, the package translations, and the platform
services that `MyUpload` and `MyLinkText` use.

```dart
import 'package:nexa/nexa.dart';

MaterialApp(
  builder: (context, child) => MyUILayer(
    theme: MyColorScheme.fromName('blue'),
    darkTheme: MyColorScheme.fromName('blue', brightness: Brightness.dark),
    platform: const MyPlatformServices(), // from nexa_services
    translationsResolver: (locale) => null, // null: built-in English
    child: child,
  ),
);
```

Apps that use only `nexa_ui` can pass their own `MyPlatformDelegate` instead
of `MyPlatformServices`, or leave `platform` out if they never use `MyUpload`
and give `MyLinkText` an `onLinkTap`.

## Provide an app-owned color scheme

```dart
final base = MyColorScheme.fromName('stone');
final brandScheme = base.copyWith(
  primary: const Color(0xFF983127),
  primaryForeground: const Color(0xFFFAFAF9),
  ring: const Color(0xFF983127),
);

MaterialApp(
  theme: brandScheme.toMaterialTheme(),
  builder: (context, child) => MyUILayer(theme: brandScheme, child: child),
);
```

Overlay calls need a context below `MyUILayer`:

```dart
MyToast.success(context: context, title: 'Saved');
await MyLoadingOverlay.async(context, future: repository.refresh);
```

## Imports

Every package has a main library (`package:nexa_ui/nexa_ui.dart`) and narrower
ones (`package:nexa_ui/components/forms.dart`,
`package:nexa_core/string.dart`, ...). Prefer the narrowest library that
exposes what you need, and never import `package:nexa_*/src/...`.

## Platforms

Android, iOS, web (including Wasm), Windows, macOS and Linux. A feature can
still be limited by the platform (for example biometrics).

## Working in this repository

```sh
flutter pub get                         # resolves the whole workspace
flutter analyze
(cd packages/nexa_ui && flutter test)   # tests run per package
dart run tool/generate_catalog.dart     # regenerate the API catalogue
dart run tool/sync_analysis_options.dart  # after editing tool/package_analysis_options.yaml
cd apps/gallery && flutter run          # the component catalog
```

### Releasing a package

Packages are versioned independently. List the changes under `## Unreleased`
in the package's `CHANGELOG.md`, then:

```sh
dart run tool/release.dart nexa_ui 0.2.0   # bumps pubspec and CHANGELOG
```

It prints the commit and tag commands. Pushing the `nexa_ui-v0.2.0` tag runs
`.github/workflows/publish.yml`, which publishes to pub.dev after approval
in the `pub.dev` environment. If the version leaves the caret range other
packages depend on (0.1.x to 0.2.0), the script raises their constraints;
release them afterwards.

## License

The packages are MIT licensed; see each package's `LICENSE` and
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
