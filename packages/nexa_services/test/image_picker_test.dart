import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_services/nexa_services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Returns [files] from every pick and records the options it was given.
final class _FakeImagePicker extends ImagePickerPlatform
    with MockPlatformInterfaceMixin {
  _FakeImagePicker(this.files);

  List<XFile> files;
  bool throwPlatformException = false;
  ImagePickerOptions? imageOptions;
  MultiImagePickerOptions? multiImageOptions;
  MultiVideoPickerOptions? multiVideoOptions;
  Duration? videoMaxDuration;

  void _maybeThrow() {
    if (throwPlatformException) {
      throw PlatformException(code: 'photo_access_denied');
    }
  }

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    _maybeThrow();
    imageOptions = options;
    return files.firstOrNull;
  }

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async {
    _maybeThrow();
    multiImageOptions = options;
    return files;
  }

  @override
  Future<XFile?> getVideo({
    required ImageSource source,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    Duration? maxDuration,
  }) async {
    _maybeThrow();
    videoMaxDuration = maxDuration;
    return files.firstOrNull;
  }

  @override
  Future<List<XFile>> getMultiVideoWithOptions({
    MultiVideoPickerOptions options = const MultiVideoPickerOptions(),
  }) async {
    _maybeThrow();
    multiVideoOptions = options;
    return files;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late _FakeImagePicker picker;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('nexa_image_picker');
    ImagePickerPlatform.instance = picker = _FakeImagePicker([]);
  });
  tearDown(() => dir.delete(recursive: true));

  XFile file(String name, [int size = 4]) {
    final f = File('${dir.path}/$name')..writeAsBytesSync(List.filled(size, 1));
    return XFile(f.path);
  }

  group('MyFileService on mobile (image_picker)', () {
    test('pickImage passes the options and returns the image', () async {
      picker.files = [file('photo.png')];

      final image = await MyFileService.pickImage(
        maxWidth: 100,
        maxHeight: 50,
        quality: 80,
      );

      expect(image?.name, 'photo.png');
      expect(picker.imageOptions?.maxWidth, 100);
      expect(picker.imageOptions?.maxHeight, 50);
      expect(picker.imageOptions?.imageQuality, 80);
    });

    test(
      'pickImage rejects non-images and files over the size limit',
      () async {
        picker.files = [file('notes.txt')];
        expect(await MyFileService.pickImage(), isNull);

        picker.files = [file('big.jpg', 100)];
        expect(await MyFileService.pickImage(maxSizeInBytes: 10), isNull);
        expect(await MyFileService.pickImage(maxSizeInBytes: 100), isNotNull);
      },
    );

    test('a cancelled pick returns null or an empty list', () async {
      expect(await MyFileService.pickImage(), isNull);
      expect(await MyFileService.pickVideo(), isNull);
      expect(await MyFileService.pickMultipleImages(), isEmpty);
      expect(await MyFileService.pickMultipleVideos(), isEmpty);
    });

    test('a platform error reaches the caller', () async {
      picker
        ..files = [file('photo.png')]
        ..throwPlatformException = true;
      final throwsPlatform = throwsA(isA<PlatformException>());
      await expectLater(MyFileService.pickImage(), throwsPlatform);
      await expectLater(MyFileService.pickVideo(), throwsPlatform);
      await expectLater(MyFileService.pickMultipleImages(), throwsPlatform);
      await expectLater(MyFileService.pickMultipleVideos(), throwsPlatform);
    });

    test('maxLimit 1 picks a single file and 0 is rejected', () async {
      picker.files = [file('a.png'), file('b.mp4')];

      expect(
        (await MyFileService.pickMultipleImages(maxLimit: 1)).single.name,
        'a.png',
      );
      expect(picker.multiImageOptions, isNull, reason: 'no multi pick');
      expect(picker.imageOptions, isNotNull);
      expect(
        () => MyFileService.pickMultipleImages(maxLimit: 0),
        throwsArgumentError,
      );
      expect(
        () => MyFileService.pickMultipleVideos(maxLimit: -1),
        throwsArgumentError,
      );
    });

    test('pickImage accepts any image/ MIME type', () async {
      final f = File('${dir.path}/photo')..writeAsBytesSync([1]);
      picker.files = [XFile(f.path, mimeType: 'image/heic')];
      expect(await MyFileService.pickImage(), isNotNull);
    });

    test('multiple picks drop invalid and oversized files', () async {
      picker.files = [file('a.png'), file('b.txt'), file('c.jpg', 100)];
      final images = await MyFileService.pickMultipleImages(maxSizeInBytes: 10);
      expect(images.map((f) => f.name), ['a.png']);

      picker.files = [file('a.mp4'), file('b.png'), file('c.mov', 100)];
      final videos = await MyFileService.pickMultipleVideos(maxSizeInBytes: 10);
      expect(videos.map((f) => f.name), ['a.mp4']);
    });

    test(
      'pickMultipleImages converts every file and passes the limit',
      () async {
        picker.files = [file('a.png'), file('b.jpg')];

        final images = await MyFileService.pickMultipleImages(maxLimit: 2);

        expect(images.map((f) => f.name), ['a.png', 'b.jpg']);
        expect(picker.multiImageOptions?.limit, 2);
      },
    );

    test('pickVideo checks format, size and passes maxDuration', () async {
      picker.files = [file('clip.mp4', 20)];
      const duration = Duration(seconds: 30);

      expect(
        (await MyFileService.pickVideo(maxDuration: duration))?.name,
        'clip.mp4',
      );
      expect(picker.videoMaxDuration, duration);
      expect(await MyFileService.pickVideo(maxSizeInBytes: 10), isNull);

      picker.files = [file('photo.png')];
      expect(await MyFileService.pickVideo(), isNull);
    });

    test('pickMultipleVideos passes limit and duration', () async {
      picker.files = [file('a.mp4'), file('b.mov')];

      final videos = await MyFileService.pickMultipleVideos(
        maxLimit: 3,
        maxDuration: const Duration(minutes: 1),
      );

      expect(videos, hasLength(2));
      expect(picker.multiVideoOptions?.limit, 3);
      expect(picker.multiVideoOptions?.maxDuration, const Duration(minutes: 1));
    });

    test('MyPlatformServices picks through MyFileService', () async {
      const services = MyPlatformServices();
      expect(await services.pickImages(), isEmpty);

      picker.files = [file('a.png'), file('b.mp4')];
      expect((await services.pickImage())?.name, 'a.png');
      expect((await services.pickImages()).map((f) => f.name), [
        'a.png',
      ], reason: 'b.mp4 is no image');
      expect(await services.pickVideo(), isNull, reason: 'a.png is no video');
    });
  });

  group('MyImageConverter', () {
    test('toBase64String accepts picked files, files and bytes', () async {
      final bytes = Uint8List.fromList([1, 2, 3]);
      final expected = base64Encode(bytes);
      final onDisk = File('${dir.path}/raw.bin')..writeAsBytesSync(bytes);

      expect(await MyImageConverter.toBase64String(bytes), expected);
      expect(await MyImageConverter.toBase64String(<int>[1, 2, 3]), expected);
      expect(await MyImageConverter.toBase64String(onDisk), expected);
      expect(
        await MyImageConverter.toBase64String(MyPickedFile.fromData(bytes)),
        expected,
      );
      expect(
        () => MyImageConverter.toBase64String('unsupported'),
        throwsArgumentError,
      );
    });

    test('fromBase64String is the inverse', () {
      expect(MyImageConverter.fromBase64String('AQID'), [1, 2, 3]);
    });

    testWidgets('getFromWidget renders a PNG of the widget', (tester) async {
      final png = await tester.runAsync(
        () => MyImageConverter.getFromWidget(
          const SizedBox(
            width: 20,
            height: 10,
            child: ColoredBox(color: Color(0xFFFF0000)),
          ),
          delay: Duration.zero,
        ),
      );

      // PNG signature.
      expect(png!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    });
  });
}
