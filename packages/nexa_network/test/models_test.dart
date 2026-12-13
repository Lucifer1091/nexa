import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

void main() {
  test('MyRequestMethod values and idempotency', () {
    expect(MyRequestMethod.values.map((m) => m.value), <String>[
      'GET',
      'POST',
      'PUT',
      'PATCH',
      'DELETE',
      'HEAD',
    ]);
    expect(
      MyRequestMethod.values.where((m) => !m.isIdempotent),
      <MyRequestMethod>[MyRequestMethod.post, MyRequestMethod.patch],
    );
  });

  test('MyNetworkRequest.copyWith keeps values unless overridden', () {
    final MyDioCancelToken token = MyDioCancelToken();
    void progress(int a, int b) {}
    const MyNetworkRequest original = MyNetworkRequest(path: '/a', body: 'x');
    final MyNetworkRequest copy = original.copyWith(
      path: '/b',
      method: MyRequestMethod.patch,
      query: <String, dynamic>{'q': 1},
      headers: <String, String>{'h': 'v'},
      contentType: 'text/plain',
      timeout: const Duration(seconds: 2),
      requiresAuth: true,
      retryPolicy: MyRetryPolicy.none,
      cachePolicy: const MyCachePolicy(ttl: Duration(minutes: 5)),
      cancelToken: token,
      extra: <String, Object?>{'e': 1},
      onSendProgress: progress,
      onReceiveProgress: progress,
    );

    expect(copy.path, '/b');
    expect(copy.method, MyRequestMethod.patch);
    expect(copy.query, <String, dynamic>{'q': 1});
    expect(copy.headers, <String, String>{'h': 'v'});
    expect(copy.body, 'x');
    expect(copy.contentType, 'text/plain');
    expect(copy.timeout, const Duration(seconds: 2));
    expect(copy.requiresAuth, isTrue);
    expect(copy.retryPolicy, MyRetryPolicy.none);
    expect(copy.cachePolicy?.ttl, const Duration(minutes: 5));
    expect(copy.cancelToken, same(token));
    expect(copy.extra, <String, Object?>{'e': 1});
    expect(copy.onSendProgress, same(progress));
    expect(copy.onReceiveProgress, same(progress));
    expect(original.copyWith(body: null).body, isNull);
    expect(original.copyWith().body, 'x');
  });

  test('MyNetworkConfig.copyWith keeps values unless overridden', () {
    final FakeTokens tokens = FakeTokens();
    final FakeRefresh refresh = FakeRefresh(tokens);
    final FakeProbe probe = FakeProbe(true);
    final MyMemoryCacheStore store = MyMemoryCacheStore();
    String? scope() => 'u';
    final List<MyNetworkInterceptor> interceptors = <MyNetworkInterceptor>[
      RecordingInterceptor('a', <String>[]),
    ];
    const MyNetworkConfig base = MyNetworkConfig();

    final MyNetworkConfig copy = base.copyWith(
      baseUrl: 'https://x.test',
      defaultHeaders: <String, String>{'a': 'b'},
      defaultTimeout: const Duration(seconds: 1),
      loggerConfig: const MyNetworkLoggerConfig(level: MyNetworkLogLevel.basic),
      connectivityProbe: probe,
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
      cacheStore: store,
      cacheScope: scope,
      defaultCachePolicy: const MyCachePolicy(ttl: Duration(minutes: 5)),
      defaultRetryPolicy: MyRetryPolicy.none,
      interceptors: interceptors,
    );

    expect(copy.baseUrl, 'https://x.test');
    expect(copy.defaultHeaders, <String, String>{'a': 'b'});
    expect(copy.defaultTimeout, const Duration(seconds: 1));
    expect(copy.loggerConfig.level, MyNetworkLogLevel.basic);
    expect(copy.connectivityProbe, same(probe));
    expect(copy.tokenProvider, same(tokens));
    expect(copy.authRefreshStrategy, same(refresh));
    expect(copy.cacheStore, same(store));
    expect(copy.cacheScope, same(scope));
    expect(copy.defaultCachePolicy.ttl, const Duration(minutes: 5));
    expect(copy.defaultRetryPolicy, MyRetryPolicy.none);
    expect(copy.interceptors, same(interceptors));

    final MyNetworkConfig same_ = copy.copyWith();
    expect(same_.baseUrl, 'https://x.test');
    expect(same_.cacheStore, same(store));
    expect(base.defaultRetryPolicy, MyRetryPolicy.standard);
  });

  test('MyDioNetworkClient builds its own Dio from the config', () {
    final MyDioNetworkClient client = MyDioNetworkClient(
      config: const MyNetworkConfig(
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
      const MyNetworkRequest(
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
      const MyNetworkRequest(path: '/x', requiresAuth: true),
      decoder: asMap,
    );
    tokens.token = '';
    await client.send(
      const MyNetworkRequest(path: '/x', requiresAuth: true),
      decoder: asMap,
    );
    await client.send(const MyNetworkRequest(path: '/x'), decoder: asMap);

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
      client.send(const MyNetworkRequest(path: '/x'), decoder: asMap),
      throwsA(isA<MyUnauthorizedNetworkException>()),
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
        const MyNetworkRequest(path: '/x', requiresAuth: true),
        decoder: asMap,
      ),
      throwsA(isA<MyUnauthorizedNetworkException>()),
    );
    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(1));
  });

  test('request options reach the transport', () async {
    final (:client, :adapter) = makeClient((_, _) => jsonBody({}));

    await client.send(
      const MyNetworkRequest(
        path: '/x',
        method: MyRequestMethod.put,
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
