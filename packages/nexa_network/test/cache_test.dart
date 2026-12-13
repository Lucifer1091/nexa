import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

const MyNetworkRequest _feed = MyNetworkRequest(path: '/feed');

void main() {
  group('MyCachePolicy', () {
    test('is enabled only with a positive ttl', () {
      expect(MyCachePolicy.none.isEnabled, isFalse);
      expect(const MyCachePolicy(ttl: Duration(minutes: 1)).isEnabled, isTrue);
      expect(const MyCachePolicy(staleIfError: true).isEnabled, isFalse);
    });

    test('copyWith overrides only the given values', () {
      final MyCachePolicy policy = const MyCachePolicy(
        ttl: Duration(minutes: 1),
      ).copyWith(ttl: const Duration(seconds: 3), staleIfError: true);
      expect(policy.ttl, const Duration(seconds: 3));
      expect(policy.staleIfError, isTrue);
      final MyCachePolicy same = policy.copyWith();
      expect(same.ttl, const Duration(seconds: 3));
      expect(same.staleIfError, isTrue);
    });
  });

  group('MyMemoryCacheStore', () {
    MyNetworkCacheEntry entry({Duration age = Duration.zero}) =>
        MyNetworkCacheEntry(
          rawData: 'x',
          statusCode: 200,
          headers: const <String, List<String>>{},
          cachedAt: DateTime.now().subtract(age),
          ttl: const Duration(minutes: 1),
        );

    test('reads, removes and clears entries', () async {
      final MyMemoryCacheStore store = MyMemoryCacheStore();
      expect(await store.read('a'), isNull);
      await store.write('a', entry());
      await store.write('b', entry());
      expect((await store.read('a'))!.rawData, 'x');
      await store.remove('a');
      expect(await store.read('a'), isNull);
      await store.clear();
      expect(await store.read('b'), isNull);
    });

    test('entries know whether they are expired', () {
      expect(entry().isExpired, isFalse);
      expect(entry(age: const Duration(minutes: 2)).isExpired, isTrue);
    });

    test(
      'keeps expired entries so the client can apply staleIfError',
      () async {
        final MyMemoryCacheStore store = MyMemoryCacheStore();
        await store.write('a', entry(age: const Duration(minutes: 2)));
        expect(await store.read('a'), isNotNull);
      },
    );
  });

  group('MyDioNetworkClient cache', () {
    test('an expired entry is evicted and refetched', () async {
      final RecordingCacheStore store = RecordingCacheStore(
        ageOnWrite: const Duration(hours: 1),
      );
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
      );

      await client.send(_feed, decoder: asMap);
      final MyNetworkResponse<Map<String, Object?>> second = await client.send(
        _feed,
        decoder: asMap,
      );

      expect(second.isFromCache, isFalse);
      expect(second.data, {'n': 1});
      expect(adapter.requests, hasLength(2));
      expect(store.removals, <String>[store.writes.first]);
      expect(store.writes.first, startsWith('GET:https://api.test/feed'));
    });

    test('a fresh entry within its ttl is served from cache', () async {
      final RecordingCacheStore store = RecordingCacheStore(
        ageOnWrite: const Duration(minutes: 4),
      );
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
        defaultCachePolicy: const MyCachePolicy(ttl: Duration(minutes: 5)),
      );

      await client.send(_feed, decoder: asMap);
      final MyNetworkResponse<Map<String, Object?>> second = await client.send(
        _feed,
        decoder: asMap,
      );

      expect(second.isFromCache, isTrue);
      expect(second.data, {'n': 0});
      expect(second.statusCode, 200);
      expect(second.headers['content-type'], isNotNull);
      expect(adapter.requests, hasLength(1));
    });

    test('staleIfError refetches an expired entry when online', () async {
      final RecordingCacheStore store = RecordingCacheStore(
        ageOnWrite: const Duration(hours: 1),
      );
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
        defaultCachePolicy: const MyCachePolicy(
          ttl: Duration(minutes: 5),
          staleIfError: true,
        ),
      );

      await client.send(_feed, decoder: asMap);
      final MyNetworkResponse<Map<String, Object?>> second = await client.send(
        _feed,
        decoder: asMap,
      );

      expect(second.isFromCache, isFalse);
      expect(second.data, {'n': 1});
      expect(adapter.requests, hasLength(2));
      expect(store.removals, isEmpty);
    });

    for (final (String name, int status) in <(String, int)>[
      ('a 5xx', 503),
      ('a 404', 404),
    ]) {
      test('staleIfError and $name', () async {
        final RecordingCacheStore store = RecordingCacheStore(
          ageOnWrite: const Duration(hours: 1),
        );
        final (:client, adapter: _) = makeClient(
          (_, int i) => jsonBody({'n': i}, status: i == 0 ? 200 : status),
          cacheStore: store,
          retryPolicy: MyRetryPolicy.none,
          defaultCachePolicy: const MyCachePolicy(
            ttl: Duration(minutes: 5),
            staleIfError: true,
          ),
        );

        await client.send(_feed, decoder: asMap);
        final Future<MyNetworkResponse<Map<String, Object?>>> second = client
            .send(_feed, decoder: asMap);

        if (status >= 500) {
          final MyNetworkResponse<Map<String, Object?>> stale = await second;
          expect(stale.isFromCache, isTrue);
          expect(stale.data, {'n': 0});
        } else {
          await expectLater(second, throwsA(isA<MyNotFoundNetworkException>()));
        }
      });
    }

    test('staleIfError serves an expired entry when offline', () async {
      final RecordingCacheStore store = RecordingCacheStore(
        ageOnWrite: const Duration(hours: 1),
      );
      final FakeProbe probe = FakeProbe(true);
      final (:client, adapter: _) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
        connectivityProbe: probe,
        defaultCachePolicy: const MyCachePolicy(
          ttl: Duration(minutes: 5),
          staleIfError: true,
        ),
      );

      await client.send(_feed, decoder: asMap);
      probe.online = false;
      final MyNetworkResponse<Map<String, Object?>> stale = await client.send(
        _feed,
        decoder: asMap,
      );
      expect(stale.isFromCache, isTrue);
      expect(stale.data, {'n': 0});
    });

    test('cache keys include query strings written in the path', () async {
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: MyMemoryCacheStore(),
      );

      final MyNetworkResponse<Map<String, Object?>> one = await client.send(
        const MyNetworkRequest(path: '/items?page=1'),
        decoder: asMap,
      );
      final MyNetworkResponse<Map<String, Object?>> two = await client.send(
        const MyNetworkRequest(path: '/items?page=2'),
        decoder: asMap,
      );
      final MyNetworkResponse<Map<String, Object?>> again = await client.send(
        const MyNetworkRequest(
          path: '/items',
          query: <String, dynamic>{'page': 1},
        ),
        decoder: asMap,
      );

      expect(one.data, {'n': 0});
      expect(two.data, {'n': 1});
      expect(two.isFromCache, isFalse);
      expect(again.isFromCache, isTrue, reason: 'same URL as page=1');
      expect(adapter.requests, hasLength(2));
    });

    test('a corrupt entry is evicted before the network is used', () async {
      final RecordingCacheStore store = RecordingCacheStore();
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
      );

      await client.send(_feed, decoder: asMap);
      await store.corrupt(store.writes.single, 'not a map');
      final MyNetworkResponse<Map<String, Object?>> second = await client.send(
        _feed,
        decoder: asMap,
      );

      // The removal yields before it completes, so it is only recorded here
      // if the client awaited it.
      expect(store.removals, <String>[store.writes.first]);
      expect(second.isFromCache, isFalse);
      expect(second.data, {'n': 1});
      expect(adapter.requests, hasLength(2));
    });

    test('POST requests are never cached', () async {
      final RecordingCacheStore store = RecordingCacheStore();
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
      );
      const MyNetworkRequest post = MyNetworkRequest(
        path: '/feed',
        method: MyRequestMethod.post,
        body: <String, Object?>{'a': 1},
      );

      await client.send(post, decoder: asMap);
      final MyNetworkResponse<Map<String, Object?>> second = await client.send(
        post,
        decoder: asMap,
      );

      expect(second.isFromCache, isFalse);
      expect(store.writes, isEmpty);
      expect(adapter.requests, hasLength(2));
    });

    test('failed responses are not cached', () async {
      final RecordingCacheStore store = RecordingCacheStore();
      final (:client, adapter: _) = makeClient(
        (_, _) => jsonBody({}, status: 404),
        cacheStore: store,
      );

      await expectLater(
        client.send(_feed, decoder: asMap),
        throwsA(isA<MyNotFoundNetworkException>()),
      );
      expect(store.writes, isEmpty);
    });

    test('a request-level MyCachePolicy.none bypasses the cache', () async {
      final RecordingCacheStore store = RecordingCacheStore();
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
      );
      const MyNetworkRequest uncached = MyNetworkRequest(
        path: '/feed',
        cachePolicy: MyCachePolicy.none,
      );

      await client.send(uncached, decoder: asMap);
      await client.send(uncached, decoder: asMap);

      expect(store.writes, isEmpty);
      expect(adapter.requests, hasLength(2));
    });

    test('an enabled policy without a store does nothing', () async {
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        defaultCachePolicy: const MyCachePolicy(ttl: Duration(minutes: 5)),
      );

      await client.send(_feed, decoder: asMap);
      await client.send(_feed, decoder: asMap);
      await client.clearCache();

      expect(adapter.requests, hasLength(2));
    });

    test('cache keys ignore query order and null values', () async {
      final RecordingCacheStore store = RecordingCacheStore();
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
      );

      await client.send(
        const MyNetworkRequest(
          path: 'feed',
          query: <String, dynamic>{'b': 2, 'a': 1, 'c': null},
        ),
        decoder: asMap,
      );
      final MyNetworkResponse<Map<String, Object?>> second = await client.send(
        const MyNetworkRequest(
          path: '/feed',
          query: <String, dynamic>{'a': 1, 'b': 2},
        ),
        decoder: asMap,
      );

      expect(store.writes.single, 'GET:https://api.test/feed?a=1&b=2');
      expect(second.isFromCache, isTrue);
      expect(adapter.requests, hasLength(1));
    });

    test(
      'absolute URLs are keyed as given and scoped keys are prefixed',
      () async {
        final RecordingCacheStore store = RecordingCacheStore();
        final (:client, adapter: _) = makeClient(
          (_, int i) => jsonBody({'n': i}),
          cacheStore: store,
          cacheScope: () async => 'u1',
        );

        await client.send(
          const MyNetworkRequest(path: 'https://other.test/x'),
          decoder: asMap,
        );

        expect(
          store.writes.single,
          startsWith('2:u1|GET:https://other.test/x'),
        );
      },
    );

    test('cached responses go through response interceptors', () async {
      final List<String> log = <String>[];
      final (:client, adapter: _) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: MyMemoryCacheStore(),
        interceptors: <MyNetworkInterceptor>[RecordingInterceptor('a', log)],
      );

      await client.send(_feed, decoder: asMap);
      log.clear();
      await client.send(_feed, decoder: asMap);

      expect(log, <String>['a.request', 'a.response']);
    });
  });
}
