import 'cache_policy.dart';
import 'network_cancel_token.dart';
import 'network_method.dart';
import 'retry_policy.dart';

const Object _unset = Object();

/// Signature for transfer progress notifications.
typedef MyProgressCallback = void Function(int count, int total);

/// Immutable description of a transport request.
class MyNetworkRequest {
  /// Creates a request description.
  const MyNetworkRequest({
    required this.path,
    this.method = MyRequestMethod.get,
    this.query = const <String, dynamic>{},
    this.headers = const <String, String>{},
    this.body,
    this.contentType,
    this.timeout,
    this.requiresAuth = false,
    this.retryPolicy,
    this.cachePolicy,
    this.cancelToken,
    this.extra = const <String, Object?>{},
    this.onSendProgress,
    this.onReceiveProgress,
  });

  /// Relative path or absolute URL.
  final String path;

  /// HTTP method.
  final MyRequestMethod method;

  /// Query parameters appended to the request URL.
  final Map<String, dynamic> query;

  /// Request-specific headers.
  final Map<String, String> headers;

  /// Request payload.
  final Object? body;

  /// Explicit request content type override.
  final String? contentType;

  /// Timeout override for this request.
  final Duration? timeout;

  /// Whether auth headers should be attached automatically.
  final bool requiresAuth;

  /// Retry policy override for this request.
  final MyRetryPolicy? retryPolicy;

  /// Cache policy override for this request.
  final MyCachePolicy? cachePolicy;

  /// Optional transport-specific cancellation handle.
  final MyNetworkCancelToken? cancelToken;

  /// Extra metadata carried alongside the request.
  final Map<String, Object?> extra;

  /// Callback invoked as bytes are uploaded.
  final MyProgressCallback? onSendProgress;

  /// Callback invoked as bytes are downloaded.
  final MyProgressCallback? onReceiveProgress;

  /// Creates a new request with overridden values.
  ///
  /// Pass `null` to clear a nullable field, for example
  /// `copyWith(timeout: null)` to fall back to the default timeout.
  MyNetworkRequest copyWith({
    String? path,
    MyRequestMethod? method,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    Object? body = _unset,
    Object? contentType = _unset,
    Object? timeout = _unset,
    bool? requiresAuth,
    Object? retryPolicy = _unset,
    Object? cachePolicy = _unset,
    Object? cancelToken = _unset,
    Map<String, Object?>? extra,
    Object? onSendProgress = _unset,
    Object? onReceiveProgress = _unset,
  }) {
    return MyNetworkRequest(
      path: path ?? this.path,
      method: method ?? this.method,
      query: query ?? this.query,
      headers: headers ?? this.headers,
      body: identical(body, _unset) ? this.body : body,
      contentType: identical(contentType, _unset)
          ? this.contentType
          : contentType as String?,
      timeout: identical(timeout, _unset) ? this.timeout : timeout as Duration?,
      requiresAuth: requiresAuth ?? this.requiresAuth,
      retryPolicy: identical(retryPolicy, _unset)
          ? this.retryPolicy
          : retryPolicy as MyRetryPolicy?,
      cachePolicy: identical(cachePolicy, _unset)
          ? this.cachePolicy
          : cachePolicy as MyCachePolicy?,
      cancelToken: identical(cancelToken, _unset)
          ? this.cancelToken
          : cancelToken as MyNetworkCancelToken?,
      extra: extra ?? this.extra,
      onSendProgress: identical(onSendProgress, _unset)
          ? this.onSendProgress
          : onSendProgress as MyProgressCallback?,
      onReceiveProgress: identical(onReceiveProgress, _unset)
          ? this.onReceiveProgress
          : onReceiveProgress as MyProgressCallback?,
    );
  }
}
