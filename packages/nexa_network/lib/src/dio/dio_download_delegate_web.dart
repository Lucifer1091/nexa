import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:nexa_core/nexa_core.dart';

import '../core/download_request.dart';
import '../core/network_request.dart';
import './dio_download_delegate.dart';

/// Creates the web download delegate.
MyDioDownloadDelegate createDioDownloadDelegate() {
  return const WebDioDownloadDelegate();
}

/// Web download delegate that returns in-memory [MyPickedFile] instances.
class WebDioDownloadDelegate implements MyDioDownloadDelegate {
  /// Creates the web delegate.
  const WebDioDownloadDelegate();

  @override
  Future<MyPreparedDownload> prepare({
    required MyDownloadRequest request,
    required MyNetworkRequest networkRequest,
  }) async {
    return MyPreparedDownload(
      suggestedFileName: inferDownloadFileName(request.path),
    );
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
    final Map<String, dynamic> extra = Map<String, dynamic>.from(request.extra);
    return dio.request<List<int>>(
      request.path,
      queryParameters: request.query,
      cancelToken: cancelToken,
      onReceiveProgress: request.onReceiveProgress,
      options: Options(
        method: request.method.value,
        headers: headers,
        sendTimeout: timeout,
        receiveTimeout: timeout,
        validateStatus: (_) => true,
        responseType: ResponseType.bytes,
        extra: extra,
      ),
    );
  }

  @override
  Future<MyDownloadArtifact> finalize({
    required MyDownloadRequest request,
    required MyNetworkRequest networkRequest,
    required MyPreparedDownload preparedDownload,
    required Response<dynamic> response,
  }) async {
    final Uint8List bytes = _asBytes(response.data);
    final String? mimeType = _mimeTypeFromResponse(response);
    final String fileName =
        filenameFromHeaders(response.headers.map) ??
        preparedDownload.suggestedFileName;

    return MyDownloadArtifact(
      file: MyPickedFile.fromData(bytes, mimeType: mimeType, name: fileName),
      bytesWritten: bytes.length,
    );
  }

  @override
  Future<void> cleanup({
    required MyPreparedDownload preparedDownload,
    required MyNetworkRequest networkRequest,
    bool bestEffort = false,
  }) async {}

  @override
  bool isStorageError(Object? error) => false;

  @override
  String? storageErrorMessage(Object? error) => null;

  Uint8List _asBytes(Object? payload) {
    if (payload is Uint8List) {
      return payload;
    }
    if (payload is List<int>) {
      return Uint8List.fromList(payload);
    }
    return Uint8List(0);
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
