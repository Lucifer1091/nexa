/// Device services for nexa apps: biometric authentication, image, video and
/// file picking, URL launching and image conversion.
///
/// Pass [MyPlatformServices] to `MyUILayer(platform: ...)` so components such
/// as `MyUpload` and `MyLinkText` can pick files and open links.
///
/// This package uses native plugins (local_auth, image_picker, file_picker,
/// url_launcher) that need platform setup; see the README.
///
/// Part of the [nexa](https://github.com/Lucifer1091/nexa) package family.
library;

import 'src/services/platform_services.dart';

export 'src/services/biometric.dart';
export 'src/services/file_service.dart';
export 'src/services/image_converter.dart';
export 'src/services/platform_services.dart';
export 'src/services/x_file_adapter.dart';
export 'url_launcher.dart';
