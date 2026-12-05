import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

const NetworkRequest _feed = NetworkRequest(path: '/feed');

void main() {
  group('CachePolicy', () {
    test('is enabled only with a mode and a positive ttl', () {
      expect(CachePolicy.none.isEnabled, isFalse);
      expect(const CachePolicy.memory().isEnabled, isTrue);
      expect(const CachePolicy.disk().isEnabled, isTrue);
      expect(const CachePolicy.memory(ttl: Duration.zero).isEnabled, isFalse);
      expect(
        const CachePolicy(ttl: Duration(minutes: 1)).isEnabled,
        isFalse,
        reason: 'mode none',
      );
    });

    test('copyWith overrides only the given values', () {
      final CachePolicy policy = const CachePolicy.memory().copyWith(
        mode: CacheMode.disk,
        ttl: const Duration(seconds: 3),
        allowStale: true,
      );
      expect(policy.mode, CacheMode.disk);
      expect(policy.ttl, const Duration(seconds: 3));
      expect(policy.allowStale, isTrue);
      final CachePolicy same = policy.copyWith();
      expect(same.mode, CacheMode.disk);
      expect(same.allowStale, isTrue);
    });
  });

  group('MemoryCacheStore', () {
    NetworkCacheEntry entry({Duration age = Duration.zero}) =>
        NetworkCacheEntry(
          rawData: 'x',
          statusCode: 200,
          headers: const <String, List<String>>{},
          cachedAt: DateTime.now().subtract(age),
          ttl: const Duration(minutes: 1),
        );

    test('reads, removes and clears entries', () async {
      final MemoryCacheStore store = MemoryCacheStore();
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

    test('keeps expired entries so the client can apply allowStale', () async {
      final MemoryCacheStore store = MemoryCacheStore();
      await store.write('a', entry(age: const Duration(minutes: 2)));
      expect(await store.read('a'), isNotNull);
    });
  });

  group('DioNetworkClient cache', () {
    test('an expired entry is evicted and refetched', () async {
      final RecordingCacheStore store = RecordingCacheStore(
        ageOnWrite: const Duration(hours: 1),
      );
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
      );

      await client.send(_feed, decoder: asMap);
      final NetworkResponse<Map<String, Object?>> second = await client.send(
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
        defaultCachePolicy: const CachePolicy.memory(ttl: Duration(minutes: 5)),
      );

      await client.send(_feed, decoder: asMap);
      final NetworkResponse<Map<String, Object?>> second = await client.send(
        _feed,
        decoder: asMap,
      );

      expect(second.isFromCache, isTrue);
      expect(second.data, {'n': 0});
      expect(second.statusCode, 200);
      expect(second.headers['content-type'], isNotNull);
      expect(adapter.requests, hasLength(1));
    });

    test('allowStale serves an expired entry', () async {
      final RecordingCacheStore store = RecordingCacheStore(
        ageOnWrite: const Duration(hours: 1),
      );
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
        defaultCachePolicy: const CachePolicy.memory(allowStale: true),
      );

      await client.send(_feed, decoder: asMap);
      final NetworkResponse<Map<String, Object?>> second = await client.send(
        _feed,
        decoder: asMap,
      );

      expect(second.isFromCache, isTrue);
      expect(second.data, {'n': 0});
      expect(adapter.requests, hasLength(1));
      expect(store.removals, isEmpty);
    });

    test('a corrupt entry is evicted before the network is used', () async {
      final RecordingCacheStore store = RecordingCacheStore();
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
      );

      await client.send(_feed, decoder: asMap);
      await store.corrupt(store.writes.single, 'not a map');
      final NetworkResponse<Map<String, Object?>> second = await client.send(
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
      const NetworkRequest post = NetworkRequest(
        path: '/feed',
        method: RequestMethod.post,
        body: <String, Object?>{'a': 1},
      );

      await client.send(post, decoder: asMap);
      final NetworkResponse<Map<String, Object?>> second = await client.send(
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
        throwsA(isA<NotFoundNetworkException>()),
      );
      expect(store.writes, isEmpty);
    });

    test('a request-level CachePolicy.none bypasses the cache', () async {
      final RecordingCacheStore store = RecordingCacheStore();
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        cacheStore: store,
      );
      const NetworkRequest uncached = NetworkRequest(
        path: '/feed',
        cachePolicy: CachePolicy.none,
      );

      await client.send(uncached, decoder: asMap);
      await client.send(uncached, decoder: asMap);

      expect(store.writes, isEmpty);
      expect(adapter.requests, hasLength(2));
    });

    test('an enabled policy without a store does nothing', () async {
      final (:client, :adapter) = makeClient(
        (_, int i) => jsonBody({'n': i}),
        defaultCachePolicy: const CachePolicy.memory(),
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
        const NetworkRequest(
          path: 'feed',
          query: <String, dynamic>{'b': 2, 'a': 1, 'c': null},
        ),
        decoder: asMap,
      );
      final NetworkResponse<Map<String, Object?>> second = await client.send(
        const NetworkRequest(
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
          const NetworkRequest(path: 'https://other.test/x'),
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
        cacheStore: MemoryCacheStore(),
        interceptors: <NetworkInterceptor>[RecordingInterceptor('a', log)],
      );

      await client.send(_feed, decoder: asMap);
      log.clear();
      await client.send(_feed, decoder: asMap);

      expect(log, <String>['a.request', 'a.response']);
    });
  });
}
