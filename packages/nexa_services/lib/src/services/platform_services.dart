import 'package:nexa_ui/nexa_ui.dart';

import '../utilities/url_launcher/url_launcher.dart';
import 'file_service.dart';

/// The plugin-backed [MyPlatformDelegate]: opens links with `url_launcher`
/// and picks media with `image_picker` / `file_picker` through [FileService].
///
/// Install it once at the app root:
///
/// ```dart
/// MyUILayer(theme: ..., platform: const PlatformServices(), child: ...)
/// ```
final class PlatformServices implements MyPlatformDelegate {
  /// Creates the plugin-backed platform delegate.
  const PlatformServices();

  @override
  Future<bool> openUrl(Uri url) => UrlLauncher.launchUri(url);

  @override
  Future<MyPickedFile?> pickImage() => FileService.pickImage();

  @override
  Future<List<MyPickedFile>> pickImages() async =>
      await FileService.pickMultipleImages() ?? const <MyPickedFile>[];

  @override
  Future<MyPickedFile?> pickVideo() => FileService.pickVideo();
}
