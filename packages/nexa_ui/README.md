# nexa_ui

A Flutter component library: about 90 widgets (buttons, inputs, pickers,
dialogs, sheets, toasts, tables, trees, swipers, …) plus layout helpers,
animations and overlays, all themed by
[nexa_theme](https://pub.dev/packages/nexa_theme) in light and dark.

Part of the [nexa](https://pub.dev/packages/nexa) family.

## Install

```sh
flutter pub add nexa_ui
```

Some components use Material Icons, so keep `uses-material-design: true` in
the `flutter:` section of your app's `pubspec.yaml` (new Flutter apps have it
already).

## Setup

Install `MyUILayer` once, above your routes. It provides the theme, the
overlay hosts for toasts, dialogs and popovers, translations, and (optionally)
the platform services some components use.

```dart
import 'package:nexa_ui/nexa_ui.dart';

MaterialApp(
  theme: light.toMaterialTheme(),
  darkTheme: dark.toMaterialTheme(),
  builder: (context, child) => MyUILayer(
    theme: light,
    darkTheme: dark,
    // Optional: with nexa_services, MyUpload and MyLinkText can pick files
    // and open links.
    // platform: const MyPlatformServices(),
    child: child,
  ),
  home: const HomePage(),
);
```

## Usage

```dart
MyInput(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  onChanged: (value) => email = value,
);

MyButton(text: 'Sign up', onTap: submit);
MyButton(text: 'Cancel', type: MyButtonType.ghost, onTap: close);

MyToast.show(context: context, title: const MyText('Saved'));
```

Import everything with `package:nexa_ui/nexa_ui.dart`, or one area at a time:
`components.dart` (or `components/actions.dart`, `data_display.dart`,
`feedback.dart`, `forms.dart`, `media.dart`, `navigation.dart`),
`layout.dart`, `theme.dart`, `utilities.dart`, `files.dart` and
`extensions/{context,date,iterable,widget}.dart`.

The components are documented in the API reference, and
`apps/gallery` in the [repository](https://github.com/Lucifer1091/nexa) shows
every one of them. Several began as ports of
[TDesign Flutter](https://github.com/Tencent/tdesign-flutter) and
[flutter_swiper](https://pub.dev/packages/flutter_swiper) (both MIT); see
LICENSE.

## License

MIT. See [LICENSE](LICENSE).
