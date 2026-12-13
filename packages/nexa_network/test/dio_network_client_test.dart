import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

void main() {
  test('send decodes a JSON response', () async {
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({'id': 7, 'name': 'nexa'}),
    );

    final response = await client.send(
      const MyNetworkRequest(path: '/users/7'),
      decoder: asMap,
    );

    expect(response.statusCode, 200);
    expect(response.data, {'id': 7, 'name': 'nexa'});
    expect(response.isFromCache, isFalse);
    expect(adapter.requests.single.uri.toString(), 'https://api.test/users/7');
  });

  test('a 404 maps to MyNotFoundNetworkException', () async {
    final (:client, adapter: _) = makeClient(
      (_, _) => jsonBody({'error': 'missing'}, status: 404),
    );

    await expectLater(
      client.send(const MyNetworkRequest(path: '/nope'), decoder: asMap),
      throwsA(isA<MyNotFoundNetworkException>()),
    );
  });

  test('requests that require auth carry the bearer token', () async {
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({'ok': true}),
      tokenProvider: FakeTokens(),
    );

    await client.send(
      const MyNetworkRequest(path: '/me', requiresAuth: true),
      decoder: asMap,
    );

    expect(adapter.requests.single.headers['Authorization'], 'Bearer old');
  });

  test(
    'a 401 refreshes the token and retries once with the new token',
    () async {
      final tokens = FakeTokens();
      final refresh = FakeRefresh(tokens);
      final (:client, :adapter) = makeClient(
        (options, _) => options.headers['Authorization'] == 'Bearer new'
            ? jsonBody({'ok': true})
            : jsonBody({'error': 'expired'}, status: 401),
        tokenProvider: tokens,
        authRefreshStrategy: refresh,
      );

      final response = await client.send(
        const MyNetworkRequest(path: '/me', requiresAuth: true),
        decoder: asMap,
      );

      expect(refresh.calls, 1);
      expect(adapter.requests, hasLength(2));
      expect(response.data, {'ok': true});
    },
  );

  test('refresh-and-retry also works when retries are disabled', () async {
    final tokens = FakeTokens();
    final refresh = FakeRefresh(tokens);
    final (:client, :adapter) = makeClient(
      (options, _) => options.headers['Authorization'] == 'Bearer new'
          ? jsonBody({'ok': true})
          : jsonBody({'error': 'expired'}, status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
    );

    final response = await client.send(
      const MyNetworkRequest(
        path: '/orders',
        method: MyRequestMethod.post,
        requiresAuth: true,
        retryPolicy: MyRetryPolicy.none,
      ),
      decoder: asMap,
    );

    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(2));
    expect(response.data, {'ok': true});
  });
  test('a 401 after the refresh is reported, not retried again', () async {
    final tokens = FakeTokens();
    final refresh = FakeRefresh(tokens);
    final (:client, :adapter) = makeClient(
      (options, _) => jsonBody({'error': 'expired'}, status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
    );

    await expectLater(
      client.send(
        const MyNetworkRequest(
          path: '/orders',
          requiresAuth: true,
          retryPolicy: MyRetryPolicy.none,
        ),
        decoder: asMap,
      ),
      throwsA(isA<MyUnauthorizedNetworkException>()),
    );
    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(2));
  });
  group('cache', () {
    test('a cached GET is served without a second request', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({'n': 1}),
        cacheStore: MyMemoryCacheStore(),
      );

      await client.send(const MyNetworkRequest(path: '/feed'), decoder: asMap);
      final second = await client.send(
        const MyNetworkRequest(path: '/feed'),
        decoder: asMap,
      );

      expect(second.isFromCache, isTrue);
      expect(adapter.requests, hasLength(1));
    });

    test('cacheScope keeps users apart', () async {
      var user = 'alice';
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({'user': user}),
        cacheStore: MyMemoryCacheStore(),
        cacheScope: () => user,
      );

      await client.send(const MyNetworkRequest(path: '/me'), decoder: asMap);
      user = 'bob';
      final bob = await client.send(
        const MyNetworkRequest(path: '/me'),
        decoder: asMap,
      );
      user = 'alice';
      final alice = await client.send(
        const MyNetworkRequest(path: '/me'),
        decoder: asMap,
      );

      expect(bob.isFromCache, isFalse);
      expect(bob.data, {'user': 'bob'});
      expect(alice.isFromCache, isTrue);
      expect(alice.data, {'user': 'alice'});
      expect(adapter.requests, hasLength(2));
    });

    test('clearCache forgets every cached response', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({'n': 1}),
        cacheStore: MyMemoryCacheStore(),
      );

      await client.send(const MyNetworkRequest(path: '/feed'), decoder: asMap);
      await client.clearCache();
      final after = await client.send(
        const MyNetworkRequest(path: '/feed'),
        decoder: asMap,
      );

      expect(after.isFromCache, isFalse);
      expect(adapter.requests, hasLength(2));
    });
  });
}
