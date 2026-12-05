import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

void main() {
  test('RequestMethod values and idempotency', () {
    expect(RequestMethod.values.map((m) => m.value), <String>[
      'GET',
      'POST',
      'PUT',
      'PATCH',
      'DELETE',
      'HEAD',
    ]);
    expect(RequestMethod.values.where((m) => !m.isIdempotent), <RequestMethod>[
      RequestMethod.post,
      RequestMethod.patch,
    ]);
  });

  test('NetworkRequest.copyWith keeps values unless overridden', () {
    final DioCancelToken token = DioCancelToken();
    void progress(int a, int b) {}
    const NetworkRequest original = NetworkRequest(path: '/a', body: 'x');
    final NetworkRequest copy = original.copyWith(
      path: '/b',
      method: RequestMethod.patch,
      query: <String, dynamic>{'q': 1},
      headers: <String, String>{'h': 'v'},
      contentType: 'text/plain',
      timeout: const Duration(seconds: 2),
      requiresAuth: true,
      retryPolicy: RetryPolicy.none,
      cachePolicy: const CachePolicy.memory(),
      cancelToken: token,
      extra: <String, Object?>{'e': 1},
      onSendProgress: progress,
      onReceiveProgress: progress,
    );

    expect(copy.path, '/b');
    expect(copy.method, RequestMethod.patch);
    expect(copy.query, <String, dynamic>{'q': 1});
    expect(copy.headers, <String, String>{'h': 'v'});
    expect(copy.body, 'x');
    expect(copy.contentType, 'text/plain');
    expect(copy.timeout, const Duration(seconds: 2));
    expect(copy.requiresAuth, isTrue);
    expect(copy.retryPolicy, RetryPolicy.none);
    expect(copy.cachePolicy?.mode, CacheMode.memory);
    expect(copy.cancelToken, same(token));
    expect(copy.extra, <String, Object?>{'e': 1});
    expect(copy.onSendProgress, same(progress));
    expect(copy.onReceiveProgress, same(progress));
    expect(original.copyWith(body: null).body, isNull);
    expect(original.copyWith().body, 'x');
  });

  test('NetworkConfig.copyWith keeps values unless overridden', () {
    final FakeTokens tokens = FakeTokens();
    final FakeRefresh refresh = FakeRefresh(tokens);
    final FakeProbe probe = FakeProbe(true);
    final MemoryCacheStore store = MemoryCacheStore();
    String? scope() => 'u';
    final List<NetworkInterceptor> interceptors = <NetworkInterceptor>[
      RecordingInterceptor('a', <String>[]),
    ];
    const NetworkConfig base = NetworkConfig();

    final NetworkConfig copy = base.copyWith(
      baseUrl: 'https://x.test',
      defaultHeaders: <String, String>{'a': 'b'},
      defaultTimeout: const Duration(seconds: 1),
      loggerConfig: const NetworkLoggerConfig(level: LogLevel.basic),
      connectivityProbe: probe,
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
      cacheStore: store,
      cacheScope: scope,
      defaultCachePolicy: const CachePolicy.disk(),
      defaultRetryPolicy: RetryPolicy.none,
      interceptors: interceptors,
    );

    expect(copy.baseUrl, 'https://x.test');
    expect(copy.defaultHeaders, <String, String>{'a': 'b'});
    expect(copy.defaultTimeout, const Duration(seconds: 1));
    expect(copy.loggerConfig.level, LogLevel.basic);
    expect(copy.connectivityProbe, same(probe));
    expect(copy.tokenProvider, same(tokens));
    expect(copy.authRefreshStrategy, same(refresh));
    expect(copy.cacheStore, same(store));
    expect(copy.cacheScope, same(scope));
    expect(copy.defaultCachePolicy.mode, CacheMode.disk);
    expect(copy.defaultRetryPolicy, RetryPolicy.none);
    expect(copy.interceptors, same(interceptors));

    final NetworkConfig same_ = copy.copyWith();
    expect(same_.baseUrl, 'https://x.test');
    expect(same_.cacheStore, same(store));
    expect(base.defaultRetryPolicy, RetryPolicy.standard);
  });

  test('DioNetworkClient builds its own Dio from the config', () {
    final DioNetworkClient client = DioNetworkClient(
      config: const NetworkConfig(
        baseUrl: 'https://x.test',
        defaultTimeout: Duration(seconds: 7),
        defaultHeaders: <String, String>{'X-App': 'nexa'},
      ),
    );

    expect(client.dio.options.baseUrl, 'https://x.test');
    expect(client.dio.options.connectTimeout, const Duration(seconds: 7));
    expect(client.dio.options.headers['X-App'], 'nexa');
    expect(client.dio.options.validateStatus(500), isTrue);
  });

  test('an explicit Authorization header is not replaced', () async {
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({}),
      tokenProvider: FakeTokens(),
    );

    await client.send(
      const NetworkRequest(
        path: '/x',
        requiresAuth: true,
        headers: <String, String>{'authorization': 'Basic abc'},
      ),
      decoder: asMap,
    );

    expect(adapter.requests.single.headers['authorization'], 'Basic abc');
  });

  test('no Authorization header without a token', () async {
    final FakeTokens tokens = FakeTokens(null);
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({}),
      tokenProvider: tokens,
    );

    await client.send(
      const NetworkRequest(path: '/x', requiresAuth: true),
      decoder: asMap,
    );
    tokens.token = '';
    await client.send(
      const NetworkRequest(path: '/x', requiresAuth: true),
      decoder: asMap,
    );
    await client.send(const NetworkRequest(path: '/x'), decoder: asMap);

    for (final request in adapter.requests) {
      expect(request.headers.containsKey('Authorization'), isFalse);
    }
  });

  test('a 401 on a request without requiresAuth is not refreshed', () async {
    final FakeTokens tokens = FakeTokens();
    final FakeRefresh refresh = FakeRefresh(tokens);
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({}, status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
    );

    await expectLater(
      client.send(const NetworkRequest(path: '/x'), decoder: asMap),
      throwsA(isA<UnauthorizedNetworkException>()),
    );
    expect(refresh.calls, 0);
    expect(adapter.requests, hasLength(1));
  });

  test('a failed refresh reports the 401', () async {
    final FakeTokens tokens = FakeTokens();
    final FakeRefresh refresh = FakeRefresh(tokens, succeeds: false);
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({}, status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
    );

    await expectLater(
      client.send(
        const NetworkRequest(path: '/x', requiresAuth: true),
        decoder: asMap,
      ),
      throwsA(isA<UnauthorizedNetworkException>()),
    );
    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(1));
  });

  test('request options reach the transport', () async {
    final (:client, :adapter) = makeClient((_, _) => jsonBody({}));

    await client.send(
      const NetworkRequest(
        path: '/x',
        method: RequestMethod.put,
        body: <String, Object?>{'a': 1},
        contentType: 'application/json',
        timeout: Duration(seconds: 3),
      ),
      decoder: asMap,
    );

    final sent = adapter.requests.single;
    expect(sent.method, 'PUT');
    expect(sent.data, <String, Object?>{'a': 1});
    expect(sent.contentType, 'application/json');
    expect(sent.receiveTimeout, const Duration(seconds: 3));
  });
}
