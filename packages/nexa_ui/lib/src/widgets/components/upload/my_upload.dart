import 'dart:async';
import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:nexa_theme/nexa_theme.dart';

import '../../../utilities/_io_file_stub.dart'
    if (dart.library.io) '../../../utilities/_io_file.dart';
import '../../common/my_decorator.dart';
import '../../common/my_gesture_detector.dart';
import '../../common/my_platform_scope.dart';
import '../../form/focusable.dart';
import '../image/my_image.dart';
import '../loading/indicators/my_loader_options.dart';
import '../loading/my_loader.dart';
import '../text/my_text.dart';

/// The kinds of media a [MyUpload] lets the user pick.
enum MyUploadMediaType {
  /// Photos.
  image,

  /// Videos.
  video,
}

/// Why a [MyUpload] rejected picked files; reported through
/// [MyUpload.onValidate].
enum MyUploadValidatorError {
  /// A file is larger than [MyUpload.sizeLimit].
  overSize,

  /// The files would exceed [MyUpload.max].
  overQuantity,
}

/// The state shown over a file's thumbnail in a [MyUpload].
enum MyUploadFileStatus {
  /// Uploaded; the thumbnail is shown without an overlay.
  success,

  /// Uploading; shows a spinner and [MyUploadFile.progress] or
  /// [MyUploadFile.loadingText].
  loading,

  /// Failed; shows an error icon and [MyUploadFile.errorText].
  error,

  /// Failed and can be retried; shows a retry icon and
  /// [MyUploadFile.retryText].
  retry,
}

/// The kind of change a [MyUpload] reports through [MyUpload.onChange].
enum MyUploadType {
  /// New files were picked.
  add,

  /// A file's delete button was tapped.
  remove,

  /// A file was replaced (see [MyUpload.enabledReplaceType]).
  replace,
}

/// The shape of the thumbnails and the add button in a [MyUpload].
enum MyUploadBoxType {
  /// Squares with rounded corners.
  roundedSquare,

  /// Circles.
  circle,
}

/// A file shown in a [MyUpload], with its upload state.
@immutable
class MyUploadFile {
  /// Creates an upload entry for [source] identified by [id].
  const MyUploadFile({
    required this.id,
    this.source,
    this.progress,
    this.status = MyUploadFileStatus.success,
    this.loadingText,
    this.retryText,
    this.errorText,
    this.canDelete = true,
  });

  /// Identifies the file; new picks get ids above the current maximum.
  final int id;

  /// What the thumbnail shows: anything [MyImage] accepts, such as a
  /// [MyPickedFile], a `File`, a URL or an asset path.
  final Object? source;

  /// Whether the thumbnail shows a delete button.
  final bool canDelete;

  /// Upload progress in percent, shown while [status] is
  /// [MyUploadFileStatus.loading]; [loadingText] is shown when null.
  final int? progress;

  /// Text shown while loading without a [progress].
  ///
  /// Defaults to [MyTranslations.loading].
  final String? loadingText;

  /// Text shown when [status] is [MyUploadFileStatus.retry].
  ///
  /// Defaults to [MyTranslations.uploadRetry].
  final String? retryText;

  /// Text shown when [status] is [MyUploadFileStatus.error].
  ///
  /// Defaults to [MyTranslations.uploadError].
  final String? errorText;

  /// The upload state shown over the thumbnail.
  final MyUploadFileStatus status;

  /// A key derived from [source], so thumbnails keep their state when the
  /// list changes.
  Key get key {
    return switch (source) {
      final MyPickedFile file => Key(file.path),
      final Object value => Key(ioFilePath(value) ?? value.toString()),
      null => const Key(''),
    };
  }

  /// Returns a copy with the given fields replaced.
  MyUploadFile copyWith({
    int? id,
    Object? source,
    int? progress,
    MyUploadFileStatus? status,
    String? loadingText,
    String? retryText,
    String? errorText,
    bool? canDelete,
  }) {
    return MyUploadFile(
      id: id ?? this.id,
      source: source ?? this.source,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      loadingText: loadingText ?? this.loadingText,
      retryText: retryText ?? this.retryText,
      errorText: errorText ?? this.errorText,
      canDelete: canDelete ?? this.canDelete,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MyUploadFile &&
            other.id == id &&
            other.source == source &&
            other.progress == progress &&
            other.status == status &&
            other.loadingText == loadingText &&
            other.retryText == retryText &&
            other.errorText == errorText &&
            other.canDelete == canDelete;
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    progress,
    status,
    loadingText,
    retryText,
    errorText,
    canDelete,
  );
}

/// Called with the error when picking files fails.
typedef MyUploadErrorEvent = void Function(Object e);

/// Called with the [MyUploadFile.id] of a tapped thumbnail.
typedef MyUploadClickEvent = void Function(int value);

/// Called with the affected [files] and the kind of change.
typedef MyUploadValueChangedEvent = void Function(
  List<MyUploadFile> files,
  MyUploadType type,
);

/// Called when picked files are rejected.
typedef MyUploadValidatorEvent = void Function(MyUploadValidatorError e);

/// A row of thumbnails with an add button for picking images or videos.
///
/// `MyUpload` is controlled: it shows [files] and reports picks, removals and
/// replacements through [onChange]; update [files] in response. Picking goes
/// through the [MyPlatformDelegate] installed with `MyUILayer(platform: ...)`
/// (for example `MyPlatformServices` from nexa_services).
///
/// For screen readers the add box is a button labelled
/// [MyTranslations.uploadImage] (or [MyTranslations.uploadFile] when only
/// videos are accepted; see [addSemanticsLabel]). Each thumbnail reads its
/// file name and, while uploading, its progress as a value; its delete button
/// reads [deleteSemanticsLabel]. When a file finishes uploading or fails, the
/// result is announced. The add box and the delete buttons can be focused and
/// activated with the keyboard. Each delete button takes a 36 by 36 pixel
/// area in the corner of its thumbnail, below the usual 48: a larger one
/// would cover the thumbnail, which opens the file.
///
/// ```dart
/// MyUpload(
///   files: files,
///   multiple: true,
///   max: 6,
///   sizeLimit: 5 * 1024, // KB
///   onChange: (changed, type) => setState(() {
///     switch (type) {
///       case MyUploadType.add:
///         files = [...files, ...changed];
///       case MyUploadType.remove:
///         files = [for (final f in files) if (f.id != changed.single.id) f];
///       case MyUploadType.replace:
///         files = [
///           for (final f in files) f.id == changed.single.id ? changed.single : f,
///         ];
///     }
///   }),
/// )
/// ```
class MyUpload extends StatefulWidget {
  /// Creates an upload field showing [files].
  const MyUpload({
    required this.files,
    super.key,
    this.max = 0,
    this.mediaType = const [MyUploadMediaType.image, MyUploadMediaType.video],
    this.sizeLimit,
    this.onCancel,
    this.onError,
    this.onValidate,
    this.onClick,
    this.onMaxLimitReached,
    this.onChange,
    this.multiple = false,
    this.width = 80.0,
    this.height = 80.0,
    this.type = MyUploadBoxType.roundedSquare,
    this.disabled = false,
    this.enabledReplaceType = false,
    this.wrapSpacing,
    this.wrapRunSpacing,
    this.wrapAlignment,
    this.addIcon,
    this.addSemanticsLabel,
    this.deleteSemanticsLabel,
    this.uploadedSemanticsLabel,
  });

  /// The files to show, in order.
  final List<MyUploadFile> files;

  /// The maximum number of files when [multiple] is true; `0` (the default)
  /// means no limit.
  ///
  /// The add button hides when the limit is reached, and picks that would
  /// exceed it are rejected through [onMaxLimitReached] or [onValidate].
  final int max;

  /// What can be picked. With [multiple] false, an image is picked if
  /// [MyUploadMediaType.image] is included, otherwise a video; nothing can be
  /// picked when it is empty.
  final List<MyUploadMediaType> mediaType;

  /// The maximum size of each file in kilobytes, or null for no limit.
  /// Larger picks are rejected with [MyUploadValidatorError.overSize].
  final double? sizeLimit;

  /// Whether the add button picks several files at once. Multiple picks are
  /// always images. Without it, the add button hides after one file.
  final bool multiple;

  /// Called when the user dismisses the picker without picking anything.
  final VoidCallback? onCancel;

  /// Called when picking or reading the picked files throws, for example
  /// when access is denied, and when the initial [files] exceed [max] and
  /// neither [onMaxLimitReached] nor [onValidate] is set.
  final MyUploadErrorEvent? onError;

  /// Called when picked files are rejected for their size or count.
  final MyUploadValidatorEvent? onValidate;

  /// Called with the id of a tapped thumbnail.
  final MyUploadClickEvent? onClick;

  /// Called instead of [onValidate] when [max] would be exceeded.
  final VoidCallback? onMaxLimitReached;

  /// Called when files are added, removed or replaced; update [files] here.
  final MyUploadValueChangedEvent? onChange;

  /// The width of each thumbnail and of the add button. Defaults to 80.
  final double? width;

  /// The height of each thumbnail and of the add button. Defaults to 80.
  final double? height;

  /// The shape of the thumbnails and the add button.
  final MyUploadBoxType type;

  /// Whether tapping a thumbnail picks a file that replaces it (reported as
  /// [MyUploadType.replace]).
  final bool? enabledReplaceType;

  /// Whether the add button ignores taps.
  final bool? disabled;

  /// The horizontal gap between thumbnails. Defaults to 8.
  final double? wrapSpacing;

  /// The vertical gap between rows of thumbnails. Defaults to 16.
  final double? wrapRunSpacing;

  /// How thumbnails are aligned in each row. Defaults to
  /// [WrapAlignment.start].
  final WrapAlignment? wrapAlignment;

  /// The icon of the add button. Defaults to Lucide's `imagePlus`.
  final IconData? addIcon;

  /// What screen readers announce for the add box.
  ///
  /// Defaults to [MyTranslations.uploadImage], or [MyTranslations.uploadFile]
  /// when [mediaType] has no images.
  final String? addSemanticsLabel;

  /// Builds what screen readers announce for the delete button of a file from
  /// the file's name. Defaults to `Remove photo.jpg`.
  final String Function(String fileName)? deleteSemanticsLabel;

  /// Builds the announcement made when a file finishes uploading, from the
  /// file's name. Defaults to `photo.jpg uploaded`.
  ///
  /// A failed upload announces the file's error or retry text instead.
  final String Function(String fileName)? uploadedSemanticsLabel;

  @override
  State<MyUpload> createState() => _MyUploadState();
}

class _MyUploadState extends State<MyUpload> {
  List<MyUploadFile> fileList = [];

  /// Whether a pick is in progress. A second tap meanwhile is ignored: both
  /// picks would number their files from the same list and repeat ids.
  bool _busy = false;

  bool get canUpload => widget.multiple
      ? (widget.max == 0 || fileList.length < widget.max)
      : fileList.isEmpty;

  final Map<MyUploadBoxType, MyImageType> _imageTypeMap = {
    MyUploadBoxType.roundedSquare: MyImageType.squircle,
    MyUploadBoxType.circle: MyImageType.circle,
  };

  @override
  void initState() {
    super.initState();
    fileList = widget.files;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _validateInitialFiles();
    });
  }

  @override
  void didUpdateWidget(covariant MyUpload oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.files, oldWidget.files)) {
      _announceFinishedUploads(oldWidget.files, widget.files);
      fileList = widget.files;
    }
  }

  /// Announces the files that were uploading in [before] and have finished
  /// or failed in [after].
  void _announceFinishedUploads(
    List<MyUploadFile> before,
    List<MyUploadFile> after,
  ) {
    final loading = {
      for (final file in before)
        if (file.status == MyUploadFileStatus.loading) file.id,
    };
    if (loading.isEmpty) return;
    final t = MyTranslations.of(context);
    for (final file in after) {
      if (!loading.contains(file.id)) continue;
      final name = _fileName(file);
      final String? message = switch (file.status) {
        MyUploadFileStatus.loading => null,
        MyUploadFileStatus.success =>
          widget.uploadedSemanticsLabel?.call(name) ?? '$name uploaded',
        MyUploadFileStatus.error => '$name: ${file.errorText ?? t.uploadError}',
        MyUploadFileStatus.retry => '$name: ${file.retryText ?? t.uploadRetry}',
      };
      if (message == null) continue;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          message,
          Directionality.of(context),
        ),
      );
    }
  }

  /// The name of [file] read by screen readers: the picked file's name, or
  /// the last path segment of its source.
  static String _fileName(MyUploadFile file) {
    final Object? source = file.source;
    if (source is MyPickedFile) return source.name;
    if (source == null) return '${file.id}';
    final path = ioFilePath(source) ?? source.toString();
    final segments = (Uri.tryParse(path)?.pathSegments ?? const <String>[])
        .where((segment) => segment.isNotEmpty);
    return segments.isNotEmpty ? segments.last : path;
  }

  void _validateInitialFiles() {
    if (widget.max > 0 && fileList.length > widget.max) {
      if (widget.onMaxLimitReached != null) {
        widget.onMaxLimitReached!();
      } else if (widget.onValidate != null) {
        widget.onValidate!(MyUploadValidatorError.overQuantity);
      } else {
        // A configuration mistake: report it rather than throw from a frame
        // callback.
        final error = StateError(
          'MyUpload: ${fileList.length} initial files exceed max '
          '(${widget.max}).',
        );
        if (widget.onError != null) {
          widget.onError!(error);
        } else {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              library: 'nexa_ui',
              context: ErrorDescription('while checking MyUpload.files'),
            ),
          );
        }
      }
    }
  }

  /// Runs [pick] unless another pick is in progress, reporting what it
  /// throws (reading a file's size, for example) through [MyUpload.onError].
  Future<void> _pickExclusively(Future<void> Function() pick) async {
    if (_busy) return;
    _busy = true;
    try {
      await pick();
    } on Object catch (e, stack) {
      if (!mounted) return;
      if (widget.onError != null) {
        widget.onError!(e);
      } else {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: e,
            stack: stack,
            library: 'nexa_ui',
            context: ErrorDescription('while picking files for MyUpload'),
          ),
        );
      }
    } finally {
      _busy = false;
    }
  }

  Future<List<MyPickedFile>> getMediaFromPicker(bool isMultiple) async {
    if (widget.mediaType.isEmpty) return [];

    var medias = <MyPickedFile>[];
    final platform = MyPlatformScope.of(context, listen: false);

    try {
      if (isMultiple) {
        medias = await platform.pickImages();
      } else {
        MyPickedFile? media;

        if (widget.mediaType.contains(MyUploadMediaType.image)) {
          media = await platform.pickImage();
        } else {
          media = await platform.pickVideo();
        }

        if (media != null) medias = [media];
      }

      // The upload may have been removed while the picker was open.
      if (!mounted) return [];

      if (medias.isEmpty) {
        widget.onCancel?.call();
        return [];
      }

      if (widget.max > 0 &&
          isMultiple &&
          fileList.length + medias.length > widget.max) {
        if (widget.onMaxLimitReached != null) {
          widget.onMaxLimitReached!();
        } else if (widget.onValidate != null) {
          widget.onValidate?.call(MyUploadValidatorError.overQuantity);
        }
        return [];
      }
    } on PlatformException catch (e) {
      if (mounted) widget.onError?.call(e);
      return [];
    } catch (e) {
      if (mounted) widget.onError?.call(e);
      return [];
    }

    return medias;
  }

  Future<void> extractImageList(List<MyPickedFile> files) async {
    if (!canUpload || files.isEmpty) return;

    final result = await validateResources(files);
    if (!mounted) return;

    if (result != null) {
      widget.onValidate?.call(result);
      return;
    }

    final originMaxKeys = fileList.isEmpty
        ? 0
        : fileList.map((file) => file.id).reduce(max);

    final newFiles = <MyUploadFile>[];
    for (var i = 0; i < files.length; i++) {
      newFiles.add(MyUploadFile(id: originMaxKeys + i + 1, source: files[i]));
    }

    widget.onChange?.call(newFiles, MyUploadType.add);
  }

  Future<void> replaceMedia(
    List<MyPickedFile> files,
    MyUploadFile oldFile,
  ) async {
    if (files.isEmpty || files.length != 1) return;

    final result = await validateResources(files, false);
    if (!mounted) return;

    if (result != null) {
      widget.onValidate?.call(result);
      return;
    }

    final newFile = MyUploadFile(id: oldFile.id, source: files[0]);

    widget.onChange?.call([newFile], MyUploadType.replace);
  }

  Future<MyUploadValidatorError?> validateResources(
    List<MyPickedFile> files, [
    bool? multiple,
  ]) async {
    MyUploadValidatorError? error;

    var isMultiple = multiple ?? widget.multiple;

    if (multiple != null) isMultiple = multiple;

    if (isMultiple && widget.max > 0) {
      final remain = widget.max - fileList.length;

      if (files.length > remain) {
        return MyUploadValidatorError.overQuantity;
      }
    }

    for (final file in files) {
      if (widget.sizeLimit != null) {
        final fileSize = await file.length();
        final sizeLimitInBytes = widget.sizeLimit! * 1024;
        if (fileSize > sizeLimitInBytes) {
          error = MyUploadValidatorError.overSize;
          break;
        }
      }
    }

    return error;
  }

  void onDelete(MyUploadFile file) {
    widget.onChange?.call([file], MyUploadType.remove);
  }

  @override
  Widget build(BuildContext context) {
    final children = fileList.map((f) => _buildImageBox(context, f)).toList();
    if (canUpload) {
      children.add(
        _buildUploadBox(
          context,
          shouldDisplay: canUpload,
          onTap: () async {
            if (widget.disabled ?? false) return;

            await _pickExclusively(() async {
              final files = await getMediaFromPicker(widget.multiple);
              if (!mounted) return;
              await extractImageList(files);
            });
          },
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: widget.wrapSpacing ?? 8,
        runSpacing: widget.wrapRunSpacing ?? 16,
        alignment: widget.wrapAlignment ?? WrapAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildUploadBox(
    BuildContext context, {
    void Function()? onTap,
    bool shouldDisplay = true,
  }) {
    final t = MyTranslations.of(context);
    final enabled = !(widget.disabled ?? false);
    return Visibility(
      visible: shouldDisplay,
      child: _UploadButton(
        enabled: enabled,
        onTap: onTap,
        label:
            widget.addSemanticsLabel ??
            (widget.mediaType.contains(MyUploadMediaType.image)
                ? t.uploadImage
                : t.uploadFile),
        radius: widget.type == MyUploadBoxType.circle
            ? MyBorderRadius.round
            : MyBorderRadius.medium,
        child: _buildAddBox(context),
      ),
    );
  }

  Widget _buildAddBox(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: widget.type == MyUploadBoxType.circle
          ? BoxDecoration(
              shape: BoxShape.circle,
              color: context.colorScheme.secondary,
            )
          : BoxDecoration(
              color: context.colorScheme.secondary,
              borderRadius: MyBorderRadius.medium,
            ),
      child: Center(
        child: Icon(
          widget.addIcon ?? LucideIcons.imagePlus,
          color: context.colorScheme.mutedForeground,
        ),
      ),
    );
  }

  Widget _buildImageBox(BuildContext context, MyUploadFile file) {
    final name = _fileName(file);
    final tappable =
        widget.onClick != null || (widget.enabledReplaceType ?? false);
    final Widget box = MyGestureDetector(
      excludeFromSemantics: true,
      onTap: () => _handleImageTap(file),
      child: Stack(
        children: [
          MyImage(
            key: file.key,
            width: widget.width,
            height: widget.height,
            source: file.source,
            type: _imageTypeMap[widget.type] ?? MyImageType.squircle,
          ),
          Visibility(
            visible: file.status != MyUploadFileStatus.success,
            child: ExcludeSemantics(child: _buildShadowBox(file)),
          ),
          Visibility(
            visible: file.canDelete,
            child: PositionedDirectional(
              end: 0,
              top: 0,
              child: _buildDeleteButton(file, name),
            ),
          ),
        ],
      ),
    );

    // The thumbnail and its status are one node; the delete button, a
    // separate container, stays its own node.
    return Semantics(
      container: true,
      image: true,
      button: tappable,
      label: name,
      value: _statusValue(file),
      onTap: tappable ? () => _handleImageTap(file) : null,
      child: box,
    );
  }

  Future<void> _handleImageTap(MyUploadFile file) async {
    widget.onClick?.call(file.id);

    if (widget.enabledReplaceType ?? false) {
      await _pickExclusively(() async {
        final files = await getMediaFromPicker(false);
        if (!mounted) return;
        await replaceMedia(files, file);
      });
    }
  }

  /// The status of [file] as screen readers read it: the progress while
  /// uploading, the error or retry text, or nothing once uploaded.
  String? _statusValue(MyUploadFile file) {
    final t = MyTranslations.of(context);
    return switch (file.status) {
      MyUploadFileStatus.success => null,
      MyUploadFileStatus.loading =>
        file.progress != null
            ? '${file.progress}%'
            : file.loadingText ?? t.loading,
      MyUploadFileStatus.retry => file.retryText ?? t.uploadRetry,
      MyUploadFileStatus.error => file.errorText ?? t.uploadError,
    };
  }

  /// The delete button of [file]: a 20 pixel badge in the corner of the
  /// thumbnail with a [_kDeleteTapExtent] pixel square tap area.
  Widget _buildDeleteButton(MyUploadFile file, String name) {
    final badge = Container(
      width: 20,
      height: 20,
      decoration: widget.type == MyUploadBoxType.circle
          ? const BoxDecoration(
              shape: BoxShape.circle,
              color: Color.fromRGBO(0, 0, 0, 0.6),
            )
          : const BoxDecoration(
              color: Color.fromRGBO(0, 0, 0, 0.6),
              borderRadius: BorderRadiusDirectional.only(
                bottomStart: MyRadi.medium,
                topEnd: MyRadi.medium,
              ),
            ),
      child: const Center(
        child: Icon(Icons.close_rounded, size: 16, color: Colors.white),
      ),
    );
    return _UploadButton(
      onTap: () => onDelete(file),
      label: widget.deleteSemanticsLabel?.call(name) ?? 'Remove $name',
      radius: MyBorderRadius.small,
      // Larger than the badge, but not so large that it covers the middle
      // of an 80 pixel thumbnail, which opens the file.
      child: SizedBox.square(
        dimension: _kDeleteTapExtent,
        child: Align(alignment: AlignmentDirectional.topEnd, child: badge),
      ),
    );
  }

  Widget _buildShadowBox(MyUploadFile file) {
    var displayText = '';
    switch (file.status) {
      case MyUploadFileStatus.loading:
        displayText = file.progress != null
            ? '${file.progress!}%'
            : file.loadingText ?? MyTranslations.of(context).loading;
      case MyUploadFileStatus.retry:
        displayText = file.retryText ?? MyTranslations.of(context).uploadRetry;
      case MyUploadFileStatus.error:
        displayText = file.errorText ?? MyTranslations.of(context).uploadError;
      case MyUploadFileStatus.success:
        break;
    }

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: widget.type == MyUploadBoxType.circle
          ? const BoxDecoration(
              shape: BoxShape.circle,
              color: Color.fromRGBO(0, 0, 0, 0.4),
            )
          : BoxDecoration(
              color: const Color.fromRGBO(0, 0, 0, 0.4),
              borderRadius: MyBorderRadius.medium,
            ),
      // The thumbnail has a fixed size: large text is scaled down to fit.
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Visibility(
                visible: file.status == MyUploadFileStatus.loading,
                child: MyLoader(
                  size: MyLoaderSize.extraSmall,
                  options: MyLoaderOptions(strokeWidth: 2.5),
                ),
              ),
              Visibility(
                visible:
                    file.status == MyUploadFileStatus.retry ||
                    file.status == MyUploadFileStatus.error,
                child: Icon(
                  file.status == MyUploadFileStatus.retry
                      ? LucideIcons.refreshCw
                      : LucideIcons.circleSlash,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: MyText(
                  displayText,
                  textColor: Colors.white,
                  style: const TextStyle(fontSize: 12, height: 1.67),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The side of the square tap area of a thumbnail's delete button.
const double _kDeleteTapExtent = 36;

/// A button of [MyUpload] for screen readers ([label]) and the keyboard
/// (enter and space call [onTap]), with a focus ring.
class _UploadButton extends StatelessWidget {
  const _UploadButton({
    required this.label,
    required this.onTap,
    required this.radius,
    required this.child,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final BorderRadius radius;
  final bool enabled;
  final Widget child;

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.numpadEnter &&
        key != LogicalKeyboardKey.space) {
      return KeyEventResult.ignored;
    }
    onTap?.call();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final VoidCallback? action = enabled ? onTap : null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: action,
      child: MyFocusable(
        params: MyFocusableParams(canRequestFocus: enabled),
        onKeyEvent: _handleKey,
        builder: (context, focused, child) => MyDecorator(
          focused: focused,
          offset: 1,
          radius: radius,
          child: child,
        ),
        child: MyGestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: action,
          child: ExcludeSemantics(child: child),
        ),
      ),
    );
  }
}
