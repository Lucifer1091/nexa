# nexa

The complete nexa toolkit for Flutter in one import: core utilities, networking, theming, UI components and device services.

> Work in progress: being split out of `common_tools`. See the [repository](https://github.com/Lucifer1091/nexa) for status.

`nexa` only re-exports the other packages of the family. Use it when an app wants everything; depend on a single package to pull in fewer dependencies.

| Package | What it contains | Flutter |
|---|---|---|
| [nexa_core](https://pub.dev/packages/nexa_core) | Extensions, utilities, `Either`, `MyPickedFile` | no |
| [nexa_network](https://pub.dev/packages/nexa_network) | `MyNetworkClient` and its Dio implementation | no |
| [nexa_theme](https://pub.dev/packages/nexa_theme) | Color schemes, Geist typography, translations | yes |
| [nexa_ui](https://pub.dev/packages/nexa_ui) | Components, layout, overlays, `MyUILayer` | yes |
| [nexa_services](https://pub.dev/packages/nexa_services) | Biometrics, file and image picking, URL launching | yes |

## Install

```sh
flutter pub add nexa
```

`nexa_services` uses `local_auth`, `image_picker`, `file_picker` and `url_launcher`; follow their platform setup (Android `FlutterFragmentActivity`, iOS `Info.plist` keys).

## Usage

```dart
import 'package:nexa/nexa.dart';

MaterialApp(
  builder: (context, child) => MyUILayer(
    theme: MyColorScheme.fromName('blue'),
    platform: const MyPlatformServices(),
    child: child,
  ),
  home: const MyHomePage(),
);
```

`MyUILayer` installs the theme, overlays and the platform services that `MyUpload` and `MyLinkText` use. See [example/main.dart](example/main.dart).

## License

MIT. See [LICENSE](LICENSE).
