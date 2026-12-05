import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' as services;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

void main() {
  group('CommonUtils', () {
    test('random helpers stay within bounds', () {
      for (var seed = 0; seed < 50; seed++) {
        final i = CommonUtils.randomInt(10, 5, seed);
        expect(i, inInclusiveRange(5, 9));
        final d = CommonUtils.randomDouble(10, 8, seed);
        expect(d, inInclusiveRange(8, 10));
        expect(
          CommonUtils.randomDouble(null, null, seed),
          inInclusiveRange(0, 1),
        );
      }
      expect(CommonUtils.randomInt(3), inInclusiveRange(0, 2));
      expect(CommonUtils.randomBool(1), CommonUtils.randomBool(1));
      expect(CommonUtils.makeNullable(3), 3);
    });

    test('randomString is deterministic per seed but varied', () {
      final s = CommonUtils.randomString(20, 42);
      expect(s, hasLength(20));
      expect(s, CommonUtils.randomString(20, 42));
      expect(s.split('').toSet().length, greaterThan(1));
      expect(CommonUtils.randomString(5), hasLength(5));
    });

    testWidgets('afterBuildCreated runs after the frame', (tester) async {
      var ran = false;
      CommonUtils.afterBuildCreated(() => ran = true);
      expect(ran, isFalse);
      await tester.pumpWidget(const SizedBox());
      expect(ran, isTrue);
    });
  });

  group('MyPlatform', () {
    for (final platform in TargetPlatform.values) {
      test('reports $platform', () {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        expect(MyPlatform.targetPlatform, platform);
        expect(MyPlatform.currentPlatform, isNot('Unknown'));
        expect(MyPlatform.isWeb, isFalse);
        expect(
          MyPlatform.isMobile,
          platform == TargetPlatform.android || platform == TargetPlatform.iOS,
        );
        expect(
          MyPlatform.isDesktop,
          {
            TargetPlatform.macOS,
            TargetPlatform.windows,
            TargetPlatform.linux,
          }.contains(platform),
        );
        expect(MyPlatform.isDesktopOrWeb, MyPlatform.isDesktop);
        expect(
          MyPlatform.isApple,
          platform == TargetPlatform.iOS || platform == TargetPlatform.macOS,
        );
        expect(MyPlatform.isFuchsia, platform == TargetPlatform.fuchsia);
        MyPlatform.printCurrentPlatform();
      });
    }
  });

  group('platform channels', () {
    late List<services.MethodCall> calls;

    setUp(() {
      calls = [];
    });

    testWidgets('System, Vibration and Clipboard reach the platform', (
      tester,
    ) async {
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        services.SystemChannels.platform,
        (call) async {
          calls.add(call);
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String?;
          }
          if (call.method == 'Clipboard.getData') {
            return {'text': clipboard};
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          services.SystemChannels.platform,
          null,
        ),
      );

      var copied = 0;
      await Clipboard.copy('hello', onCopy: () => copied++);
      expect(copied, 1);
      expect(await Clipboard.paste(), 'hello');

      await Vibration.heavyImpact();
      await Vibration.vibrate();
      await Vibration.lightImpact();
      await Vibration.mediumImpact();
      await Vibration.selectionClick();
      expect(
        calls.where((c) => c.method.startsWith('HapticFeedback')).length,
        5,
      );

      System.setDarkStatusBar();
      System.setLightStatusBar();
      await System.showStatusBar();
      await System.hideStatusBar();
      System.enterFullScreen();
      System.exitFullScreen();
      System.setOrientationPortrait();
      System.setOrientationLandscape();
      System.enableRotation();
      await tester.runAsync(
        () => System.setStatusBarColor(
          const Color(0xFF000000),
          delayInMilliSeconds: 0,
        ),
      );
      await tester.pump();
      expect(
        calls.map((c) => c.method).toSet(),
        containsAll([
          'SystemChrome.setEnabledSystemUIOverlays',
          'SystemChrome.setPreferredOrientations',
        ]),
      );
    });

    testWidgets('invokeNativeMethod uses the given channel', (tester) async {
      const channel = services.MethodChannel('nexa.test');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (call) async => '${call.method}:${call.arguments}',
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      expect(
        await System.invokeNativeMethod<String>('nexa.test', 'ping', 1),
        'ping:1',
      );
    });
  });

  test('MyRandomImage builds URLs', () {
    expect(MyRandomImage.picsumImage(10, 20), 'https://picsum.photos/10/20');
    expect(
      MyRandomImage.randomImage(slug: 'a', color: ImageColor.red),
      contains('robohash.org/a.png?size=300x300'),
    );
    expect(MyRandomImage.randomImage(), isNot(contains('color=')));
    expect(
      MyRandomImage.dummyImage(text: 'hi', size: const Size(10, 10)),
      startsWith('https://dummyimage.com/10x10.png/'),
    );
    expect(MyRandomImage.dummyImage(), contains('&text=300x300'));
  });
}
