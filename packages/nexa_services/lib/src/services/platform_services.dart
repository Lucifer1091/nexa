import 'package:nexa_ui/nexa_ui.dart';

import '../utilities/url_launcher/url_launcher.dart';
import 'file_service.dart';

/// The plugin-backed [MyPlatformDelegate]: opens links with `url_launcher`
/// and picks media with `image_picker` / `file_picker` through [MyFileService].
///
/// Install it once at the app root:
///
/// ```dart
/// MyUILayer(theme: ..., platform: const MyPlatformServices(), child: ...)
/// ```
final class MyPlatformServices implements MyPlatformDelegate {
  /// Creates the plugin-backed platform delegate.
  const MyPlatformServices();

  @override
  Future<bool> openUrl(Uri url) => MyUrlLauncher.launchUri(url);

  @override
  Future<MyPickedFile?> pickImage() => MyFileService.pickImage();

  @override
  Future<List<MyPickedFile>> pickImages() => MyFileService.pickMultipleImages();

  @override
  Future<MyPickedFile?> pickVideo() => MyFileService.pickVideo();
}
