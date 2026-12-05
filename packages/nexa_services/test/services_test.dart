import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_services/nexa_services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

final class _FakeUrlLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final List<String> launched = <String>[];
  bool result = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return result;
  }
}

final class _FakeLocalAuth extends LocalAuthPlatform
    with MockPlatformInterfaceMixin {
  _FakeLocalAuth({this.error});

  final LocalAuthException? error;
  int calls = 0;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    calls += 1;
    if (error != null) throw error!;
    return true;
  }

  @override
  Future<bool> deviceSupportsBiometrics() async => true;

  @override
  Future<bool> isDeviceSupported() async => true;

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async =>
      const <BiometricType>[BiometricType.fingerprint];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('XFile adapter', () {
    final bytes = Uint8List.fromList(utf8.encode('picked'));

    test('toMyPickedFile wraps the XFile without copying', () async {
      // Pickers return path-backed XFiles on native platforms.
      final dir = await Directory.systemTemp.createTemp('nexa_services_test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}${Platform.pathSeparator}a.txt');
      await file.writeAsBytes(bytes);

      final xFile = XFile(file.path, mimeType: 'text/plain');
      final picked = xFile.toMyPickedFile();

      expect(picked.name, 'a.txt');
      expect(picked.mimeType, 'text/plain');
      expect(await picked.readAsString(), 'picked');
      expect(await picked.toXFile(), same(xFile));
    });

    test('toXFile converts a bytes-backed MyPickedFile', () async {
      final picked = MyPickedFile.fromData(bytes, name: 'b.txt');
      final xFile = await picked.toXFile();

      // On native platforms cross_file derives XFile.name from the path and
      // ignores `name` for in-memory files, so only the contents are checked.
      expect(await xFile.readAsBytes(), bytes);
    });
  });

  group('PlatformServices.openUrl', () {
    late _FakeUrlLauncher launcher;

    setUp(() {
      launcher = _FakeUrlLauncher();
      UrlLauncherPlatform.instance = launcher;
    });

    test('launches the URL through url_launcher', () async {
      final opened = await const PlatformServices().openUrl(
        Uri.parse('https://example.com/docs'),
      );

      expect(opened, isTrue);
      expect(launcher.launched, ['https://example.com/docs']);
    });

    test('reports a URL the platform could not open', () async {
      launcher.result = false;
      final opened = await const PlatformServices().openUrl(
        Uri.parse('https://example.com'),
      );
      expect(opened, isFalse);
    });
  });

  group('Biometric.authenticate', () {
    test('returns the platform result', () async {
      LocalAuthPlatform.instance = _FakeLocalAuth();
      expect(await Biometric.authenticate(), isTrue);
    });

    test('catches LocalAuthException instead of throwing', () async {
      final auth = _FakeLocalAuth(
        error: const LocalAuthException(
          code: LocalAuthExceptionCode.noBiometricsEnrolled,
        ),
      );
      LocalAuthPlatform.instance = auth;

      expect(await Biometric.authenticate(), isFalse);
      expect(auth.calls, 1);
    });
  });
}
