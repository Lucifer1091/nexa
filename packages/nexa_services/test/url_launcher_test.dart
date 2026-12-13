import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_services/url_launcher.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// Records every launch; [results] decides the outcome per mode.
final class _FakeLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final List<(String url, LaunchOptions options)> launches = [];
  Map<PreferredLaunchMode, bool> results = {};
  bool canLaunchResult = true;
  bool throwOnLaunch = false;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => canLaunchResult;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launches.add((url, options));
    if (throwOnLaunch) throw StateError('no handler');
    return results[options.mode] ?? true;
  }

  @override
  Future<bool> supportsMode(PreferredLaunchMode mode) async =>
      mode != PreferredLaunchMode.inAppBrowserView;

  List<String> get urls => [for (final (url, _) in launches) url];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeLauncher launcher;
  setUp(() => UrlLauncherPlatform.instance = launcher = _FakeLauncher());

  group('launch', () {
    test('launches a valid URL with the requested mode', () async {
      expect(
        await MyUrlLauncher.launch(
          'https://nexa.dev/docs',
          mode: MyLaunchMode.externalApplication,
        ),
        isTrue,
      );
      final (url, options) = launcher.launches.single;
      expect(url, 'https://nexa.dev/docs');
      expect(options.mode, PreferredLaunchMode.externalApplication);
    });

    test('rejects empty and malformed URLs without launching', () async {
      for (final url in [null, '', '   ', 'http://[::1']) {
        expect(await MyUrlLauncher.launch(url), isFalse, reason: '$url');
      }
      expect(launcher.launches, isEmpty);
    });

    test('webOnlyWindowName picks the web window', () async {
      await MyUrlLauncher.launch('https://a.dev', webOnlyWindowName: '_blank');
      await MyUrlLauncher.launch('https://a.dev', webOnlyWindowName: '_self');
      expect(
        [for (final (_, o) in launcher.launches) o.webOnlyWindowName],
        ['_blank', '_self'],
      );
    });

    test('checkCanLaunch stops when no app handles the URL', () async {
      launcher.canLaunchResult = false;
      expect(
        await MyUrlLauncher.launch('https://a.dev', checkCanLaunch: true),
        isFalse,
      );
      expect(launcher.launches, isEmpty);
    });

    test('falls back to fallbackMode when the first mode fails', () async {
      launcher.results = {PreferredLaunchMode.inAppWebView: false};
      expect(
        await MyUrlLauncher.launch(
          'https://a.dev',
          mode: MyLaunchMode.inAppWebView,
          fallbackMode: MyLaunchMode.externalApplication,
        ),
        isTrue,
      );
      expect(
        [for (final (_, o) in launcher.launches) o.mode],
        [
          PreferredLaunchMode.inAppWebView,
          PreferredLaunchMode.externalApplication,
        ],
      );
    });

    test('a platform exception is reported as false', () async {
      launcher.throwOnLaunch = true;
      expect(await MyUrlLauncher.launch('https://a.dev'), isFalse);
    });
  });

  group('launchWebUrl', () {
    test('adds https:// when the scheme is missing', () async {
      await MyUrlLauncher.launchWebUrl('nexa.dev/docs');
      expect(launcher.urls.single, 'https://nexa.dev/docs');
    });

    test('treats host:port without a scheme as a host', () async {
      for (final url in [
        'example.com:8080/x',
        'localhost:3000',
        'localhost:3000?q=1',
      ]) {
        expect(await MyUrlLauncher.launchWebUrl(url), isTrue, reason: url);
      }
      expect(launcher.urls, [
        'https://example.com:8080/x',
        'https://localhost:3000',
        'https://localhost:3000?q=1',
      ]);
    });

    test('keeps a real scheme', () async {
      await MyUrlLauncher.launchWebUrl('http://nexa.dev');
      expect(launcher.urls.single, 'http://nexa.dev');
      expect(await MyUrlLauncher.launchWebUrl('mailto:a@b.dev'), isFalse);
    });

    test('opens in a new tab by default on the web', () async {
      await MyUrlLauncher.launchWebUrl('https://nexa.dev');
      await MyUrlLauncher.launchWebUrl('https://nexa.dev', newTab: false);
      expect(
        [for (final (_, o) in launcher.launches) o.webOnlyWindowName],
        ['_blank', '_self'],
      );
    });

    test('rejects a blank URL', () async {
      expect(await MyUrlLauncher.launchWebUrl(' '), isFalse);
    });
  });

  group('launchEmail', () {
    test('composes a mailto URI with subject, body, cc and bcc', () async {
      await MyUrlLauncher.launchEmail(
        ' team@nexa.dev ',
        subject: 'Hello there',
        body: 'Line & more',
        cc: ['a@nexa.dev'],
        bcc: ['b@nexa.dev'],
      );
      final uri = Uri.parse(launcher.urls.single);
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'team@nexa.dev');
      expect(uri.queryParameters, {
        'subject': 'Hello there',
        'body': 'Line & more',
        'cc': 'a@nexa.dev',
        'bcc': 'b@nexa.dev',
      });
    });

    test('rejects an invalid address or cc', () async {
      expect(await MyUrlLauncher.launchEmail('not-an-email'), isFalse);
      expect(
        await MyUrlLauncher.launchEmail('a@nexa.dev', cc: ['broken']),
        isFalse,
      );
      expect(launcher.launches, isEmpty);
    });
  });

  group('phone and SMS', () {
    test('launchPhone strips formatting', () async {
      await MyUrlLauncher.launchPhone('+1 (555) 010-9999');
      expect(Uri.parse(launcher.urls.single).scheme, 'tel');
      expect(Uri.parse(launcher.urls.single).path, '+15550109999');
    });

    test('launchSms adds the message body', () async {
      await MyUrlLauncher.launchSms('+15550109999', message: 'On my way');
      final uri = Uri.parse(launcher.urls.single);
      expect(uri.scheme, 'sms');
      expect(uri.queryParameters['body'], 'On my way');
    });

    test('rejects numbers without digits', () async {
      expect(await MyUrlLauncher.launchPhone('call me'), isFalse);
      expect(await MyUrlLauncher.launchSms(''), isFalse);
      expect(await MyUrlLauncher.launchPhone('12'), isFalse);
      expect(await MyUrlLauncher.launchPhone('1234567890123456'), isFalse);
      expect(launcher.launches, isEmpty);
    });

    test('launchPhone allows short numbers, USSD codes and pauses', () async {
      for (final number in [
        '112',
        '911',
        '*123#',
        '555 0100,,42',
        '+1 555;9',
      ]) {
        expect(await MyUrlLauncher.launchPhone(number), isTrue, reason: number);
      }
      expect(
        // `#` is percent-encoded in a tel: URI, as RFC 3966 requires.
        [
          for (final url in launcher.urls)
            Uri.decodeComponent(Uri.parse(url).path),
        ],
        ['112', '911', '*123#', '5550100,,42', '+1555;9'],
      );
    });

    test('launchSms keeps only digits and allows short codes', () async {
      await MyUrlLauncher.launchSms('*12#34');
      expect(Uri.parse(launcher.urls.single).path, '1234');
    });
  });

  group('launchFilePath', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('opens an existing file on desktop', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      final dir = await Directory.systemTemp.createTemp('nexa_launch');
      addTearDown(() => dir.delete(recursive: true));
      final file = await File('${dir.path}/a.txt').writeAsString('x');

      expect(await MyUrlLauncher.launchFilePath(file.path), isTrue);
      expect(Uri.parse(launcher.urls.single).scheme, 'file');
    });

    test('rejects missing files and non-desktop platforms', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(await MyUrlLauncher.launchFilePath('/no/such/file'), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(await MyUrlLauncher.launchFilePath('/tmp'), isFalse);
      expect(launcher.launches, isEmpty);
    });
  });

  test('canLaunch and supportsMode ask the platform', () async {
    expect(await MyUrlLauncher.canLaunch('https://a.dev'), isTrue);
    expect(await MyUrlLauncher.canLaunch(''), isFalse);
    launcher.canLaunchResult = false;
    expect(await MyUrlLauncher.canLaunch('https://a.dev'), isFalse);

    expect(await MyUrlLauncher.supportsMode(MyLaunchMode.inAppWebView), isTrue);
    expect(
      await MyUrlLauncher.supportsMode(MyLaunchMode.inAppBrowserView),
      isFalse,
    );
  });

  testWidgets('launchWithFeedback shows a SnackBar only on failure', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    await tester.runAsync(
      () => MyUrlLauncher.launchWithFeedback(context, 'https://a.dev'),
    );
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);

    launcher.results = {PreferredLaunchMode.platformDefault: false};
    await tester.runAsync(
      () => MyUrlLauncher.launchWithFeedback(
        context,
        'https://a.dev',
        errorMessage: 'Could not open the docs',
      ),
    );
    await tester.pump();
    expect(find.text('Could not open the docs'), findsOneWidget);
  });
}
