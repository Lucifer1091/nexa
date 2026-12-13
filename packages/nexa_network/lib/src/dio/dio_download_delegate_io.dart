// ignore_for_file: avoid_slow_async_io

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:nexa_core/nexa_core.dart';
import 'package:path/path.dart' as path;

import '../core/download_request.dart';
import '../core/network_exception.dart';
import '../core/network_request.dart';
import './dio_download_delegate.dart';

/// Creates the native download delegate.
MyDioDownloadDelegate createDioDownloadDelegate() {
  return const IoDioDownloadDelegate();
}

/// Native/mobile/desktop download delegate backed by `dart:io`.
class IoDioDownloadDelegate implements MyDioDownloadDelegate {
  /// Creates the native delegate.
  const IoDioDownloadDelegate();

  /// Without a `savePath`, the download is staged in the system temp folder
  /// and only gets its own folder once it succeeds (see [finalize]).
  @override
  Future<MyPreparedDownload> prepare({
    required MyDownloadRequest request,
    required MyNetworkRequest networkRequest,
  }) async {
    final String suggestedFileName = inferDownloadFileName(request.path);
    final String? savePath = request.savePath;
    if (savePath == null || savePath.trim().isEmpty) {
      return MyPreparedDownload(
        suggestedFileName: suggestedFileName,
        tempPath: path.join(
          Directory.systemTemp.path,
          'nexa_download_${MyGuid.uuid()}.part',
        ),
      );
    }

    final File destinationFile = File(savePath);
    final MyPreparedDownload prepared = MyPreparedDownload(
      suggestedFileName: suggestedFileName,
      filePath: savePath,
      tempPath: _temporaryDownloadPath(savePath),
    );
    try {
      if (!await destinationFile.parent.exists()) {
        await destinationFile.parent.create(recursive: true);
      }
      if (!request.overwriteExisting && await destinationFile.exists()) {
        throw MyNetworkException.storage(
          message: 'Destination file already exists: ${destinationFile.path}',
          request: networkRequest,
        );
      }
      await cleanup(preparedDownload: prepared, networkRequest: networkRequest);
      return prepared;
    } on FileSystemException catch (error, stackTrace) {
      throw MyNetworkException.storage(
        message: 'Failed to prepare download destination',
        request: networkRequest,
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<Response<dynamic>> dispatch({
    required Dio dio,
    required MyNetworkRequest request,
    required MyPreparedDownload preparedDownload,
    required Map<String, String> headers,
    required CancelToken? cancelToken,
    required Duration timeout,
  }) {
    final String savePath = preparedDownload.tempPath!;
    final Map<String, dynamic> extra = Map<String, dynamic>.from(request.extra);
    return dio.download(
      request.path,
      savePath,
      queryParameters: request.query,
      cancelToken: cancelToken,
      onReceiveProgress: request.onReceiveProgress,
      options: Options(
        headers: headers,
        sendTimeout: timeout,
        receiveTimeout: timeout,
        validateStatus: (_) => true,
        extra: extra,
      ),
    );
  }

  /// Moves the finished download into place.
  ///
  /// Without a `savePath`, the file goes into a new folder in the system temp
  /// folder, named after the response's `Content-Disposition` header, or
  /// the last part of the URL when there is none.
  @override
  Future<MyDownloadArtifact> finalize({
    required MyDownloadRequest request,
    required MyNetworkRequest networkRequest,
    required MyPreparedDownload preparedDownload,
    required Response<dynamic> response,
  }) async {
    final File tempFile = File(preparedDownload.tempPath!);
    if (!await tempFile.exists()) {
      throw MyNetworkException.storage(
        message: 'Temporary download file is missing',
        request: networkRequest,
      );
    }
    Directory? ownDirectory;
    final String finalPath;
    try {
      if (preparedDownload.filePath case final String filePath) {
        finalPath = filePath;
      } else {
        ownDirectory = await Directory.systemTemp.createTemp('nexa_download_');
        finalPath = path.join(
          ownDirectory.path,
          _safeFileName(filenameFromHeaders(response.headers.map)) ??
              preparedDownload.suggestedFileName,
        );
      }
    } on FileSystemException catch (error, stackTrace) {
      await _deleteQuietly(tempFile);
      throw MyNetworkException.storage(
        message: 'Failed to create a folder for the download',
        request: networkRequest,
        cause: error,
        stackTrace: stackTrace,
      );
    }
    final File destinationFile = File(finalPath);
    final File backupFile = File(_backupDownloadPath(finalPath));
    bool committed = false;

    try {
      if (await destinationFile.exists()) {
        await backupFile.parent.create(recursive: true);
        if (await backupFile.exists()) {
          await backupFile.delete();
        }
        await destinationFile.rename(backupFile.path);
      }

      final File completedFile = await tempFile.rename(destinationFile.path);
      committed = true;
      return MyDownloadArtifact(
        file: MyPickedFile.fromPath(
          completedFile.path,
          mimeType: _mimeTypeFromResponse(response),
        ),
        filePath: completedFile.path,
        bytesWritten: completedFile.lengthSync(),
      );
    } on FileSystemException catch (error, stackTrace) {
      try {
        await _restoreBackupIfNeeded(
          destinationFile: destinationFile,
          backupFile: backupFile,
        );
      } on FileSystemException {
        // Keep the original write failure as the surfaced error.
      }
      if (ownDirectory != null) {
        try {
          await ownDirectory.delete(recursive: true);
        } on FileSystemException {
          // Best-effort cleanup only.
        }
      }
      throw MyNetworkException.storage(
        message: 'Failed to finalize downloaded file',
        request: networkRequest,
        cause: error,
        stackTrace: stackTrace,
      );
    } finally {
      if (committed && await backupFile.exists()) {
        try {
          await backupFile.delete();
        } on FileSystemException {
          // Best-effort cleanup only after a successful commit.
        }
      }
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } on FileSystemException {
          // Best-effort cleanup only.
        }
      }
    }
  }

  @override
  Future<void> cleanup({
    required MyPreparedDownload preparedDownload,
    required MyNetworkRequest networkRequest,
    bool bestEffort = false,
  }) async {
    final List<String> candidates = <String>[
      if (preparedDownload.tempPath != null) preparedDownload.tempPath!,
      if (preparedDownload.filePath != null)
        _backupDownloadPath(preparedDownload.filePath!),
    ];

    for (final String candidate in candidates) {
      final File file = File(candidate);
      try {
        if (await file.exists()) {
          await file.delete();
        }
      } on FileSystemException catch (error, stackTrace) {
        if (bestEffort) {
          continue;
        }
        throw MyNetworkException.storage(
          message: 'Failed to clean up temporary download file',
          request: networkRequest,
          cause: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  @override
  bool isStorageError(Object? error) => error is FileSystemException;

  @override
  String? storageErrorMessage(Object? error) {
    if (error is FileSystemException) {
      return error.message;
    }
    return null;
  }

  /// The last part of a server-supplied file name, or `null` when nothing
  /// usable is left. Strips folders so a name like `../../x` stays inside
  /// the download folder.
  String? _safeFileName(String? name) {
    if (name == null) return null;
    final String last = name.split(RegExp(r'[\\/]')).last.trim();
    return last.isEmpty || last == '.' || last == '..' ? null : last;
  }

  Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Best-effort cleanup only.
    }
  }

  Future<void> _restoreBackupIfNeeded({
    required File destinationFile,
    required File backupFile,
  }) async {
    if (!await backupFile.exists()) {
      return;
    }
    if (await destinationFile.exists()) {
      await destinationFile.delete();
    }
    await backupFile.rename(destinationFile.path);
  }

  String _temporaryDownloadPath(String savePath) {
    return '$savePath.part';
  }

  String _backupDownloadPath(String savePath) {
    final String directory = path.dirname(savePath);
    final String fileName = path.basename(savePath);
    return path.join(directory, '$fileName.bak');
  }

  String? _mimeTypeFromResponse(Response<dynamic> response) {
    final String? contentType = response.headers.value(
      Headers.contentTypeHeader,
    );
    if (contentType == null || contentType.trim().isEmpty) {
      return null;
    }
    return contentType.split(';').first.trim();
  }
}
