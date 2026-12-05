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
        await UrlLauncher.launch(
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
        expect(await UrlLauncher.launch(url), isFalse, reason: '$url');
      }
      expect(launcher.launches, isEmpty);
    });

    test('isNewTab picks the web window name', () async {
      await UrlLauncher.launch('https://a.dev', isNewTab: true);
      await UrlLauncher.launch('https://a.dev', isNewTab: false);
      expect(
        [for (final (_, o) in launcher.launches) o.webOnlyWindowName],
        ['_blank', '_self'],
      );
    });

    test('checkCanLaunch stops when no app handles the URL', () async {
      launcher.canLaunchResult = false;
      expect(
        await UrlLauncher.launch('https://a.dev', checkCanLaunch: true),
        isFalse,
      );
      expect(launcher.launches, isEmpty);
    });

    test('falls back to fallbackMode when the first mode fails', () async {
      launcher.results = {PreferredLaunchMode.inAppWebView: false};
      expect(
        await UrlLauncher.launch(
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
      expect(await UrlLauncher.launch('https://a.dev'), isFalse);
    });
  });

  group('launchWebUrl', () {
    test('adds https:// when the scheme is missing', () async {
      await UrlLauncher.launchWebUrl('nexa.dev/docs');
      expect(launcher.urls.single, 'https://nexa.dev/docs');
    });

    test('opens in a new tab by default on the web', () async {
      await UrlLauncher.launchWebUrl('https://nexa.dev');
      await UrlLauncher.launchWebUrl('https://nexa.dev', newTab: false);
      expect(
        [for (final (_, o) in launcher.launches) o.webOnlyWindowName],
        ['_blank', '_self'],
      );
    });

    test('rejects a blank URL', () async {
      expect(await UrlLauncher.launchWebUrl(' '), isFalse);
    });
  });

  group('launchEmail', () {
    test('composes a mailto URI with subject, body, cc and bcc', () async {
      await UrlLauncher.launchEmail(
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
      expect(await UrlLauncher.launchEmail('not-an-email'), isFalse);
      expect(
        await UrlLauncher.launchEmail('a@nexa.dev', cc: ['broken']),
        isFalse,
      );
      expect(launcher.launches, isEmpty);
    });
  });

  group('phone and SMS', () {
    test('launchPhone strips formatting', () async {
      await UrlLauncher.launchPhone('+1 (555) 010-9999');
      expect(Uri.parse(launcher.urls.single).scheme, 'tel');
      expect(Uri.parse(launcher.urls.single).path, '+15550109999');
    });

    test('launchSms adds the message body', () async {
      await UrlLauncher.launchSms('+15550109999', message: 'On my way');
      final uri = Uri.parse(launcher.urls.single);
      expect(uri.scheme, 'sms');
      expect(uri.queryParameters['body'], 'On my way');
    });

    test('rejects numbers without digits', () async {
      expect(await UrlLauncher.launchPhone('call me'), isFalse);
      expect(await UrlLauncher.launchSms(''), isFalse);
      expect(launcher.launches, isEmpty);
    });
  });

  group('launchFilePath', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('opens an existing file on desktop', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      final dir = await Directory.systemTemp.createTemp('nexa_launch');
      addTearDown(() => dir.delete(recursive: true));
      final file = await File('${dir.path}/a.txt').writeAsString('x');

      expect(await UrlLauncher.launchFilePath(file.path), isTrue);
      expect(Uri.parse(launcher.urls.single).scheme, 'file');
    });

    test('rejects missing files and non-desktop platforms', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(await UrlLauncher.launchFilePath('/no/such/file'), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(await UrlLauncher.launchFilePath('/tmp'), isFalse);
      expect(launcher.launches, isEmpty);
    });
  });

  test('canLaunch and supportsMode ask the platform', () async {
    expect(await UrlLauncher.canLaunch('https://a.dev'), isTrue);
    expect(await UrlLauncher.canLaunch(''), isFalse);
    launcher.canLaunchResult = false;
    expect(await UrlLauncher.canLaunch('https://a.dev'), isFalse);

    expect(await UrlLauncher.supportsMode(MyLaunchMode.inAppWebView), isTrue);
    expect(
      await UrlLauncher.supportsMode(MyLaunchMode.inAppBrowserView),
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
      () => UrlLauncher.launchWithFeedback(context, 'https://a.dev'),
    );
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);

    launcher.results = {PreferredLaunchMode.platformDefault: false};
    await tester.runAsync(
      () => UrlLauncher.launchWithFeedback(
        context,
        'https://a.dev',
        errorMessage: 'Could not open the docs',
      ),
    );
    await tester.pump();
    expect(find.text('Could not open the docs'), findsOneWidget);
  });
}
