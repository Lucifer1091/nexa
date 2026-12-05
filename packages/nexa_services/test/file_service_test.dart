import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexa_services/nexa_services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// A picked file backed by a real file on disk.
final class _FakePlatformFile extends PlatformFile {
  _FakePlatformFile(this.file);

  final File file;

  @override
  String get name => file.uri.pathSegments.last;

  @override
  Uri get uri => file.uri;

  @override
  XFile get xFile => XFile(file.path, name: name);

  @override
  int? lengthSync() => file.lengthSync();

  @override
  Future<int?> length() => file.length();

  @override
  Future<Uint8List> readAsBytes() => file.readAsBytes();

  @override
  Stream<Uint8List> readAsByteStream() =>
      file.openRead().map(Uint8List.fromList);
}

/// Returns [files] from every pick and records the requested type.
final class _FakeFilePicker extends FilePickerPlatform
    with MockPlatformInterfaceMixin {
  _FakeFilePicker(this.files);

  final List<PlatformFile> files;
  final List<FileType> requestedTypes = <FileType>[];

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    requestedTypes.add(type);
    return files.isEmpty ? null : files.first;
  }

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    requestedTypes.add(type);
    return files;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('nexa_file_service_test');
  });
  tearDown(() => dir.delete(recursive: true));

  Future<_FakePlatformFile> fileOf(String name, int size) async {
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(List<int>.filled(size, 1));
    return _FakePlatformFile(file);
  }

  _FakeFilePicker install(List<PlatformFile> files) =>
      FilePickerPlatform.instance = _FakeFilePicker(files);

  group('FileService.pickFile', () {
    test('returns the picked file with its name and contents', () async {
      install([await fileOf('report.pdf', 4)]);

      final picked = await FileService.pickFile();

      expect(picked?.name, 'report.pdf');
      expect(await picked?.length(), 4);
    });

    test('rejects an extension outside allowedExtensions', () async {
      install([await fileOf('notes.txt', 4)]);
      expect(await FileService.pickFile(allowedExtensions: ['pdf']), isNull);
    });

    test('rejects a file larger than maxSizeInBytes', () async {
      install([await fileOf('big.pdf', 10)]);
      expect(await FileService.pickFile(maxSizeInBytes: 5), isNull);
    });

    test('returns null when the user cancels', () async {
      install([]);
      expect(await FileService.pickFile(), isNull);
    });
  });

  test('pickFiles drops the files larger than maxSizeInBytes', () async {
    install([await fileOf('a.pdf', 3), await fileOf('b.pdf', 10)]);

    final picked = await FileService.pickFiles(maxSizeInBytes: 5);

    expect(picked?.map((file) => file.name), ['a.pdf']);
  });

  group('on desktop', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.macOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('pickMultipleImages allows a limit above the number picked', () async {
      final picker = install([
        await fileOf('a.png', 1),
        await fileOf('b.png', 1),
      ]);

      // maxLimit used to go through sublist() and throw a RangeError here.
      final picked = await FileService.pickMultipleImages(maxLimit: 5);

      expect(picked?.map((file) => file.name), ['a.png', 'b.png']);
      expect(picker.requestedTypes, [FileType.image]);
    });

    test('pickMultipleImages keeps at most maxLimit files', () async {
      install([
        await fileOf('a.png', 1),
        await fileOf('b.png', 1),
        await fileOf('c.png', 1),
      ]);

      final picked = await FileService.pickMultipleImages(maxLimit: 2);

      expect(picked, hasLength(2));
    });
  });
}
