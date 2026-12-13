import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_services/nexa_services.dart';
import 'package:nexa_theme/localization.dart';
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
  final List<String> reasons = <String>[];

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    calls += 1;
    reasons.add(localizedReason);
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

    test('toXFile keeps the bytes of an in-memory file with a path', () async {
      // The path is only a label; nothing exists there.
      final picked = MyPickedFile.fromData(
        bytes,
        path: '/does/not/exist/c.txt',
      );
      final xFile = await picked.toXFile();

      expect(await xFile.readAsBytes(), bytes);
    });

    test('a wrapped XFile without a MIME type guesses one', () {
      final picked = XFile('/tmp/photo.PNG').toMyPickedFile();
      expect(picked.mimeType, 'image/png');
      expect(picked.isInMemory, isFalse);
    });

    test('a wrapped XFile without a path is in memory', () {
      expect(XFile.fromData(bytes).toMyPickedFile().isInMemory, isTrue);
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
    test('returns BiometricSuccess when the platform authenticates', () async {
      LocalAuthPlatform.instance = _FakeLocalAuth();
      expect(await Biometric.authenticate(), isA<BiometricSuccess>());
    });

    test('passes the reason to the system prompt', () async {
      final auth = _FakeLocalAuth();
      LocalAuthPlatform.instance = auth;

      await Biometric.authenticate(reason: 'Unlock the vault');

      expect(auth.reasons, ['Unlock the vault']);
    });

    test('uses the English default reason without a context', () async {
      final auth = _FakeLocalAuth();
      LocalAuthPlatform.instance = auth;

      await Biometric.authenticate();

      expect(auth.reasons, [const MyEnglishTranslations().biometricReason]);
    });

    final cases = <LocalAuthExceptionCode, Matcher>{
      LocalAuthExceptionCode.userCanceled: isA<BiometricCancelled>(),
      LocalAuthExceptionCode.timeout: isA<BiometricCancelled>(),
      LocalAuthExceptionCode.noBiometricsEnrolled: isA<BiometricNotEnrolled>(),
      LocalAuthExceptionCode.noCredentialsSet: isA<BiometricNotEnrolled>(),
      LocalAuthExceptionCode.temporaryLockout: isA<BiometricLockedOut>().having(
        (r) => r.permanent,
        'permanent',
        isFalse,
      ),
      LocalAuthExceptionCode.biometricLockout: isA<BiometricLockedOut>().having(
        (r) => r.permanent,
        'permanent',
        isTrue,
      ),
      LocalAuthExceptionCode.noBiometricHardware: isA<BiometricUnavailable>(),
      LocalAuthExceptionCode.deviceError: isA<BiometricFailed>().having(
        (r) => r.error,
        'error',
        isA<LocalAuthException>(),
      ),
    };
    for (final MapEntry(key: code, value: matcher) in cases.entries) {
      test('maps ${code.name} instead of throwing', () async {
        final auth = _FakeLocalAuth(error: LocalAuthException(code: code));
        LocalAuthPlatform.instance = auth;

        expect(await Biometric.authenticate(), matcher);
        expect(auth.calls, 1);
      });
    }
  });
}
