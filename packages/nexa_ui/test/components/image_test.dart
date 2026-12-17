import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:nexa_ui/src/widgets/components/image_viewer/my_gallery_view_wrapper.dart';

import '../support/pump.dart';

/// A 1x1 transparent PNG.
final _png = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// Disposes the tree and drops image cache entries the test created.
Future<void> _dispose(WidgetTester tester) async {
  await disposeApp(tester);
  imageCache
    ..clear()
    ..clearLiveImages();
}

/// Icon sources need no image decoding, so viewers can be driven
/// synchronously.
const _icons = <Object?>[Icons.looks_one, Icons.looks_two, Icons.looks_3];

void main() {
  group('MyImage', () {
    testWidgets('renders every type from memory, base64 and icon sources', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Wrap(
          children: [
            for (final type in MyImageType.values)
              SizedBox(
                width: 80,
                height: 80,
                child: MyImage(source: _png, type: type),
              ),
            MyImage(source: 'data:image/png;base64,${base64Encode(_png)}'),
            MyImage(source: base64Encode(_png).base64Bytes),
            const MyImage(
              source: Icons.home,
              size: 30,
              color: Colors.red,
              semanticLabel: 'home',
            ),
            const MyImage(source: Icons.zoom_in, enableZoom: true),
            MyImage(source: _png, enableScaleAnimation: true),
            const MyImage(source: 42, error: Text('unsupported')),
            const MyImage(),
          ],
        ),
        size: const Size(1200, 1200),
      );
      // Let the PNGs decode so the cache owns them before it is cleared.
      await tester.runAsync(() => Future<void>.delayed(_ioDelay));
      await tester.pump();
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text('unsupported'), findsOneWidget);

      // Hovering the scale-animated image animates it.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byType(AnimatedScale)));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1.05,
      );
      await _dispose(tester);
    });

    testWidgets('undecodable bytes show the error widget', (tester) async {
      await pumpApp(
        tester,
        MyImage(
          source: Uint8List.fromList(List<int>.filled(16, 1)),
          error: const Text('broken'),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(_ioDelay));
      await tester.pump();
      expect(find.text('broken'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('missing files show the error widget', (tester) async {
      await pumpApp(
        tester,
        const Column(
          children: [
            MyImage(source: '/does/not/exist.png', error: Text('no file')),
            MyImage(source: '/does/not/exist.svg', error: Text('no svg')),
          ],
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(_ioDelay));
        await tester.pump();
      }
      expect(find.text('no file'), findsOneWidget);
      expect(find.text('no svg'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('a local .svg file path is loaded from disk', (tester) async {
      final dir = Directory.systemTemp.createTempSync('nexa_svg');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/dot.svg')
        ..writeAsStringSync(
          '<svg xmlns="http://www.w3.org/2000/svg" width="4" height="4">'
          '<rect width="4" height="4" fill="#f00"/></svg>',
        );

      await pumpApp(
        tester,
        MyImage(
          source: file.path,
          width: 4,
          height: 4,
          error: const Text('no svg'),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(_ioDelay));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      expect(find.text('no svg'), findsNothing);
      expect(find.byType(SvgPicture), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('uncached network images fall back to the error widget', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const MyImage(
          source: 'https://example.invalid/a.png',
          cache: false,
          error: Text('offline'),
          loader: Text('loading'),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(_ioDelay));
        await tester.pump();
      }
      expect(find.text('offline'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('shows an in-memory MyPickedFile', (tester) async {
      await pumpApp(
        tester,
        MyImage(
          source: MyPickedFile.fromData(_png, name: 'a.png'),
          error: const Text('broken'),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(_ioDelay));
      await tester.pump();
      expect(find.text('broken'), findsNothing);
      await _dispose(tester);
    });
  });

  test('base64Image detects the image format', () {
    String format(List<int> header) => Uint8List.fromList([
      ...header,
      ...List<int>.filled(16 - header.length, 0x20),
    ]).base64Image.split(';').first;

    expect(_png.base64Image, startsWith('data:image/png;base64,'));
    expect(format([0xFF, 0xD8, 0xFF]), 'data:image/jpeg');
    expect(format([0x47, 0x49, 0x46, 0x38, 0x39, 0x61]), 'data:image/gif');
    expect(
      format([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50]),
      'data:image/webp',
    );
    expect(format([0x42, 0x4D]), 'data:image/bmp');
    expect(format([0x49, 0x49, 0x2A, 0x00]), 'data:image/tiff');
    expect(format([0x4D, 0x4D, 0x00, 0x2A]), 'data:image/tiff');
    expect(format([0x00, 0x00, 0x01, 0x00]), 'data:image/x-icon');
    expect(format([0x01]), 'data:image/unknown');
    expect(Uint8List(3).base64Image, startsWith('data:image/unknown'));
    expect('data:x;base64,AQID'.base64Bytes, [1, 2, 3]);
  });

  group('MyImageViewer', () {
    testWidgets('thumbnail taps and swipes change the page', (tester) async {
      await pumpApp(
        tester,
        const SizedBox(width: 400, child: MyImageViewer(images: _icons)),
        size: const Size(800, 1000),
      );
      PageController controller() =>
          tester.widget<PageView>(find.byType(PageView)).controller!;
      expect(controller().page, 0);

      await tester.tap(find.byIcon(Icons.looks_3).last);
      await tester.pumpAndSettle();
      expect(controller().page, 2);

      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(controller().page, 1);
      await _dispose(tester);
    });

    testWidgets('renders every style and alignment', (tester) async {
      for (final style in MyThumbnailStyle.values) {
        for (final alignment in MyThumbnailAlignment.values) {
          await pumpApp(
            tester,
            SizedBox(
              width: 400,
              child: MyImageViewer(
                images: _icons,
                style: style,
                thumbnailAlignment: alignment,
                reverse: alignment == MyThumbnailAlignment.end,
                initialIndex: 1,
              ),
            ),
            size: const Size(800, 1000),
          );
          expect(find.byType(PageView), findsOneWidget);
        }
      }
      await pumpApp(
        tester,
        SizedBox(
          width: 400,
          child: MyImageViewer(
            images: _icons,
            showThumbnails: false,
            builder: (context, viewer, thumbnails) => Column(
              children: [
                SizedBox(height: 200, child: viewer),
                thumbnails,
              ],
            ),
          ),
        ),
      );
      // Changing initialIndex jumps to it.
      await tester.pumpWidget(
        buildTestApp(
          const SizedBox(
            width: 400,
            child: MyImageViewer(images: _icons, initialIndex: 2),
          ),
        ),
      );
      await tester.pumpWidget(
        buildTestApp(
          const SizedBox(
            width: 400,
            child: MyImageViewer(images: _icons, initialIndex: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<PageView>(find.byType(PageView)).controller!.page,
        0,
      );
      await _dispose(tester);
    });
  });

  testWidgets('MyImageGrid shows a +N tile and reports taps', (tester) async {
    final taps = <int>[];
    await pumpApp(
      tester,
      Column(
        children: [
          MyImageGrid(
            images: const [..._icons, Icons.looks_4, Icons.looks_5],
            numOfShowImages: 3,
            onTap: (images, index) => taps.add(index),
          ),
          const MyImageGrid(images: _icons),
          const MyImageGrid(images: []),
        ],
      ),
    );
    expect(find.text('+3'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.looks_one).first);
    await tester.tap(find.text('+3'));
    expect(taps, [0, 2]);
    await _dispose(tester);
  });

  testWidgets('GalleryImageViewWrapper pages and closes on swipe', (
    tester,
  ) async {
    final items = [
      for (var i = 0; i < _icons.length; i++)
        MyImageModel(heroTag: 'hero$i', source: _icons[i], index: i),
    ];
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            MyUILayer(theme: MyColorScheme.fromName('blue'), child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GalleryImageViewWrapper(
                    galleryItems: items,
                    initialIndex: 1,
                    minScale: 1,
                    maxScale: 3,
                    radius: BorderRadius.zero,
                    reverse: false,
                    showListInGalley: true,
                    showAppBar: true,
                    titleGallery: 'Photos',
                    closeWhenSwipeUp: true,
                    closeWhenSwipeDown: true,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Photos'), findsOneWidget);
    PageController controller() =>
        tester.widget<PageView>(find.byType(PageView)).controller!;
    expect(controller().page, 1);
    // The thumbnail of the initial page is highlighted (larger).
    double thumbWidth(IconData icon) => tester
        .widget<MyImage>(
          find
              .ancestor(
                of: find.byIcon(icon).last,
                matching: find.byType(MyImage),
              )
              .first,
        )
        .width!;
    expect(thumbWidth(Icons.looks_two), 70);
    expect(thumbWidth(Icons.looks_one), 60);

    await tester.tap(find.byIcon(Icons.looks_3).last);
    await tester.pumpAndSettle();
    expect(controller().page, 2);
    expect(thumbWidth(Icons.looks_3), 70);

    await tester.fling(find.byType(PageView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Photos'), findsNothing);
    await _dispose(tester);
  });

  group('MyImageProvider regressions', () {
    testWidgets('uncached network loader gives way to the loaded image', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const MyImage(
          source: 'https://example.invalid/a.png',
          cache: false,
          loader: Text('loading'),
          error: Text('offline'),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      final context = tester.element(find.byType(Image));
      const child = SizedBox(key: Key('frame'));
      // Flutter calls the builder with a null progress once loading is done.
      expect(image.loadingBuilder!(context, child, null), same(child));
      expect(
        image.loadingBuilder!(
          context,
          child,
          const ImageChunkEvent(
            cumulativeBytesLoaded: 1,
            expectedTotalBytes: 2,
          ),
        ),
        // The loader, wrapped in the image's loading semantics.
        isA<Semantics>().having((s) => s.child, 'child', isA<Text>()),
      );
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(_ioDelay));
        await tester.pump();
      }
      await _dispose(tester);
    });

    testWidgets('base64 sources keep a stable image provider on rebuild', (
      tester,
    ) async {
      final uri = 'data:image/png;base64,${base64Encode(_png)}';
      await pumpApp(tester, MyImage(source: uri));
      final first = tester.widget<Image>(find.byType(Image)).image;

      // An equal but distinct string, as a parent rebuild would produce.
      await tester.pumpWidget(
        buildTestApp(MyImage(source: String.fromCharCodes(uri.codeUnits))),
      );
      final second = tester.widget<Image>(find.byType(Image)).image;
      expect(second, first);
      expect(second.hashCode, first.hashCode);

      await tester.runAsync(() => Future<void>.delayed(_ioDelay));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await _dispose(tester);
    });

    testWidgets('detects SVG by URL path, any case and data-URI mime type', (
      tester,
    ) async {
      const svgXml =
          '<svg xmlns="http://www.w3.org/2000/svg" width="4" height="4">'
          '<rect width="4" height="4" fill="#f00"/></svg>';
      await pumpApp(
        tester,
        Column(
          children: [
            MyImage(
              source:
                  'data:image/svg+xml;base64,'
                  '${base64Encode(utf8.encode(svgXml))}',
              width: 4,
              height: 4,
              error: const Text('bad svg'),
            ),
            const MyImage(
              source: 'https://example.invalid/x.svg?v=2#top',
              error: Text('offline svg'),
            ),
            const MyImage(
              source: 'assets/missing.SVG',
              error: Text('missing svg'),
            ),
          ],
        ),
      );
      expect(find.byType(SvgPicture), findsNWidgets(3));
      expect(find.byType(Image), findsNothing);
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(_ioDelay));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      expect(find.text('bad svg'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('a GlobalKey is not forwarded to the inner image', (
      tester,
    ) async {
      final uri = 'data:image/png;base64,${base64Encode(_png)}';
      await pumpApp(
        tester,
        Column(
          children: [
            MyImageProvider(_png, key: GlobalKey()),
            MyImageProvider(uri, key: GlobalKey()),
            MyImageProvider(
              'assets/missing.png',
              key: GlobalKey(),
              error: const Text('x'),
            ),
            MyImageProvider(
              'assets/missing.svg',
              key: GlobalKey(),
              error: const Text('x'),
            ),
            MyImageProvider(
              'https://example.invalid/a.png',
              key: GlobalKey(),
              cache: false,
              error: const Text('x'),
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(_ioDelay));
        await tester.pump();
      }
      await _dispose(tester);
    });

    testWidgets('precache warms the provider used for rendering', (
      tester,
    ) async {
      await pumpApp(tester, const SizedBox());
      final context = tester.element(find.byType(SizedBox).last);
      const url = 'https://example.invalid/p.png';

      // Seeds the cache under [key] with an image that completes on demand,
      // so precache only finishes if it resolves that very key (and nothing
      // touches the network or the disk cache).
      Future<bool> precachesKey(
        ImageProvider<Object> key,
        Future<void> Function() precache,
      ) async {
        final info = Completer<ImageInfo>();
        imageCache.putIfAbsent(
          key,
          () => OneFrameImageStreamCompleter(info.future),
        );
        var done = false;
        unawaited(precache().then((_) => done = true));
        await tester.pump();
        expect(done, isFalse);
        final image = await tester.runAsync(
          () => createTestImage(cache: false),
        );
        info.complete(ImageInfo(image: image!));
        await tester.pump();
        return done;
      }

      expect(
        await precachesKey(
          CachedNetworkImageProvider(url, cacheKey: url),
          () =>
              MyImageProvider.precache(context, url, headers: const {'a': 'b'}),
        ),
        isTrue,
      );
      expect(imageCache.containsKey(const NetworkImage(url)), isFalse);

      expect(
        await precachesKey(
          const NetworkImage(url),
          () => MyImageProvider.precache(context, url, cache: false),
        ),
        isTrue,
      );
      await _dispose(tester);
    });
  });

  group('MyImageViewer regressions', () {
    testWidgets('images default to BoxFit.contain', (tester) async {
      await pumpApp(
        tester,
        const SizedBox(width: 400, child: MyImageViewer(images: _icons)),
        size: const Size(800, 1000),
      );
      final image = tester.widget<MyImage>(
        find
            .descendant(
              of: find.byType(PageView),
              matching: find.byType(MyImage),
            )
            .first,
      );
      expect(image.fit, BoxFit.contain);
      await _dispose(tester);
    });

    testWidgets('thumbnail strip scrolls by whole thumbnails', (tester) async {
      final images = [for (var i = 0; i < 20; i++) Icons.star];
      double offsetAfterTapping(int index) {
        final list = tester.widget<ListView>(find.byType(ListView));
        return list.controller!.offset;
      }

      Finder thumbnails() => find.descendant(
        of: find.byType(ListView),
        matching: find.byType(MyImage),
      );

      // Horizontal: 55 wide + 3 border padding per item.
      await pumpApp(
        tester,
        SizedBox(width: 400, child: MyImageViewer(images: images)),
        size: const Size(800, 1000),
      );
      await tester.tap(thumbnails().at(5));
      await tester.pumpAndSettle();
      expect(offsetAfterTapping(5), 5 * 58.0);

      // Vertical: the item extent is the height (80) + 3, not the width.
      await pumpApp(
        tester,
        SizedBox(
          width: 400,
          child: MyImageViewer(
            images: images,
            thumbnailAlignment: MyThumbnailAlignment.start,
            thumbnailWidth: 40,
            thumbnailHeight: 80,
          ),
        ),
        size: const Size(800, 1000),
      );
      await tester.tap(thumbnails().at(2));
      await tester.pumpAndSettle();
      expect(offsetAfterTapping(2), 2 * 83.0);
      await _dispose(tester);
    });
  });

  testWidgets('MyImageGrid respects numOfShowImages for short lists', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const MyImageGrid(images: _icons, numOfShowImages: 2),
    );
    expect(find.text('+2'), findsOneWidget);
    // The third image is hidden behind the +N cell, not rendered after it.
    expect(find.byIcon(Icons.looks_3), findsNothing);
    expect(find.byIcon(Icons.looks_one), findsOneWidget);
    await _dispose(tester);
  });
}

const _ioDelay = Duration(milliseconds: 100);
