import 'network_cancel_token.dart';
import 'network_request.dart' show MyProgressCallback;
import 'retry_policy.dart';

const Object _unset = Object();

/// Immutable description of a file download request.
class MyDownloadRequest {
  /// Creates a download request description.
  const MyDownloadRequest({
    required this.path,
    this.savePath,
    this.query = const <String, dynamic>{},
    this.headers = const <String, String>{},
    this.timeout,
    this.requiresAuth = false,
    this.retryPolicy,
    this.cancelToken,
    this.extra = const <String, Object?>{},
    this.onReceiveProgress,
    this.overwriteExisting = true,
  });

  /// Relative path or absolute URL.
  final String path;

  /// Optional final destination path on disk for native platforms.
  final String? savePath;

  /// Query parameters appended to the request URL.
  final Map<String, dynamic> query;

  /// Request-specific headers.
  final Map<String, String> headers;

  /// Timeout override for this request.
  final Duration? timeout;

  /// Whether auth headers should be attached automatically.
  final bool requiresAuth;

  /// Retry policy override for this request.
  final MyRetryPolicy? retryPolicy;

  /// Optional transport-specific cancellation handle.
  final MyNetworkCancelToken? cancelToken;

  /// Extra metadata carried alongside the request.
  final Map<String, Object?> extra;

  /// Callback invoked as bytes are downloaded.
  final MyProgressCallback? onReceiveProgress;

  /// Whether an existing destination file should be replaced on success.
  final bool overwriteExisting;

  /// Creates a new request with overridden values.
  ///
  /// Pass `null` to clear a nullable field, for example
  /// `copyWith(timeout: null)` to fall back to the default timeout.
  MyDownloadRequest copyWith({
    String? path,
    Object? savePath = _unset,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    Object? timeout = _unset,
    bool? requiresAuth,
    Object? retryPolicy = _unset,
    Object? cancelToken = _unset,
    Map<String, Object?>? extra,
    Object? onReceiveProgress = _unset,
    bool? overwriteExisting,
  }) {
    return MyDownloadRequest(
      path: path ?? this.path,
      savePath: identical(savePath, _unset)
          ? this.savePath
          : savePath as String?,
      query: query ?? this.query,
      headers: headers ?? this.headers,
      timeout: identical(timeout, _unset) ? this.timeout : timeout as Duration?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      retryPolicy: identical(retryPolicy, _unset)
          ? this.retryPolicy
          : retryPolicy as MyRetryPolicy?,
      cancelToken: identical(cancelToken, _unset)
          ? this.cancelToken
          : cancelToken as MyNetworkCancelToken?,
      extra: extra ?? this.extra,
      onReceiveProgress: identical(onReceiveProgress, _unset)
          ? this.onReceiveProgress
          : onReceiveProgress as MyProgressCallback?,
      overwriteExisting: overwriteExisting ?? this.overwriteExisting,
    );
  }
}
