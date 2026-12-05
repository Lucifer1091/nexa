import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_theme/nexa_theme.dart';
import 'package:nexa_ui/nexa_ui.dart';
import 'package:path/path.dart' as p;

import 'x_file_adapter.dart';

/// Helpers for picking images, videos and documents from the device.
///
/// On mobile and web the pickers of `image_picker` are used for images and
/// videos, on desktop the `file_picker` dialog. Methods return `null` when the
/// user cancels, the platform reports an error or a picked file fails
/// validation.
class FileService {
  FileService._();

  // File extension constants
  static const _imageExtensions = ['jpg', 'jpeg', 'png', 'gif'];
  static const _documentExtensions = [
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

  static const _videoExtensions = [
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

  static const _audioExtensions = ['mp3', 'wav', 'aac', 'm4a', 'flac', 'ogg'];

  static const List<String> _allExtensions = [
    ..._imageExtensions,
    ..._documentExtensions,
    ..._videoExtensions,
    ..._audioExtensions,
  ];

  // MIME type constants
  static const _imageMimeTypes = {
    'image/jpeg',
    'image/jpg',
    'image/png',
    'image/gif',
  };

  static const _videoMimeTypes = {
    'video/mp4',
    'video/quicktime',
    'video/x-msvideo',
    'video/x-matroska',
    'video/webm',
    'video/x-flv',
    'video/x-ms-wmv',
    'video/3gpp',
    'video/mp2t',
  };

  /// Picks a single image from [imageSource].
  ///
  /// [maxWidth], [maxHeight] and [quality] are forwarded to the image picker on
  /// non-desktop platforms and ignored on desktop. Returns `null` if nothing
  /// was picked, the format is not supported (jpg, jpeg, png, gif) or the file
  /// is larger than [maxSizeInBytes].
  static Future<MyPickedFile?> pickImage({
    ImageSource imageSource = ImageSource.gallery,
    double? maxWidth,
    double? maxHeight,
    int? quality,
    int? maxSizeInBytes,
  }) async {
    try {
      if (!MyPlatform.isDesktop) {
        return await _pickUsingImagePicker(
          imageSource: imageSource,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
          quality: quality,
          maxSizeInBytes: maxSizeInBytes,
        );
      } else {
        return await _pickUsingFilePicker(maxSizeInBytes: maxSizeInBytes);
      }
    } on PlatformException catch (_) {}
    return null;
  }

  static Future<MyPickedFile?> _pickUsingImagePicker({
    required ImageSource imageSource,
    double? maxWidth,
    double? maxHeight,
    int? quality,
    int? maxSizeInBytes,
  }) async {
    final platformFile = await ImagePicker().pickImage(
      source: imageSource,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: quality,
    );
    if (platformFile == null) return null;
    final image = platformFile.toMyPickedFile();

    if (!_isValidImageFormat(image)) {
      return null;
    }

    if (!await _validateFileSize(image, maxSizeInBytes)) return null;

    return image;
  }

  static Future<MyPickedFile?> _pickUsingFilePicker({
    int? maxSizeInBytes,
  }) async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _imageExtensions,
    );
    if (picked == null) return null;

    final file = _toMyPickedFile(picked);

    if (!_isValidImageFormat(file)) {
      return null;
    }

    if (!await _validateFileSize(file, maxSizeInBytes)) return null;

    return file;
  }

  /// Converts a file_picker result through its XFile, which works on every
  /// platform (on the web the path is a blob: URL and the bytes are kept).
  static MyPickedFile _toMyPickedFile(PlatformFile file) =>
      file.xFile.toMyPickedFile();

  /// The lower-case extension without the dot. Uses the name, because on the
  /// web the path is a blob: URL without one.
  static String _extensionOf(MyPickedFile file) => p
      .extension(file.name.isNotEmpty ? file.name : file.path)
      .toLowerCase()
      .replaceFirst('.', '');

  static bool _isValidImageFormat(MyPickedFile image) {
    final ext = _extensionOf(image);
    return _imageMimeTypes.contains(image.mimeType) ||
        _imageExtensions.contains(ext);
  }

  static bool _isValidVideoFormat(MyPickedFile video) {
    final ext = _extensionOf(video);
    return _videoMimeTypes.contains(video.mimeType) ||
        _videoExtensions.contains(ext);
  }

  static Future<bool> _validateFileSize(
    MyPickedFile file,
    int? maxSizeInBytes,
  ) async {
    if (maxSizeInBytes == null) return true;

    final fileSize = await file.length();
    if (fileSize > maxSizeInBytes) {
      return false;
    }
    return true;
  }

  /// Picks a single file whose extension is in [allowedExtensions].
  ///
  /// [allowedExtensions] defaults to the supported image and document
  /// extensions. Returns `null` if nothing was picked, the extension is not
  /// allowed or the file is larger than [maxSizeInBytes].
  static Future<MyPickedFile?> pickFile({
    List<String>? allowedExtensions,
    int? maxSizeInBytes,
  }) async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions:
            allowedExtensions ?? [..._imageExtensions, ..._documentExtensions],
      );
      if (picked == null) return null;

      final fileExt = picked.extension?.toLowerCase();
      if (!_isValidFileExtension(fileExt, extensions: allowedExtensions)) {
        return null;
      }

      final file = _toMyPickedFile(picked);
      if (!await _validateFileSize(file, maxSizeInBytes)) return null;
      return file;
    } on PlatformException catch (_) {}
    return null;
  }

  static bool _isValidFileExtension(String? ext, {List<String>? extensions}) {
    final extensions0 = extensions ?? _allExtensions;
    return ext != null && extensions0.contains(ext);
  }

  /// Picks several images.
  ///
  /// [maxWidth], [maxHeight] and [quality] apply to non-desktop platforms only.
  /// At most [maxLimit] images are returned when it is set. Returns `null` on a
  /// platform error.
  static Future<List<MyPickedFile>?> pickMultipleImages({
    double? maxWidth,
    double? maxHeight,
    int? quality,
    int? maxLimit,
  }) async {
    try {
      if (!MyPlatform.isDesktop) {
        final files = await ImagePicker().pickMultiImage(
          maxWidth: maxWidth,
          maxHeight: maxHeight,
          imageQuality: quality,
          limit: maxLimit,
        );
        return files.map((file) => file.toMyPickedFile()).toList();
      } else {
        final picked = await FilePicker.pickFiles(type: FileType.image);
        return picked
            .take(maxLimit ?? picked.length)
            .map(_toMyPickedFile)
            .toList();
      }
    } on PlatformException catch (_) {}
    return null;
  }

  /// Picks a single video from [source].
  ///
  /// [maxDuration] is applied by the image picker on non-desktop platforms.
  /// Returns `null` if nothing was picked, the format is not a supported video
  /// format or the file is larger than [maxSizeInBytes].
  static Future<MyPickedFile?> pickVideo({
    int? maxSizeInBytes,
    Duration? maxDuration,
    ImageSource source = ImageSource.gallery,
  }) async {
    try {
      if (!MyPlatform.isDesktop) {
        return await _pickVideoUsingImagePicker(
          maxSizeInBytes: maxSizeInBytes,
          maxDuration: maxDuration,
          source: source,
        );
      } else {
        return await _pickVideoUsingFilePicker(maxSizeInBytes: maxSizeInBytes);
      }
    } on PlatformException catch (_) {}
    return null;
  }

  static Future<MyPickedFile?> _pickVideoUsingImagePicker({
    int? maxSizeInBytes,
    Duration? maxDuration,
    ImageSource source = ImageSource.gallery,
  }) async {
    final platformFile = await ImagePicker().pickVideo(
      source: source,
      maxDuration: maxDuration,
    );
    if (platformFile == null) return null;
    final video = platformFile.toMyPickedFile();

    if (!_isValidVideoFormat(video)) {
      return null;
    }

    if (!await _validateFileSize(video, maxSizeInBytes)) return null;

    return video;
  }

  static Future<MyPickedFile?> _pickVideoUsingFilePicker({
    int? maxSizeInBytes,
  }) async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _videoExtensions,
    );
    if (picked == null) return null;

    final file = _toMyPickedFile(picked);

    if (!_isValidVideoFormat(file)) {
      return null;
    }

    if (!await _validateFileSize(file, maxSizeInBytes)) return null;

    return file;
  }

  /// Picks several videos.
  ///
  /// At most [maxLimit] videos are returned when it is set, and [maxDuration]
  /// is applied on non-desktop platforms. On desktop, videos larger than
  /// [maxSizeInBytes] are dropped and `null` is returned if any remaining file
  /// is not a supported video format.
  static Future<List<MyPickedFile>?> pickMultipleVideos({
    Duration? maxDuration,
    int? maxSizeInBytes,
    int? maxLimit,
  }) async {
    try {
      if (!MyPlatform.isDesktop) {
        final files = await ImagePicker().pickMultiVideo(
          limit: maxLimit,
          maxDuration: maxDuration,
        );
        return files.map((file) => file.toMyPickedFile()).toList();
      } else {
        final picked = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: _videoExtensions,
        );
        final videos = await _withinSize(
          picked.map(_toMyPickedFile),
          maxSizeInBytes,
        );
        if (!videos.every(_isValidVideoFormat)) return null;
        return videos.take(maxLimit ?? videos.length).toList();
      }
    } on PlatformException catch (_) {}
    return null;
  }

  /// Picks several files whose extensions are in [allowedExtensions].
  ///
  /// [allowedExtensions] defaults to all supported image, document, video and
  /// audio extensions. Returns `null` if any picked file has a disallowed
  /// extension. Files larger than [maxSizeInBytes] are dropped from the result.
  static Future<List<MyPickedFile>?> pickFiles({
    List<String>? allowedExtensions,
    int? maxSizeInBytes,
  }) async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions ?? _allExtensions,
      );

      // Validate all file extensions
      for (final file in picked) {
        final fileExt = file.extension?.toLowerCase();
        if (!_isValidFileExtension(fileExt, extensions: allowedExtensions)) {
          return null;
        }
      }

      return await _withinSize(picked.map(_toMyPickedFile), maxSizeInBytes);
    } on PlatformException catch (_) {}
    return null;
  }

  /// The files no larger than [maxSizeInBytes] (all of them when it is null).
  static Future<List<MyPickedFile>> _withinSize(
    Iterable<MyPickedFile> files,
    int? maxSizeInBytes,
  ) async {
    final result = <MyPickedFile>[];
    for (final file in files) {
      if (await _validateFileSize(file, maxSizeInBytes)) result.add(file);
    }
    return result;
  }

  /// Lets the user pick an image or file, asking for the source first on
  /// mobile.
  ///
  /// On desktop it opens [pickFile] when [isFilePicker] is `true` (with
  /// [allowedExtensions]) and [pickImage] otherwise. On other platforms it
  /// shows a dialog offering camera and gallery. Returns `null` if the user
  /// cancels.
  static Future<MyPickedFile?> showFilePickerPopup(
    BuildContext context, {
    bool isFilePicker = false,
    List<String>? allowedExtensions,
  }) async {
    if (MyPlatform.isDesktop) {
      return isFilePicker
          ? await pickFile(allowedExtensions: allowedExtensions)
          : await pickImage();
    }

    return _showImagePickerDialog(context, isFilePicker: isFilePicker);

    // return context.isCompact
    //     ? await _showImagePickerSheet(context, isFilePicker: isFilePicker)
    //     : await _showImagePickerDialog(context, isFilePicker: isFilePicker);
  }

  static Future<MyPickedFile?> _showImagePickerDialog(
    BuildContext context, {
    bool isFilePicker = false,
  }) => MyDialog.show<MyPickedFile?>(
    context: context,
    builder: (context) {
      final translations = MyTranslations.of(context);
      return MyAlertDialog.vertical(
        title: translations.uploadImage,
        content: translations.uploadImagePrompt,
        buttons: [
          MyDialogButtonOptions(
            title: translations.captureFromCamera,
            titleColor: context.colorScheme.primaryForeground,
            action: () async {
              final image = await pickImage(imageSource: ImageSource.camera);
              if (context.mounted) {
                Navigator.of(context).pop<MyPickedFile>(image);
              }
            },
          ),
          MyDialogButtonOptions(
            title: translations.uploadFromGallery,
            action: () async {
              final image = await pickImage();
              if (context.mounted) {
                Navigator.of(context).pop<MyPickedFile>(image);
              }
            },
            type: MyButtonType.outline,
          ),
          MyDialogButtonOptions(
            title: translations.cancel,
            action: () async {
              if (context.mounted) Navigator.of(context).pop();
            },
            type: MyButtonType.destructive,
            titleColor: context.colorScheme.destructiveForeground,
          ),
        ],
      );
    },
  );
}
