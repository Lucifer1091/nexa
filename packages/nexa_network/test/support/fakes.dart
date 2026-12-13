import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';

/// Base URL used by every fake client.
const String kBaseUrl = 'https://api.test';

/// Retries up to three times without any real delay.
const MyRetryPolicy fastRetry = MyRetryPolicy(
  maxAttempts: 3,
  baseDelay: Duration.zero,
  maxDelay: Duration.zero,
  useJitter: false,
);

/// Builds a canned response (or throws) for a request.
typedef FakeHandler = FutureOr<ResponseBody> Function(
  RequestOptions options,
  int callIndex,
);

/// Serves canned responses and records every request it receives.
final class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this._handler);

  final FakeHandler _handler;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _handler(options, requests.length - 1);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON response body.
ResponseBody jsonBody(
  Object? body, {
  int status = 200,
  Map<String, List<String>> headers = const <String, List<String>>{},
}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    ...headers,
  },
);

/// A plain-text response body.
ResponseBody textBody(String body, {int status = 200}) =>
    ResponseBody.fromString(
      body,
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['text/plain'],
      },
    );

/// A binary response body with a content length.
ResponseBody bytesBody(
  List<int> bytes, {
  int status = 200,
  Map<String, List<String>> headers = const <String, List<String>>{},
}) => ResponseBody.fromBytes(
  bytes,
  status,
  headers: <String, List<String>>{
    Headers.contentLengthHeader: <String>['${bytes.length}'],
    Headers.contentTypeHeader: <String>['application/octet-stream'],
    ...headers,
  },
);

final class FakeTokens implements MyTokenProvider {
  FakeTokens([this.token = 'old']);

  String? token;

  @override
  Future<String?> getToken() async => token;
}

final class FakeRefresh implements MyAuthRefreshStrategy {
  FakeRefresh(this._tokens, {this.succeeds = true});

  final FakeTokens _tokens;
  final bool succeeds;
  int calls = 0;

  @override
  Future<bool> refreshToken() async {
    calls += 1;
    if (succeeds) {
      _tokens.token = 'new';
    }
    return succeeds;
  }
}

final class FakeProbe implements MyConnectivityProbe {
  FakeProbe(this.online);

  bool online;
  int calls = 0;

  @override
  Future<bool> hasConnection() async {
    calls += 1;
    return online;
  }
}

/// Records every call to an interceptor hook in a shared [log].
final class RecordingInterceptor extends MyNetworkInterceptor {
  RecordingInterceptor(
    this.name,
    this.log, {
    this.onRequestHook,
    this.onResponseHook,
  });

  final String name;
  final List<String> log;
  final MyNetworkRequest Function(MyNetworkRequest request)? onRequestHook;
  final MyNetworkResponse<dynamic> Function(
    MyNetworkResponse<dynamic> response,
  )?
  onResponseHook;
  final List<MyNetworkException> errors = <MyNetworkException>[];

  @override
  Future<MyNetworkRequest> onRequest(MyNetworkRequest request) async {
    log.add('$name.request');
    return onRequestHook?.call(request) ?? request;
  }

  @override
  Future<MyNetworkResponse<T>> onResponse<T>(
    MyNetworkResponse<T> response,
  ) async {
    log.add('$name.response');
    final MyNetworkResponse<dynamic>? hooked = onResponseHook?.call(response);
    return hooked == null ? response : hooked as MyNetworkResponse<T>;
  }

  @override
  Future<void> onError(MyNetworkException exception) async {
    log.add('$name.error');
    errors.add(exception);
  }
}

/// Memory cache store that records writes and removals, and can age entries.
final class RecordingCacheStore implements MyCacheStore {
  RecordingCacheStore({this.ageOnWrite = Duration.zero});

  /// Moves `cachedAt` back by this much on write, to simulate old entries.
  Duration ageOnWrite;
  final MyMemoryCacheStore _inner = MyMemoryCacheStore();
  final List<String> writes = <String>[];
  final List<String> removals = <String>[];

  @override
  Future<void> clear() => _inner.clear();

  @override
  Future<MyNetworkCacheEntry?> read(String key) => _inner.read(key);

  @override
  Future<void> remove(String key) async {
    // Yield first so a caller that does not await sees no removal yet.
    await Future<void>.delayed(Duration.zero);
    removals.add(key);
    await _inner.remove(key);
  }

  @override
  Future<void> write(String key, MyNetworkCacheEntry entry) async {
    writes.add(key);
    await _inner.write(
      key,
      MyNetworkCacheEntry(
        rawData: entry.rawData,
        statusCode: entry.statusCode,
        headers: entry.headers,
        cachedAt: entry.cachedAt.subtract(ageOnWrite),
        ttl: entry.ttl,
      ),
    );
  }

  /// Replaces the stored raw data of [key].
  Future<void> corrupt(String key, Object? rawData) async {
    final MyNetworkCacheEntry entry = (await _inner.read(key))!;
    await _inner.write(
      key,
      MyNetworkCacheEntry(
        rawData: rawData,
        statusCode: entry.statusCode,
        headers: entry.headers,
        cachedAt: entry.cachedAt,
        ttl: entry.ttl,
      ),
    );
  }
}

/// A [MyDioNetworkClient] wired to a [FakeAdapter].
typedef FakeClient = ({MyDioNetworkClient client, FakeAdapter adapter});

FakeClient makeClient(
  FakeHandler handler, {
  MyTokenProvider? tokenProvider,
  MyAuthRefreshStrategy? authRefreshStrategy,
  MyCacheStore? cacheStore,
  MyCacheScope? cacheScope,
  MyCachePolicy? defaultCachePolicy,
  MyRetryPolicy retryPolicy = fastRetry,
  List<MyNetworkInterceptor> interceptors = const <MyNetworkInterceptor>[],
  MyConnectivityProbe? connectivityProbe,
  MyNetworkLoggerConfig loggerConfig = const MyNetworkLoggerConfig(),
  Map<String, String> defaultHeaders = const <String, String>{},
  MyDioDownloadDelegate? downloadDelegate,
}) {
  final FakeAdapter adapter = FakeAdapter(handler);
  final Dio dio = Dio(
    BaseOptions(baseUrl: kBaseUrl, validateStatus: (_) => true),
  )..httpClientAdapter = adapter;
  final MyDioNetworkClient client = MyDioNetworkClient(
    config: MyNetworkConfig(
      baseUrl: kBaseUrl,
      defaultHeaders: defaultHeaders,
      tokenProvider: tokenProvider,
      authRefreshStrategy: authRefreshStrategy,
      cacheStore: cacheStore,
      cacheScope: cacheScope,
      defaultCachePolicy:
          defaultCachePolicy ??
          (cacheStore == null
              ? MyCachePolicy.none
              : const MyCachePolicy(ttl: Duration(minutes: 5))),
      defaultRetryPolicy: retryPolicy,
      interceptors: interceptors,
      connectivityProbe: connectivityProbe,
      loggerConfig: loggerConfig,
    ),
    dio: dio,
    downloadDelegate: downloadDelegate,
  );
  return (client: client, adapter: adapter);
}

/// Decodes a JSON object payload.
Map<String, Object?> asMap(Object? raw) => raw! as Map<String, Object?>;
