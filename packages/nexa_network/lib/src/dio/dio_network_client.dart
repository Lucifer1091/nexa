import 'dart:async';

import 'package:dio/dio.dart';

import '../core/cache_policy.dart';
import '../core/cache_store.dart';
import '../core/connectivity_probe.dart';
import '../core/download_request.dart';
import '../core/download_result.dart';
import '../core/network_client.dart';
import '../core/network_config.dart';
import '../core/network_exception.dart';
import '../core/network_interceptor.dart';
import '../core/network_method.dart';
import '../core/network_request.dart';
import '../core/network_response.dart';
import '../core/network_response_decoder.dart';
import '../core/retry_policy.dart';
import './dio_download_delegate.dart';
import './network_log_interceptor.dart';

const String _operationExtraKey = 'network.operation';
const String _downloadOperation = 'download';

/// Dio-backed implementation of [MyNetworkClient].
///
/// Every request goes through the same steps: request interceptors, the
/// cache (for `GET`), the connectivity probe, then up to
/// `MyRetryPolicy.maxAttempts` tries. A `401` on a request with
/// `requiresAuth` refreshes the token once and tries again; refreshes
/// started by requests that fail together are shared. Any failure,
/// including one thrown by a token provider, probe or interceptor, reaches
/// the caller as a [MyNetworkException], after the `onError` interceptors.
class MyDioNetworkClient implements MyNetworkClient {
  /// Creates a Dio-based network client.
  ///
  /// Pass [dio] to customise the transport (adapters, proxies, certificate
  /// pinning). Its options are kept, except that an empty `baseUrl` is set
  /// to `config.baseUrl`; every request accepts any status code so the
  /// client can map errors and refresh tokens itself.
  MyDioNetworkClient({
    required MyNetworkConfig config,
    Dio? dio,
    MyDioDownloadDelegate? downloadDelegate,
  }) : _config = config,
       _downloadDelegate = downloadDelegate ?? createDioDownloadDelegate(),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: config.baseUrl,
               connectTimeout: config.defaultTimeout,
               receiveTimeout: config.defaultTimeout,
               sendTimeout: config.defaultTimeout,
               headers: config.defaultHeaders,
               validateStatus: _acceptAnyStatus,
             ),
           ) {
    if (_dio.options.baseUrl.isEmpty && config.baseUrl.isNotEmpty) {
      _dio.options.baseUrl = config.baseUrl;
    }
    if (_config.loggerConfig.isEnabled) {
      _dio.interceptors.add(NetworkLogInterceptor(_config.loggerConfig));
    }
  }

  final MyNetworkConfig _config;
  final MyDioDownloadDelegate _downloadDelegate;
  final Dio _dio;

  /// The refresh in progress, shared by every request that gets a 401
  /// while it runs.
  Future<bool>? _refreshing;

  /// Underlying Dio instance for advanced transport customization.
  Dio get dio => _dio;

  @override
  Future<MyNetworkResponse<T>> send<T>(
    MyNetworkRequest request, {
    required MyNetworkResponseDecoder<T> decoder,
  }) {
    MyNetworkRequest current = request;
    return _guard(() => current, () async {
      current = await _applyRequestInterceptors(request);
      final MyNetworkRequest prepared = current;
      final MyCachePolicy cachePolicy =
          prepared.cachePolicy ?? _config.defaultCachePolicy;
      final _CacheLookup? cache = await _lookUpCache(prepared, cachePolicy);

      if (cache?.entry?.isExpired == false) {
        final MyNetworkResponse<T>? fresh = await _decodeCached(
          prepared,
          cache!,
          decoder,
        );
        if (fresh != null) return _applyResponseInterceptors(fresh);
      }

      final MyNetworkResponse<T> response;
      try {
        response = await _run(
          request: prepared,
          dispatch: (Map<String, String> headers) => _dio.request<dynamic>(
            prepared.path,
            data: prepared.body,
            queryParameters: prepared.query,
            cancelToken: _resolveCancelToken(prepared),
            onSendProgress: prepared.onSendProgress,
            onReceiveProgress: prepared.onReceiveProgress,
            options: Options(
              method: prepared.method.value,
              headers: headers,
              contentType: prepared.contentType,
              sendTimeout: _timeoutFor(prepared),
              receiveTimeout: _timeoutFor(prepared),
              validateStatus: _acceptAnyStatus,
            ),
          ),
          onSuccess: (Response<dynamic> raw) async {
            final MyNetworkResponse<T> decoded = await _decodeResponse<T>(
              request: prepared,
              rawData: raw.data,
              statusCode: raw.statusCode ?? 0,
              headers: _normalizeHeaders(raw.headers.map),
              decoder: decoder,
            );
            if (cache != null) {
              await _writeToCache(cache, decoded, cachePolicy);
            }
            return decoded;
          },
        );
      } on MyNetworkException catch (error) {
        if (cache != null &&
            cachePolicy.staleIfError &&
            _canServeStale(error)) {
          final MyNetworkResponse<T>? stale = await _decodeCached(
            prepared,
            cache,
            decoder,
          );
          if (stale != null) return _applyResponseInterceptors(stale);
        }
        rethrow;
      }
      return _applyResponseInterceptors(response);
    });
  }

  @override
  Future<MyDownloadResult> download(MyDownloadRequest request) {
    MyNetworkRequest current = _toNetworkRequest(request);
    return _guard(() => current, () async {
      current = await _applyRequestInterceptors(current);
      final MyNetworkRequest prepared = current;
      final MyDownloadRequest resolvedRequest = _toResolvedDownloadRequest(
        original: request,
        preparedRequest: prepared,
      );
      final MyPreparedDownload preparedDownload = await _downloadDelegate
          .prepare(request: resolvedRequest, networkRequest: prepared);

      return _run(
        request: prepared,
        beforeAttempt: () => _downloadDelegate.cleanup(
          preparedDownload: preparedDownload,
          networkRequest: prepared,
        ),
        afterFailure: () => _downloadDelegate.cleanup(
          preparedDownload: preparedDownload,
          networkRequest: prepared,
          bestEffort: true,
        ),
        dispatch: (Map<String, String> headers) => _downloadDelegate.dispatch(
          dio: _dio,
          request: prepared,
          preparedDownload: preparedDownload,
          headers: headers,
          cancelToken: _resolveCancelToken(prepared),
          timeout: _timeoutFor(prepared),
        ),
        onSuccess: (Response<dynamic> response) async {
          final MyDownloadArtifact artifact = await _downloadDelegate.finalize(
            request: resolvedRequest,
            networkRequest: prepared,
            preparedDownload: preparedDownload,
            response: response,
          );
          return _toDownloadResult(
            request: resolvedRequest,
            response: response,
            artifact: artifact,
          );
        },
      );
    });
  }

  @override
  Future<void> clearCache() async {
    await _config.cacheStore?.clear();
  }

  /// Runs [body], turning any error into a [MyNetworkException] and telling
  /// the error interceptors once.
  Future<R> _guard<R>(
    MyNetworkRequest Function() request,
    Future<R> Function() body,
  ) async {
    try {
      return await body();
    } on MyNetworkException catch (exception) {
      await _notifyErrorInterceptors(exception);
      rethrow;
    } catch (error, stackTrace) {
      final MyNetworkException exception = MyNetworkException.unknown(
        message: 'Unexpected error: $error',
        request: request(),
        cause: error,
        stackTrace: stackTrace,
      );
      await _notifyErrorInterceptors(exception);
      throw exception;
    }
  }

  /// Sends [request] with retries and one token refresh, shared by [send]
  /// and [download].
  Future<R> _run<R>({
    required MyNetworkRequest request,
    required Future<Response<dynamic>> Function(Map<String, String> headers)
    dispatch,
    required Future<R> Function(Response<dynamic> response) onSuccess,
    Future<void> Function()? beforeAttempt,
    Future<void> Function()? afterFailure,
  }) async {
    if (!await _hasConnection()) {
      throw MyNetworkException.connection(
        message: 'No internet connection',
        request: request,
      );
    }

    final MyRetryPolicy retryPolicy =
        request.retryPolicy ?? _config.defaultRetryPolicy;
    int attempt = 0;
    bool hasRetriedAuth = false;
    while (true) {
      attempt += 1;
      try {
        await beforeAttempt?.call();
        final (Map<String, String> headers, String? token) = await _headersFor(
          request,
        );
        final Response<dynamic> response = await dispatch(headers);
        final int statusCode = response.statusCode ?? 0;

        if (statusCode == 401 &&
            request.requiresAuth &&
            !hasRetriedAuth &&
            _config.authRefreshStrategy != null) {
          hasRetriedAuth = true;
          if (await _refreshAuth(usedToken: token)) {
            // The retry with the new token doesn't count as an attempt, so it
            // also happens with MyRetryPolicy.none. hasRetriedAuth stops loops.
            attempt -= 1;
            continue;
          }
        }

        if (!_isSuccessStatusCode(statusCode)) {
          throw _mapResponseException(request: request, response: response);
        }
        return await onSuccess(response);
      } catch (error, stackTrace) {
        await afterFailure?.call();
        final MyNetworkException exception;
        if (error is MyNetworkException) {
          exception = error;
        } else if (error is DioException) {
          exception = _mapDioException(
            error: error,
            request: request,
            stackTrace: stackTrace,
          );
        } else {
          rethrow;
        }

        final Duration? delay = _retryDelay(
          retryPolicy,
          request,
          attempt,
          exception,
        );
        if (delay == null) throw exception;
        await _wait(delay, request);
      }
    }
  }

  /// The wait before the next try, or `null` when [exception] is final.
  Duration? _retryDelay(
    MyRetryPolicy policy,
    MyNetworkRequest request,
    int attempt,
    MyNetworkException exception,
  ) {
    // Values below 1 are rejected by an assert in MyRetryPolicy; in release
    // builds they behave as 1 (a single try, no retries).
    if (attempt >= policy.maxAttempts) return null;
    if (!policy.allowsMethod(request.method)) return null;
    if (!policy.allowsException(exception)) return null;
    return policy.retryDelay(attempt, exception);
  }

  /// Waits [delay], ending early with a [MyCancelledNetworkException] when the
  /// request is cancelled.
  Future<void> _wait(Duration delay, MyNetworkRequest request) async {
    final CancelToken? token = _resolveCancelToken(request);
    if (token == null) {
      await Future<void>.delayed(delay);
      return;
    }
    final Completer<void> done = Completer<void>();
    final Timer timer = Timer(delay, done.complete);
    unawaited(
      token.whenCancel.then((_) {
        if (!done.isCompleted) done.complete();
      }),
    );
    await done.future;
    timer.cancel();
    if (token.isCancelled) {
      throw MyNetworkException.cancelled(
        message: 'Request cancelled',
        request: request,
      );
    }
  }

  /// Refreshes the token after a 401, sharing one refresh between
  /// requests. Returns `true` when the request should be tried again.
  Future<bool> _refreshAuth({required String? usedToken}) async {
    // Another request already refreshed the token: just try again.
    if (usedToken != null && _refreshing == null) {
      final String? current = await _config.tokenProvider?.getToken();
      if (current != null && current.isNotEmpty && current != usedToken) {
        return true;
      }
    }
    final Future<bool> refresh = _refreshing ??= _config.authRefreshStrategy!
        .refreshToken()
        .whenComplete(() => _refreshing = null);
    return refresh;
  }

  /// The headers for one try, and the token they carry (if the client
  /// added one).
  Future<(Map<String, String>, String?)> _headersFor(
    MyNetworkRequest request,
  ) async {
    final Map<String, String> headers = <String, String>{
      ..._config.defaultHeaders,
      ...request.headers,
    };
    if (!request.requiresAuth ||
        _config.tokenProvider == null ||
        _hasAuthorizationHeader(headers)) {
      return (headers, null);
    }
    final String? token = await _config.tokenProvider!.getToken();
    if (token == null || token.isEmpty) return (headers, null);
    return (
      <String, String>{...headers, 'Authorization': 'Bearer $token'},
      token,
    );
  }

  Duration _timeoutFor(MyNetworkRequest request) =>
      request.timeout ?? _config.defaultTimeout;

  MyNetworkRequest _toNetworkRequest(MyDownloadRequest request) {
    return MyNetworkRequest(
      path: request.path,
      query: request.query,
      headers: request.headers,
      timeout: request.timeout,
      requiresAuth: request.requiresAuth,
      retryPolicy: request.retryPolicy,
      cancelToken: request.cancelToken,
      extra: <String, Object?>{
        ...request.extra,
        _operationExtraKey: _downloadOperation,
      },
      onReceiveProgress: request.onReceiveProgress,
    );
  }

  MyDownloadRequest _toResolvedDownloadRequest({
    required MyDownloadRequest original,
    required MyNetworkRequest preparedRequest,
  }) {
    return original.copyWith(
      path: preparedRequest.path,
      query: preparedRequest.query,
      headers: preparedRequest.headers,
      timeout: preparedRequest.timeout,
      requiresAuth: preparedRequest.requiresAuth,
      retryPolicy: preparedRequest.retryPolicy,
      cancelToken: preparedRequest.cancelToken,
      extra: _removeInternalExtra(preparedRequest.extra),
      onReceiveProgress: preparedRequest.onReceiveProgress,
    );
  }

  MyDownloadResult _toDownloadResult({
    required MyDownloadRequest request,
    required Response<dynamic> response,
    required MyDownloadArtifact artifact,
  }) {
    final Map<String, List<String>> headers = _normalizeHeaders(
      response.headers.map,
    );
    return MyDownloadResult(
      file: artifact.file,
      filePath: artifact.filePath,
      statusCode: response.statusCode ?? 0,
      headers: headers,
      bytesWritten: artifact.bytesWritten,
      contentLength: _contentLengthFromHeaders(headers),
      mimeType: _mimeTypeFromHeaders(headers),
      request: request,
    );
  }

  int? _contentLengthFromHeaders(Map<String, List<String>> headers) {
    final String? rawValue = headers[Headers.contentLengthHeader]?.first;
    final int? parsedValue = rawValue == null ? null : int.tryParse(rawValue);
    if (parsedValue == null || parsedValue < 0) {
      return null;
    }
    return parsedValue;
  }

  String? _mimeTypeFromHeaders(Map<String, List<String>> headers) {
    final String? contentType = headers[Headers.contentTypeHeader]?.first;
    if (contentType == null || contentType.trim().isEmpty) {
      return null;
    }
    return contentType.split(';').first.trim();
  }

  Future<MyNetworkResponse<T>> _decodeResponse<T>({
    required MyNetworkRequest request,
    required Object? rawData,
    required int statusCode,
    required Map<String, List<String>> headers,
    required MyNetworkResponseDecoder<T> decoder,
    bool isFromCache = false,
  }) async {
    try {
      final T data = await decoder(rawData);
      return MyNetworkResponse<T>(
        data: data,
        statusCode: statusCode,
        headers: headers,
        rawData: rawData,
        request: request,
        isFromCache: isFromCache,
      );
    } catch (error, stackTrace) {
      throw MyNetworkException.parsing(
        message: 'Failed to decode response: $error',
        request: request,
        responseBody: rawData,
        headers: headers,
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<MyNetworkRequest> _applyRequestInterceptors(
    MyNetworkRequest request,
  ) async {
    MyNetworkRequest currentRequest = request;
    for (final MyNetworkInterceptor interceptor in _config.interceptors) {
      currentRequest = await interceptor.onRequest(currentRequest);
    }
    return currentRequest;
  }

  Future<MyNetworkResponse<T>> _applyResponseInterceptors<T>(
    MyNetworkResponse<T> response,
  ) async {
    MyNetworkResponse<T> currentResponse = response;
    for (final MyNetworkInterceptor interceptor in _config.interceptors) {
      currentResponse = await interceptor.onResponse<T>(currentResponse);
    }
    return currentResponse;
  }

  Future<void> _notifyErrorInterceptors(MyNetworkException exception) async {
    for (final MyNetworkInterceptor interceptor in _config.interceptors) {
      await interceptor.onError(exception);
    }
  }

  /// Reads the cache entry for a cacheable request, deleting it when it has
  /// expired and may not be used as a fallback.
  Future<_CacheLookup?> _lookUpCache(
    MyNetworkRequest request,
    MyCachePolicy policy,
  ) async {
    final MyCacheStore? store = _config.cacheStore;
    if (store == null ||
        !policy.isEnabled ||
        request.method != MyRequestMethod.get) {
      return null;
    }
    final String key = await _cacheKeyFor(request);
    MyNetworkCacheEntry? entry = await store.read(key);
    if (entry != null && entry.isExpired && !policy.staleIfError) {
      await store.remove(key);
      entry = null;
    }
    return _CacheLookup(store, key, entry);
  }

  /// Decodes a cached entry, deleting it when it no longer decodes.
  Future<MyNetworkResponse<T>?> _decodeCached<T>(
    MyNetworkRequest request,
    _CacheLookup cache,
    MyNetworkResponseDecoder<T> decoder,
  ) async {
    final MyNetworkCacheEntry? entry = cache.entry;
    if (entry == null) return null;
    try {
      return await _decodeResponse<T>(
        request: request,
        rawData: entry.rawData,
        statusCode: entry.statusCode,
        headers: entry.headers,
        decoder: decoder,
        isFromCache: true,
      );
    } on MyParsingNetworkException {
      await cache.store.remove(cache.key);
      return null;
    }
  }

  Future<void> _writeToCache<T>(
    _CacheLookup cache,
    MyNetworkResponse<T> response,
    MyCachePolicy policy,
  ) {
    return cache.store.write(
      cache.key,
      MyNetworkCacheEntry(
        rawData: response.rawData,
        statusCode: response.statusCode,
        headers: response.headers,
        cachedAt: DateTime.now(),
        ttl: policy.ttl,
      ),
    );
  }

  bool _canServeStale(MyNetworkException error) => switch (error) {
    MyConnectionNetworkException() ||
    MyTimeoutNetworkException() ||
    MyServerNetworkException() => true,
    _ => false,
  };

  Future<bool> _hasConnection() async {
    final MyConnectivityProbe? probe = _config.connectivityProbe;
    if (probe == null) {
      return true;
    }
    return probe.hasConnection();
  }

  CancelToken? _resolveCancelToken(MyNetworkRequest request) {
    final Object? rawValue = request.cancelToken?.rawValue;
    if (rawValue is CancelToken) {
      return rawValue;
    }
    return null;
  }

  bool _hasAuthorizationHeader(Map<String, String> headers) {
    return headers.keys.any(
      (String key) => key.toLowerCase() == 'authorization',
    );
  }

  bool _isSuccessStatusCode(int statusCode) {
    return statusCode >= 200 && statusCode < 300;
  }

  MyNetworkException _mapDioException({
    required DioException error,
    required MyNetworkRequest request,
    required StackTrace stackTrace,
  }) {
    final MyNetworkException? nestedException = _mapNestedException(
      error: error,
      request: request,
      stackTrace: stackTrace,
    );
    if (nestedException != null) {
      return nestedException;
    }

    switch (error.type) {
      case DioExceptionType.cancel:
        return MyNetworkException.cancelled(
          message: error.message ?? 'Request cancelled',
          request: request,
          cause: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return MyNetworkException.timeout(
          message: error.message ?? 'Request timed out',
          request: request,
          cause: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.connectionError:
        return MyNetworkException.connection(
          message: error.message ?? 'Unable to reach the network',
          request: request,
          cause: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.badResponse:
        final Response<dynamic>? response = error.response;
        if (response == null) {
          return MyNetworkException.unknown(
            message: error.message ?? 'Unexpected response error',
            request: request,
            cause: error,
            stackTrace: stackTrace,
          );
        }
        return _mapResponseException(request: request, response: response);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return MyNetworkException.unknown(
          message: error.message ?? 'Unexpected network error',
          request: request,
          cause: error,
          stackTrace: stackTrace,
        );
    }
  }

  MyNetworkException? _mapNestedException({
    required DioException error,
    required MyNetworkRequest request,
    required StackTrace stackTrace,
  }) {
    final Object? nestedError = error.error;
    if (nestedError is DioException) {
      return _mapDioException(
        error: nestedError,
        request: request,
        stackTrace: stackTrace,
      );
    }

    if (nestedError is TimeoutException) {
      return MyNetworkException.timeout(
        message: nestedError.message ?? error.message ?? 'Request timed out',
        request: request,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (_downloadDelegate.isStorageError(nestedError)) {
      return MyNetworkException.storage(
        message:
            _downloadDelegate.storageErrorMessage(nestedError) ??
            error.message ??
            'Failed to access local storage',
        request: request,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    return null;
  }

  MyNetworkException _mapResponseException({
    required MyNetworkRequest request,
    required Response<dynamic> response,
  }) {
    final int statusCode = response.statusCode ?? 0;
    final Map<String, List<String>> headers = _normalizeHeaders(
      response.headers.map,
    );
    final String message = _extractMessage(response.data, statusCode);

    if (statusCode == 401) {
      return MyNetworkException.unauthorized(
        message: message,
        request: request,
        responseBody: response.data,
        headers: headers,
      );
    }

    if (statusCode == 403) {
      return MyNetworkException.forbidden(
        message: message,
        request: request,
        responseBody: response.data,
        headers: headers,
      );
    }

    if (statusCode == 404) {
      return MyNetworkException.notFound(
        message: message,
        request: request,
        responseBody: response.data,
        headers: headers,
      );
    }

    if (statusCode == 429) {
      return MyNetworkException.rateLimited(
        message: message,
        request: request,
        responseBody: response.data,
        headers: headers,
      );
    }

    if (statusCode == 400 || statusCode == 422) {
      return MyNetworkException.validation(
        message: message,
        request: request,
        statusCode: statusCode,
        responseBody: response.data,
        headers: headers,
      );
    }

    if (statusCode >= 500) {
      return MyNetworkException.server(
        message: message,
        request: request,
        statusCode: statusCode,
        responseBody: response.data,
        headers: headers,
      );
    }

    return MyNetworkException.unknown(
      message: message,
      request: request,
      statusCode: statusCode,
      responseBody: response.data,
      headers: headers,
    );
  }

  Map<String, List<String>> _normalizeHeaders(
    Map<String, List<String>> headers,
  ) {
    return Map<String, List<String>>.unmodifiable(
      headers.map(
        (String key, List<String> value) => MapEntry<String, List<String>>(
          key,
          List<String>.unmodifiable(value),
        ),
      ),
    );
  }

  String _extractMessage(Object? payload, int statusCode) {
    if (payload is Map<Object?, Object?>) {
      final Object? message =
          payload['message'] ??
          payload['error'] ??
          payload['detail'] ??
          payload['title'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }

    if (payload is String && payload.trim().isNotEmpty) {
      return payload;
    }

    return 'Request failed with status $statusCode';
  }

  Map<String, Object?> _removeInternalExtra(Map<String, Object?> extra) {
    final Map<String, Object?> sanitized = <String, Object?>{...extra}
      ..remove(_operationExtraKey);
    return Map<String, Object?>.unmodifiable(sanitized);
  }

  /// The cache key: the method, the full URL with every query parameter
  /// (from [MyNetworkRequest.path] and [MyNetworkRequest.query]) in sorted
  /// order, and the cache scope.
  Future<String> _cacheKeyFor(MyNetworkRequest request) async {
    final String key = '${request.method.value}:${_composeUri(request)}';
    final String? scope = await _config.cacheScope?.call();
    // Length-prefixed so a scope can't be crafted to collide with another.
    return scope == null ? key : '${scope.length}:$scope|$key';
  }

  Uri _composeUri(MyNetworkRequest request) {
    final Uri pathUri = Uri.parse(request.path);
    final Uri base;
    if (pathUri.isAbsolute) {
      base = pathUri;
    } else {
      final String baseUrl = _dio.options.baseUrl.replaceFirst(
        RegExp(r'/$'),
        '',
      );
      final String path = pathUri.path.startsWith('/')
          ? pathUri.path
          : '/${pathUri.path}';
      base = baseUrl.isEmpty ? Uri(path: path) : Uri.parse('$baseUrl$path');
    }

    final Map<String, List<String>> query = <String, List<String>>{
      for (final MapEntry<String, List<String>> entry
          in pathUri.queryParametersAll.entries)
        entry.key: <String>[...entry.value],
    };
    request.query.forEach((String key, dynamic value) {
      if (value == null) return;
      final Iterable<Object?> values = value is Iterable
          ? value.cast<Object?>()
          : <Object?>[value];
      (query[key] ??= <String>[]).addAll(values.map((Object? v) => '$v'));
    });
    final List<String> keys = query.keys.toList()..sort();
    return base.replace(
      queryParameters: query.isEmpty
          ? null
          : <String, List<String>>{for (final String k in keys) k: query[k]!},
    );
  }
}

bool _acceptAnyStatus(int? _) => true;

/// A cache store, the key for one request, and the entry found under it.
final class _CacheLookup {
  _CacheLookup(this.store, this.key, this.entry);

  final MyCacheStore store;
  final String key;
  final MyNetworkCacheEntry? entry;
}
