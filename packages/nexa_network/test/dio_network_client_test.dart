import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

/// Serves canned responses and records every request it receives.
final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

final class _Tokens implements TokenProvider {
  String token = 'old';

  @override
  Future<String?> getToken() async => token;
}

final class _Refresh implements AuthRefreshStrategy {
  _Refresh(this._tokens);

  final _Tokens _tokens;
  int calls = 0;

  @override
  Future<bool> refreshToken() async {
    calls += 1;
    _tokens.token = 'new';
    return true;
  }
}

({DioNetworkClient client, _FakeAdapter adapter}) _client(
  ResponseBody Function(RequestOptions options) handler, {
  TokenProvider? tokenProvider,
  AuthRefreshStrategy? authRefreshStrategy,
  CacheStore? cacheStore,
  CacheScope? cacheScope,
}) {
  final adapter = _FakeAdapter(handler);
  final dio = Dio(
    BaseOptions(baseUrl: 'https://api.test', validateStatus: (_) => true),
  )..httpClientAdapter = adapter;
  final client = DioNetworkClient(
    config: NetworkConfig(
      baseUrl: 'https://api.test',
      tokenProvider: tokenProvider,
      authRefreshStrategy: authRefreshStrategy,
      cacheStore: cacheStore,
      cacheScope: cacheScope,
      defaultCachePolicy: cacheStore == null
          ? CachePolicy.none
          : const CachePolicy.memory(),
    ),
    dio: dio,
  );
  return (client: client, adapter: adapter);
}

Map<String, Object?> _asMap(Object? raw) => raw! as Map<String, Object?>;

void main() {
  test('send decodes a JSON response', () async {
    final (:client, :adapter) = _client(
      (_) => _json({'id': 7, 'name': 'nexa'}),
    );

    final response = await client.send(
      const NetworkRequest(path: '/users/7'),
      decoder: _asMap,
    );

    expect(response.statusCode, 200);
    expect(response.data, {'id': 7, 'name': 'nexa'});
    expect(response.isFromCache, isFalse);
    expect(adapter.requests.single.uri.toString(), 'https://api.test/users/7');
  });

  test('a 404 maps to NotFoundNetworkException', () async {
    final (:client, adapter: _) = _client(
      (_) => _json({'error': 'missing'}, status: 404),
    );

    await expectLater(
      client.send(const NetworkRequest(path: '/nope'), decoder: _asMap),
      throwsA(isA<NotFoundNetworkException>()),
    );
  });

  test('requests that require auth carry the bearer token', () async {
    final (:client, :adapter) = _client(
      (_) => _json({'ok': true}),
      tokenProvider: _Tokens(),
    );

    await client.send(
      const NetworkRequest(path: '/me', requiresAuth: true),
      decoder: _asMap,
    );

    expect(adapter.requests.single.headers['Authorization'], 'Bearer old');
  });

  test(
    'a 401 refreshes the token and retries once with the new token',
    () async {
      final tokens = _Tokens();
      final refresh = _Refresh(tokens);
      final (:client, :adapter) = _client(
        (options) => options.headers['Authorization'] == 'Bearer new'
            ? _json({'ok': true})
            : _json({'error': 'expired'}, status: 401),
        tokenProvider: tokens,
        authRefreshStrategy: refresh,
      );

      final response = await client.send(
        const NetworkRequest(path: '/me', requiresAuth: true),
        decoder: _asMap,
      );

      expect(refresh.calls, 1);
      expect(adapter.requests, hasLength(2));
      expect(response.data, {'ok': true});
    },
  );

  test('refresh-and-retry also works when retries are disabled', () async {
    final tokens = _Tokens();
    final refresh = _Refresh(tokens);
    final (:client, :adapter) = _client(
      (options) => options.headers['Authorization'] == 'Bearer new'
          ? _json({'ok': true})
          : _json({'error': 'expired'}, status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
    );

    final response = await client.send(
      const NetworkRequest(
        path: '/orders',
        method: RequestMethod.post,
        requiresAuth: true,
        retryPolicy: RetryPolicy.none,
      ),
      decoder: _asMap,
    );

    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(2));
    expect(response.data, {'ok': true});
  });
  test('a 401 after the refresh is reported, not retried again', () async {
    final tokens = _Tokens();
    final refresh = _Refresh(tokens);
    final (:client, :adapter) = _client(
      (options) => _json({'error': 'expired'}, status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
    );

    await expectLater(
      client.send(
        const NetworkRequest(
          path: '/orders',
          requiresAuth: true,
          retryPolicy: RetryPolicy.none,
        ),
        decoder: _asMap,
      ),
      throwsA(isA<UnauthorizedNetworkException>()),
    );
    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(2));
  });
  group('cache', () {
    test('a cached GET is served without a second request', () async {
      final (:client, :adapter) = _client(
        (_) => _json({'n': 1}),
        cacheStore: MemoryCacheStore(),
      );

      await client.send(const NetworkRequest(path: '/feed'), decoder: _asMap);
      final second = await client.send(
        const NetworkRequest(path: '/feed'),
        decoder: _asMap,
      );

      expect(second.isFromCache, isTrue);
      expect(adapter.requests, hasLength(1));
    });

    test('cacheScope keeps users apart', () async {
      var user = 'alice';
      final (:client, :adapter) = _client(
        (_) => _json({'user': user}),
        cacheStore: MemoryCacheStore(),
        cacheScope: () => user,
      );

      await client.send(const NetworkRequest(path: '/me'), decoder: _asMap);
      user = 'bob';
      final bob = await client.send(
        const NetworkRequest(path: '/me'),
        decoder: _asMap,
      );
      user = 'alice';
      final alice = await client.send(
        const NetworkRequest(path: '/me'),
        decoder: _asMap,
      );

      expect(bob.isFromCache, isFalse);
      expect(bob.data, {'user': 'bob'});
      expect(alice.isFromCache, isTrue);
      expect(alice.data, {'user': 'alice'});
      expect(adapter.requests, hasLength(2));
    });

    test('clearCache forgets every cached response', () async {
      final (:client, :adapter) = _client(
        (_) => _json({'n': 1}),
        cacheStore: MemoryCacheStore(),
      );

      await client.send(const NetworkRequest(path: '/feed'), decoder: _asMap);
      await client.clearCache();
      final after = await client.send(
        const NetworkRequest(path: '/feed'),
        decoder: _asMap,
      );

      expect(after.isFromCache, isFalse);
      expect(adapter.requests, hasLength(2));
    });
  });
}
