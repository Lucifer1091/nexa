import 'dart:io';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:nexa_ui/src/widgets/components/image_viewer/my_gallery_view_wrapper.dart';

import '../support/pump.dart';

/// Encodes a [width] x [height] PNG.
Future<Uint8List> _pngOf(WidgetTester tester, int width, int height) async {
  final Uint8List? bytes = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = Colors.red,
    );
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(width, height);
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

/// Pumps until every [RawImage] has a decoded image, and returns their
/// pixel sizes in tree order.
Future<List<Size>> _decodedSizes(WidgetTester tester) async {
  for (var i = 0; i < 50; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    final images = tester.widgetList<RawImage>(find.byType(RawImage));
    if (images.isNotEmpty && images.every((image) => image.image != null)) {
      return [
        for (final image in images)
          Size(image.image!.width.toDouble(), image.image!.height.toDouble()),
      ];
    }
  }
  fail('images did not decode');
}

Future<void> _disposeImages(WidgetTester tester) async {
  await disposeApp(tester);
  imageCache
    ..clear()
    ..clearLiveImages();
}

const _lorem =
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod '
    'tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim '
    'veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea '
    'commodo consequat. Duis aute irure dolor in reprehenderit in voluptate.';

void main() {
  group('MyImage decode size', () {
    testWidgets('decodes at the shown size times the device pixel ratio', (
      tester,
    ) async {
      final big = await _pngOf(tester, 400, 200);
      final small = await _pngOf(tester, 20, 10);
      setSurface(tester, const Size(400, 400));
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = const Size(800, 800);
      await tester.pumpWidget(
        buildTestApp(
          Column(
            children: [
              // Covers 80x80 device pixels: scaled by 0.4, aspect kept.
              MyImage(
                source: big,
                type: MyImageType.circle,
                width: 40,
                height: 40,
              ),
              // An explicit cacheWidth wins.
              MyImage(source: big, type: MyImageType.square, cacheWidth: 100),
              // Never upscaled.
              MyImage(source: small, type: MyImageType.square),
              // BoxFit.none paints at the pixel size: left alone.
              MyImage(source: big, type: MyImageType.clip, width: 40),
            ],
          ),
        ),
      );
      final sizes = await _decodedSizes(tester);
      expect(sizes, const [
        Size(160, 80),
        Size(100, 50),
        Size(20, 10),
        Size(400, 200),
      ]);
      await _disposeImages(tester);
    });

    testWidgets('cached network images get the decode size and every option', (
      tester,
    ) async {
      // flutter_cache_manager keeps its files in a temporary directory.
      final dir = Directory.systemTemp.createTempSync('nexa_ui_cache');
      addTearDown(() => dir.deleteSync(recursive: true));
      const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        pathProvider,
        (_) async => dir.path,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          pathProvider,
          null,
        ),
      );
      final opacity = const AlwaysStoppedAnimation<double>(0.5);
      Widget frame(BuildContext _, Widget child, int? _, bool _) =>
          KeyedSubtree(key: const Key('frame'), child: child);
      await pumpApp(
        tester,
        MyImage(
          source: 'https://example.invalid/avatar.png',
          type: MyImageType.circle,
          width: 48,
          height: 48,
          semanticLabel: 'avatar',
          opacity: opacity,
          isAntiAlias: true,
          gaplessPlayback: true,
          frameBuilder: frame,
          error: const SizedBox(),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      // 48 logical pixels at the default test view's ratio (3).
      expect(image.image.toString(), contains('CachedNetworkImageProvider'));
      expect(image.image.toString(), contains('144x144'));
      expect(image.semanticLabel, 'avatar');
      expect(image.opacity, same(opacity));
      expect(image.isAntiAlias, isTrue);
      expect(image.gaplessPlayback, isTrue);
      // The caller's frameBuilder runs inside the fade-in builder.
      final context = tester.element(find.byType(Image));
      const child = SizedBox();
      expect(
        find.byKey(const Key('frame')).evaluate(),
        isEmpty,
        reason: 'not loaded yet',
      );
      final built = image.frameBuilder!(context, child, 0, true);
      expect((built as KeyedSubtree).key, const Key('frame'));
      // Let the (failing) download settle before disposing.
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
      }
      await _disposeImages(tester);
    });
  });

  testWidgets('GalleryImageViewWrapper builds only the visible thumbnails', (
    tester,
  ) async {
    final items = [
      for (var i = 0; i < 500; i++)
        MyImageModel(heroTag: 'hero$i', source: Icons.star, index: i),
    ];
    await pumpApp(
      tester,
      GalleryImageViewWrapper(
        galleryItems: items,
        minScale: 1,
        maxScale: 3,
        radius: BorderRadius.zero,
        reverse: false,
        showListInGalley: true,
        showAppBar: false,
        closeWhenSwipeUp: false,
        closeWhenSwipeDown: false,
      ),
      size: const Size(400, 800),
    );
    final strip = find.byType(ListView);
    final thumbnails = find.descendant(
      of: strip,
      matching: find.byType(MyImage),
    );
    // 400 / 80 visible plus the cache extent, not 500.
    expect(thumbnails.evaluate().length, lessThan(20));
    expect(tester.widget<ListView>(strip).itemExtent, 80);

    // Tapping a thumbnail still selects its page and enlarges it.
    await tester.tap(thumbnails.at(3));
    await tester.pumpAndSettle();
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 3);
    expect(tester.widget<MyImage>(thumbnails.at(3)).width, 70);
    expect(tester.getSize(thumbnails.at(2)).width, 60);
    await disposeApp(tester);
  });

  group('MyTimeCounter updates', () {
    testWidgets('an HH:mm:ss counter rebuilds once a second, not per frame', (
      tester,
    ) async {
      final changes = <int>[];
      var rebuilds = 0;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        if (element.widget is MyTimeCounter) rebuilds++;
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      await pumpApp(
        tester,
        MyTimeCounter(time: 3600 * 1000, onChange: changes.add),
      );
      rebuilds = 0;
      // Three seconds of 60 fps frames.
      for (var i = 0; i < 180; i++) {
        await tester.pump(const Duration(microseconds: 16667));
      }
      // The display truncates: 01:00:00, then 00:59:59 after 1 ms, then one
      // change per second.
      expect(changes, hasLength(lessThanOrEqualTo(4)));
      expect(rebuilds, lessThanOrEqualTo(4));
      expect(find.text('57'), findsOneWidget);
      // Between changes nothing asks for a frame.
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await disposeApp(tester);
    });

    testWidgets('time comes from the wall clock, so it survives suspension', (
      tester,
    ) async {
      // A wall clock that can jump ahead without timers firing, like an app
      // that was suspended.
      var suspended = Duration.zero;
      final wallClock = Clock(() => tester.binding.clock.now().add(suspended));
      await withClock(wallClock, () async {
        await pumpApp(
          tester,
          const MyTimeCounter(time: 60 * 1000, format: 'ss'),
        );
        await tester.pump(const Duration(milliseconds: 1500));
        expect(find.text('58'), findsOneWidget);

        suspended = const Duration(seconds: 30);
        await tester.pump(const Duration(milliseconds: 1000));
        expect(find.text('27'), findsOneWidget);
        await disposeApp(tester);
      });
    });

    testWidgets('milliseconds and custom content still update per frame', (
      tester,
    ) async {
      final changes = <int>[];
      await pumpApp(
        tester,
        MyTimeCounter(
          time: 10000,
          format: 'ss',
          millisecond: true,
          onChange: changes.add,
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(changes.length, greaterThanOrEqualTo(9));
      await disposeApp(tester);
    });

    testWidgets('updateInterval sets the update rate', (tester) async {
      final changes = <int>[];
      await pumpApp(
        tester,
        MyTimeCounter(
          time: 10000,
          content: (time) => Text('$time'),
          updateInterval: const Duration(milliseconds: 500),
          onChange: changes.add,
        ),
      );
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(microseconds: 16667));
      }
      // About two seconds: the first update after 1 ms, then one per 500 ms.
      expect(changes, [9999, 9499, 8999, 8499]);
      await disposeApp(tester);
    });
  });

  group('MyChatGroup layout', () {
    Widget group(MyAxisAlignmentDirectional avatarAlignment) => MyChatGroup(
      avatarAlignment: avatarAlignment,
      avatarSpacing: 10,
      avatarPrefix: const SizedBox(key: Key('prefix'), width: 20, height: 20),
      avatarSuffix: const SizedBox(key: Key('suffix'), width: 30, height: 30),
      children: const [
        MyChatBubble(child: SizedBox(height: 40)),
        MyChatBubble(child: SizedBox(height: 40)),
      ],
    );

    testWidgets('aligns avatars without IntrinsicHeight', (tester) async {
      await pumpApp(
        tester,
        ListView(
          children: [
            SizedBox(width: 300, child: group(MyAxisAlignmentDirectional.end)),
            group(MyAxisAlignmentDirectional.start),
            group(MyAxisAlignmentDirectional.center),
          ],
        ),
        size: const Size(300, 600),
      );
      expect(find.byType(IntrinsicHeight), findsNothing);

      final groups = find.byType(MyChatGroup);
      final prefixes = find.byKey(const Key('prefix'));
      final suffixes = find.byKey(const Key('suffix'));
      for (var i = 0; i < 3; i++) {
        final Rect box = tester.getRect(groups.at(i));
        final Rect prefix = tester.getRect(prefixes.at(i));
        final Rect suffix = tester.getRect(suffixes.at(i));
        expect(box.width, 300);
        expect(prefix.left, box.left);
        expect(suffix.right, box.right);
        switch (i) {
          case 0:
            expect(prefix.bottom, box.bottom);
            expect(suffix.bottom, box.bottom);
          case 1:
            expect(prefix.top, box.top);
            expect(suffix.top, box.top);
          case 2:
            expect(prefix.center.dy, box.center.dy);
            expect(suffix.center.dy, box.center.dy);
        }
      }
      // The bubbles take the width the avatars and spacing leave.
      final bubbles = find.descendant(
        of: groups.first,
        matching: find.byType(Column),
      );
      expect(tester.getSize(bubbles.first).width, 300 - 20 - 30 - 2 * 10);
      expect(tester.getTopLeft(bubbles.first).dx, 30);
      await disposeApp(tester);
    });
  });

  group('MyReadMoreText', () {
    testWidgets('caches the line measurement across rebuilds and toggles', (
      tester,
    ) async {
      Widget text({double width = 200}) => SizedBox(
        width: width,
        child: const MyReadMoreText(
          _lorem,
          trimMode: MyTrimMode.line,
          selectable: false,
        ),
      );
      final start = MyReadMoreTextState.debugMeasureCount;
      await pumpApp(tester, text());
      expect(MyReadMoreTextState.debugMeasureCount - start, 1);

      // Rebuilding with the same input does not measure again.
      await tester.pumpWidget(buildTestApp(text()));
      await tester.pumpWidget(buildTestApp(text()));
      expect(MyReadMoreTextState.debugMeasureCount - start, 1);

      // Neither does tapping the link, which is a plain Text.rich here.
      expect(find.byType(SelectableText), findsNothing);
      await tester.tapOnText(find.textRange.ofSubstring('read more'));
      await tester.pump();
      expect(find.textContaining('read less', findRichText: true), findsOne);
      await tester.tapOnText(find.textRange.ofSubstring('read less'));
      await tester.pump();
      expect(find.textContaining('read more', findRichText: true), findsOne);
      expect(MyReadMoreTextState.debugMeasureCount - start, 1);

      // A new width does.
      await tester.pumpWidget(buildTestApp(text(width: 250)));
      expect(MyReadMoreTextState.debugMeasureCount - start, 2);
      await disposeApp(tester);
    });

    testWidgets('length mode does not measure and stays selectable', (
      tester,
    ) async {
      final start = MyReadMoreTextState.debugMeasureCount;
      await pumpApp(tester, const MyReadMoreText(_lorem, trimLength: 20));
      expect(MyReadMoreTextState.debugMeasureCount, start);
      expect(find.byType(SelectableText), findsOneWidget);
      // The link of the default (selectable) text still works.
      final span = tester
          .widget<SelectableText>(find.byType(SelectableText))
          .textSpan!;
      TapGestureRecognizer? recognizer;
      span.visitChildren((child) {
        if (child is TextSpan && child.recognizer != null) {
          recognizer = child.recognizer as TapGestureRecognizer?;
        }
        return true;
      });
      recognizer!.onTap!();
      await tester.pump();
      expect(find.textContaining('read less', findRichText: true), findsOne);
      await disposeApp(tester);
    });
  });
}
