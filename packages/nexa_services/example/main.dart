import 'package:material_ui/material_ui.dart';
import 'package:nexa_services/nexa_services.dart';
import 'package:nexa_ui/nexa_ui.dart';

void main() => runApp(const ServicesExample());

/// MyBiometric sign-in, image picking and links, backed by the platform
/// plugins (`local_auth`, `image_picker`, `file_picker`, `url_launcher`).
///
/// See the package README for the Android and iOS setup these plugins need.
class ServicesExample extends StatelessWidget {
  const ServicesExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = MyColorScheme.fromName('teal');
    return MaterialApp(
      theme: theme.toMaterialTheme(),
      // MyPlatformServices lets nexa_ui components (MyUpload, MyLinkText) use
      // the plugins.
      builder: (context, child) => MyUILayer(
        theme: theme,
        platform: const MyPlatformServices(),
        child: child,
      ),
      home: const ServicesPage(),
    );
  }
}

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  String _status = 'Locked';
  MyPickedFile? _photo;

  Future<void> _unlock() async {
    final result = await MyBiometric.authenticate(
      context: context,
      reason: 'Unlock your notes',
    );
    // MyBiometricResult is sealed: every outcome is handled.
    final status = switch (result) {
      MyBiometricSuccess() => 'Unlocked',
      MyBiometricCancelled() => 'Cancelled',
      MyBiometricNotEnrolled() => 'Set up Face ID or a fingerprint first',
      MyBiometricLockedOut(:final permanent) =>
        permanent ? 'Locked out: use your passcode' : 'Too many attempts',
      MyBiometricUnavailable() => 'Biometrics are not available',
      MyBiometricFailed() => 'Something went wrong',
    };
    if (mounted) setState(() => _status = status);
  }

  Future<void> _pickPhoto() async {
    // Gallery on mobile, a file dialog on desktop and the web. Files over
    // 5 MB or in other formats are rejected (null).
    final photo = await MyFileService.pickImage(maxSizeInBytes: 5 << 20);
    if (mounted) setState(() => _photo = photo ?? _photo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            MyText(_status),
            MyButton(text: 'Unlock', onTap: _unlock),
            MyButton(text: 'Pick a photo', onTap: _pickPhoto),
            if (_photo != null) MyText('Picked ${_photo!.name}'),
            MyButton(
              text: 'Email support',
              type: MyButtonType.outline,
              onTap: () => MyUrlLauncher.launchEmail(
                'support@example.com',
                subject: 'Help with nexa',
              ),
            ),
            const MyLinkText('Read the docs at https://pub.dev/packages/nexa'),
          ],
        ),
      ),
    );
  }
}
