import 'package:dio/dio.dart';

import '../core/download_request.dart';
import '../core/network_request.dart';
import './dio_download_delegate.dart';

/// Fallback delegate used when no supported platform implementation exists.
class UnsupportedDioDownloadDelegate implements MyDioDownloadDelegate {
  /// Creates the unsupported delegate.
  const UnsupportedDioDownloadDelegate();

  @override
  Future<void> cleanup({
    required MyPreparedDownload preparedDownload,
    required MyNetworkRequest networkRequest,
    bool bestEffort = false,
  }) async {}

  @override
  Future<Response<dynamic>> dispatch({
    required Dio dio,
    required MyNetworkRequest request,
    required MyPreparedDownload preparedDownload,
    required Map<String, String> headers,
    required CancelToken? cancelToken,
    required Duration timeout,
  }) {
    throw UnsupportedError('Downloads are not supported on this platform.');
  }

  @override
  Future<MyDownloadArtifact> finalize({
    required MyDownloadRequest request,
    required MyNetworkRequest networkRequest,
    required MyPreparedDownload preparedDownload,
    required Response<dynamic> response,
  }) {
    throw UnsupportedError('Downloads are not supported on this platform.');
  }

  @override
  bool isStorageError(Object? error) => false;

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
  String? storageErrorMessage(Object? error) => null;
}

/// Creates the fallback download delegate.
MyDioDownloadDelegate createDioDownloadDelegate() {
  return const UnsupportedDioDownloadDelegate();
}
