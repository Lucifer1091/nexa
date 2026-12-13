# nexa_services

Device services for Flutter apps built with
[nexa_ui](https://pub.dev/packages/nexa_ui): biometric authentication with a
typed result, image, video and file picking with format and size checks,
URL, email, phone and SMS launching, and `MyPlatformServices`, which connects
nexa_ui components to these plugins.

Part of the [nexa](https://pub.dev/packages/nexa) family.

## Install

```sh
flutter pub add nexa_services
```

## Usage

```dart
import 'package:nexa_services/nexa_services.dart';

// Let MyUpload and MyLinkText pick files and open links.
MyUILayer(theme: theme, platform: const MyPlatformServices(), child: child);

// Biometrics: MyBiometricResult is sealed, so every outcome is handled.
final result = await MyBiometric.authenticate(context: context);
switch (result) {
  case MyBiometricSuccess():
    unlock();
  case MyBiometricLockedOut(:final permanent):
    showLockedOut(permanent);
  case MyBiometricCancelled() ||
      MyBiometricNotEnrolled() ||
      MyBiometricUnavailable() ||
      MyBiometricFailed():
    stayLocked();
}

// Picking: gallery or camera on mobile, a file dialog on desktop and web.
final photo = await MyFileService.pickImage(maxSizeInBytes: 5 << 20);
final pdfs = await MyFileService.pickFiles(allowedExtensions: ['pdf']);

// Launching.
await MyUrlLauncher.launchWebUrl('nexa.dev/docs'); // adds https://
await MyUrlLauncher.launchEmail('support@example.com', subject: 'Hello');
await MyUrlLauncher.launchPhone('+1 555 010 9999');
```

Picked files are `MyPickedFile`s (from nexa_core). `toMyPickedFile()` and
`toXFile()` convert to and from `XFile`.

## Platform setup

These plugins need the usual setup. Add only what your app uses.

**Android**
- Biometrics: `MainActivity` must extend `FlutterFragmentActivity`, and the
  manifest needs `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`.
- Links on Android 11+: declare the schemes you open in a `<queries>` element
  (`https`, `mailto`, `tel`, `sms`) so `canLaunch` checks work.

**iOS**
- `NSFaceIDUsageDescription` for Face ID.
- `NSPhotoLibraryUsageDescription`, plus `NSCameraUsageDescription` and
  `NSMicrophoneUsageDescription` if you capture photos or videos.
- `LSApplicationQueriesSchemes` for schemes you check with `canLaunch`.

**macOS**
- The `com.apple.security.files.user-selected.read-only` entitlement for the
  file dialog.

See each plugin's documentation for details:
[local_auth](https://pub.dev/packages/local_auth),
[image_picker](https://pub.dev/packages/image_picker),
[file_picker](https://pub.dev/packages/file_picker) and
[url_launcher](https://pub.dev/packages/url_launcher).

See [example/main.dart](example/main.dart).

## License

MIT. See [LICENSE](LICENSE).
