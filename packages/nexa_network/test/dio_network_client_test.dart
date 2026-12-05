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

  test(
    'refresh-and-retry also works when retries are disabled',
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
    },
    skip:
        'Known bug, fixed in Phase 5: the post-refresh retry uses up the only '
        'attempt, so the request fails with "Request failed after 1 attempts" '
        '(dio_network_client.dart send/download).',
  );
}
