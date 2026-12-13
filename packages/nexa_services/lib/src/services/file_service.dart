import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:path/path.dart' as p;

import 'x_file_adapter.dart';

/// Helpers for picking images, videos and documents from the device.
///
/// On mobile and web the pickers of `image_picker` are used for images and
/// videos, on desktop the `file_picker` dialog.
///
/// * Single picks return `null` when the user cancels or the picked file fails
///   validation (format, extension or size).
/// * Multiple picks return the valid files and drop the others; the list is
///   empty when the user cancels.
/// * Platform errors, such as a denied permission, are thrown as the
///   `PlatformException` the picker reported.
abstract final class MyFileService {
  static const List<String> _imageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
    'heic',
    'heif',
    'bmp',
  ];
  static const List<String> _documentExtensions = [
    'doc',
    'docx',
    'pdf',
    'xls',
    'xlsx',
    'csv',
    'txt',
    'ppt',
    'pptx',
    'json',
  ];
  static const List<String> _videoExtensions = [
    'mp4',
    'mov',
    'avi',
    'mkv',
    'webm',
    'flv',
    'wmv',
    '3gp',
    'ts',
    'mts',
  ];
  static const List<String> _audioExtensions = [
    'mp3',
    'wav',
    'aac',
    'm4a',
    'flac',
    'ogg',
  ];
  static const List<String> _defaultFileExtensions = [
    ..._imageExtensions,
    ..._documentExtensions,
  ];
  static const List<String> _allExtensions = [
    ..._imageExtensions,
    ..._documentExtensions,
    ..._videoExtensions,
    ..._audioExtensions,
  ];

  /// Picks a single image from [imageSource].
  ///
  /// Supported formats are jpg, png, gif, webp, heic/heif, bmp and any file
  /// with an `image/` MIME type. [maxWidth], [maxHeight] and [quality] are
  /// applied by the image picker on mobile and web; the desktop file dialog
  /// returns the original file. Returns `null` if the user cancels, the format
  /// is not supported or the file is larger than [maxSizeInBytes].
  static Future<MyPickedFile?> pickImage({
    ImageSource imageSource = ImageSource.gallery,
    double? maxWidth,
    double? maxHeight,
    int? quality,
    int? maxSizeInBytes,
  }) async {
    final MyPickedFile? image;
    if (MyPlatform.isDesktop) {
      image = await _pickOne(_imageExtensions);
    } else {
      image = (await ImagePicker().pickImage(
        source: imageSource,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: quality,
      ))?.toMyPickedFile();
    }
    return _validOrNull(image, _isImage, maxSizeInBytes);
  }

  /// Picks several images.
  ///
  /// [maxWidth], [maxHeight] and [quality] apply on mobile and web. At most
  /// [maxLimit] images are returned when it is set; it must be at least 1.
  /// Files that are not supported images or are larger than [maxSizeInBytes]
  /// are dropped.
  static Future<List<MyPickedFile>> pickMultipleImages({
    double? maxWidth,
    double? maxHeight,
    int? quality,
    int? maxLimit,
    int? maxSizeInBytes,
  }) async {
    _checkLimit(maxLimit);
    if (maxLimit == 1) {
      final image = await pickImage(
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        quality: quality,
        maxSizeInBytes: maxSizeInBytes,
      );
      return [?image];
    }

    final List<MyPickedFile> picked;
    if (MyPlatform.isDesktop) {
      picked = await _pickMany(_imageExtensions);
    } else {
      final files = await ImagePicker().pickMultiImage(
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: quality,
        limit: maxLimit,
      );
      picked = [for (final file in files) file.toMyPickedFile()];
    }
    return _validFiles(picked, _isImage, maxSizeInBytes, maxLimit);
  }

  /// Picks a single video from [source].
  ///
  /// [maxDuration] is applied by the image picker on mobile and web; the
  /// desktop file dialog cannot limit it. Returns `null` if the user cancels,
  /// the format is not a supported video format or the file is larger than
  /// [maxSizeInBytes].
  static Future<MyPickedFile?> pickVideo({
    int? maxSizeInBytes,
    Duration? maxDuration,
    ImageSource source = ImageSource.gallery,
  }) async {
    final MyPickedFile? video;
    if (MyPlatform.isDesktop) {
      video = await _pickOne(_videoExtensions);
    } else {
      video = (await ImagePicker().pickVideo(
        source: source,
        maxDuration: maxDuration,
      ))?.toMyPickedFile();
    }
    return _validOrNull(video, _isVideo, maxSizeInBytes);
  }

  /// Picks several videos.
  ///
  /// At most [maxLimit] videos are returned when it is set; it must be at
  /// least 1. [maxDuration] applies on mobile and web. Files that are not
  /// supported videos or are larger than [maxSizeInBytes] are dropped.
  static Future<List<MyPickedFile>> pickMultipleVideos({
    Duration? maxDuration,
    int? maxSizeInBytes,
    int? maxLimit,
  }) async {
    _checkLimit(maxLimit);
    if (maxLimit == 1) {
      final video = await pickVideo(
        maxSizeInBytes: maxSizeInBytes,
        maxDuration: maxDuration,
      );
      return [?video];
    }

    final List<MyPickedFile> picked;
    if (MyPlatform.isDesktop) {
      picked = await _pickMany(_videoExtensions);
    } else {
      final files = await ImagePicker().pickMultiVideo(
        limit: maxLimit,
        maxDuration: maxDuration,
      );
      picked = [for (final file in files) file.toMyPickedFile()];
    }
    return _validFiles(picked, _isVideo, maxSizeInBytes, maxLimit);
  }

  /// Picks a single file whose extension is in [allowedExtensions].
  ///
  /// Extensions are matched without case and with or without a leading dot,
  /// so `'PDF'`, `'.pdf'` and `'pdf'` are the same. [allowedExtensions]
  /// defaults to the supported image and document extensions. Returns `null`
  /// if the user cancels, the extension is not allowed or the file is larger
  /// than [maxSizeInBytes].
  static Future<MyPickedFile?> pickFile({
    List<String>? allowedExtensions,
    int? maxSizeInBytes,
  }) async {
    final extensions = _normalize(allowedExtensions ?? _defaultFileExtensions);
    final file = await _pickOne(extensions);
    return _validOrNull(
      file,
      (file) => extensions.contains(_extensionOf(file)),
      maxSizeInBytes,
    );
  }

  /// Picks several files whose extensions are in [allowedExtensions].
  ///
  /// Extensions are matched as in [pickFile]. [allowedExtensions] defaults to
  /// all supported image, document, video and audio extensions. Files with
  /// another extension or larger than [maxSizeInBytes] are dropped.
  static Future<List<MyPickedFile>> pickFiles({
    List<String>? allowedExtensions,
    int? maxSizeInBytes,
  }) async {
    final extensions = _normalize(allowedExtensions ?? _allExtensions);
    return _validFiles(
      await _pickMany(extensions),
      (file) => extensions.contains(_extensionOf(file)),
      maxSizeInBytes,
      null,
    );
  }

  /// Lets the user pick an image, or a file when [isFilePicker] is `true`.
  ///
  /// On desktop it opens the file dialog straight away: [pickFile] with
  /// [allowedExtensions], or [pickImage]. On other platforms it first asks
  /// for the source: camera or gallery, plus "choose file" (limited to
  /// [allowedExtensions]) when [isFilePicker] is `true`. Returns `null` if the
  /// user cancels.
  static Future<MyPickedFile?> showFilePickerPopup(
    BuildContext context, {
    bool isFilePicker = false,
    List<String>? allowedExtensions,
  }) async {
    if (MyPlatform.isDesktop) {
      return isFilePicker
          ? pickFile(allowedExtensions: allowedExtensions)
          : pickImage();
    }

    final source = await _askForSource(context, isFilePicker: isFilePicker);
    return switch (source) {
      null => null,
      _Source.camera => pickImage(imageSource: ImageSource.camera),
      _Source.gallery => pickImage(),
      _Source.file => pickFile(allowedExtensions: allowedExtensions),
    };
  }

  static Future<_Source?> _askForSource(
    BuildContext context, {
    required bool isFilePicker,
  }) => MyDialog.show<_Source?>(
    context: context,
    builder: (context) {
      final translations = MyTranslations.of(context);
      void choose(_Source? source) => Navigator.of(context).pop(source);
      return MyAlertDialog.vertical(
        title: isFilePicker
            ? translations.uploadFile
            : translations.uploadImage,
        content: isFilePicker
            ? translations.uploadFilePrompt
            : translations.uploadImagePrompt,
        buttons: [
          MyDialogButtonOptions(
            title: translations.captureFromCamera,
            titleColor: context.colorScheme.primaryForeground,
            action: () async => choose(_Source.camera),
          ),
          MyDialogButtonOptions(
            title: translations.uploadFromGallery,
            action: () async => choose(_Source.gallery),
            type: MyButtonType.outline,
          ),
          if (isFilePicker)
            MyDialogButtonOptions(
              title: translations.chooseFile,
              action: () async => choose(_Source.file),
              type: MyButtonType.outline,
            ),
          MyDialogButtonOptions(
            title: translations.cancel,
            action: () async => choose(null),
            type: MyButtonType.destructive,
            titleColor: context.colorScheme.destructiveForeground,
          ),
        ],
      );
    },
  );

  static Future<MyPickedFile?> _pickOne(List<String> extensions) async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    return picked?.xFile.toMyPickedFile();
  }

  static Future<List<MyPickedFile>> _pickMany(List<String> extensions) async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    return [for (final file in picked) file.xFile.toMyPickedFile()];
  }

  static void _checkLimit(int? maxLimit) {
    if (maxLimit != null && maxLimit < 1) {
      throw ArgumentError.value(maxLimit, 'maxLimit', 'must be at least 1');
    }
  }

  static List<String> _normalize(List<String> extensions) => [
    for (final ext in extensions)
      if (ext.trim().replaceFirst(RegExp(r'^\.+'), '').toLowerCase()
          case final normalized when normalized.isNotEmpty)
        normalized,
  ];

  /// The lower-case extension without the dot. Uses the name, because on the
  /// web the path is a blob: URL without one.
  static String _extensionOf(MyPickedFile file) => p
      .extension(file.name.isNotEmpty ? file.name : file.path)
      .toLowerCase()
      .replaceFirst('.', '');

  static bool _isImage(MyPickedFile file) =>
      (file.mimeType?.startsWith('image/') ?? false) ||
      _imageExtensions.contains(_extensionOf(file));

  static bool _isVideo(MyPickedFile file) =>
      (file.mimeType?.startsWith('video/') ?? false) ||
      _videoExtensions.contains(_extensionOf(file));

  static Future<bool> _fits(MyPickedFile file, int? maxSizeInBytes) async =>
      maxSizeInBytes == null || await file.length() <= maxSizeInBytes;

  static Future<MyPickedFile?> _validOrNull(
    MyPickedFile? file,
    bool Function(MyPickedFile) isValid,
    int? maxSizeInBytes,
  ) async {
    if (file == null || !isValid(file)) return null;
    return await _fits(file, maxSizeInBytes) ? file : null;
  }

  static Future<List<MyPickedFile>> _validFiles(
    List<MyPickedFile> files,
    bool Function(MyPickedFile) isValid,
    int? maxSizeInBytes,
    int? maxLimit,
  ) async {
    final result = <MyPickedFile>[];
    for (final file in files) {
      if (maxLimit != null && result.length >= maxLimit) break;
      if (isValid(file) && await _fits(file, maxSizeInBytes)) result.add(file);
    }
    return result;
  }
}

enum _Source { camera, gallery, file }
