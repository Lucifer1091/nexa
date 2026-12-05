/// The complete nexa toolkit for Flutter in one import: core utilities,
/// networking, theming, UI components and device services.
///
/// This library only re-exports the other nexa packages. Depend on one of
/// them directly to pull in fewer dependencies:
///
/// - [nexa_core](https://pub.dev/packages/nexa_core): pure-Dart extensions,
///   utilities and data types.
/// - [nexa_network](https://pub.dev/packages/nexa_network): the HTTP client
///   contracts and their Dio implementation (pure Dart).
/// - [nexa_theme](https://pub.dev/packages/nexa_theme): color schemes,
///   typography and translations.
/// - [nexa_ui](https://pub.dev/packages/nexa_ui): components, layout,
///   overlays and Flutter-side extensions.
/// - [nexa_services](https://pub.dev/packages/nexa_services): biometrics,
///   file and image picking, and URL launching.
///
/// Part of the [nexa](https://github.com/Lucifer1091/nexa) package family.
library;

export 'package:nexa_core/nexa_core.dart';
export 'package:nexa_network/nexa_network.dart';
export 'package:nexa_services/nexa_services.dart';
export 'package:nexa_theme/nexa_theme.dart';
export 'package:nexa_ui/nexa_ui.dart';
