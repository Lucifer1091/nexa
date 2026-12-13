import 'dart:async';

import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

const MyNetworkRequest _me = MyNetworkRequest(path: '/me', requiresAuth: true);

void main() {
  group('a custom Dio', () {
    test('still refreshes the token after a 401', () async {
      final FakeAdapter adapter = FakeAdapter(
        (RequestOptions o, int i) =>
            jsonBody({'i': i}, status: i == 0 ? 401 : 200),
      );
      // Dio's default validateStatus rejects non-2xx responses.
      final Dio dio = Dio()..httpClientAdapter = adapter;
      final FakeTokens tokens = FakeTokens();
      final FakeRefresh refresh = FakeRefresh(tokens);
      final MyDioNetworkClient client = MyDioNetworkClient(
        config: MyNetworkConfig(
          baseUrl: kBaseUrl,
          tokenProvider: tokens,
          authRefreshStrategy: refresh,
        ),
        dio: dio,
      );

      final MyNetworkResponse<Map<String, Object?>> response = await client
          .send(_me, decoder: asMap);

      expect(response.data, {'i': 1});
      expect(refresh.calls, 1);
      expect(dio.options.baseUrl, kBaseUrl, reason: 'empty baseUrl filled in');
      expect(adapter.requests.last.headers['Authorization'], 'Bearer new');
    });
  });

  group('interceptors', () {
    test('onResponse can return a typed copy', () async {
      final (:client, adapter: _) = makeClient(
        (_, _) => jsonBody({'a': 1}),
        interceptors: <MyNetworkInterceptor>[_Stamp()],
      );

      final MyNetworkResponse<Map<String, Object?>> response = await client
          .send(const MyNetworkRequest(path: '/x'), decoder: asMap);

      expect(response.statusCode, 299);
      expect(response.data, {'a': 1});
    });

    test('errors from a token provider become NetworkExceptions', () async {
      final List<String> log = <String>[];
      final RecordingInterceptor recorder = RecordingInterceptor('r', log);
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({'a': 1}),
        tokenProvider: _BrokenTokens(),
        interceptors: <MyNetworkInterceptor>[recorder],
      );

      await expectLater(
        client.send(_me, decoder: asMap),
        throwsA(
          isA<MyUnknownNetworkException>()
              .having((e) => e.cause, 'cause', isA<StateError>())
              .having((e) => e.request.path, 'request', '/me'),
        ),
      );
      expect(log, <String>['r.request', 'r.error']);
      expect(recorder.errors.single, isA<MyUnknownNetworkException>());
      expect(adapter.requests, isEmpty);
    });

    test('errors from request interceptors are wrapped too', () async {
      final (:client, adapter: _) = makeClient(
        (_, _) => jsonBody({'a': 1}),
        interceptors: <MyNetworkInterceptor>[
          RecordingInterceptor(
            'r',
            <String>[],
            onRequestHook: (_) => throw const FormatException('bad'),
          ),
        ],
      );

      await expectLater(
        client.send(const MyNetworkRequest(path: '/x'), decoder: asMap),
        throwsA(isA<MyUnknownNetworkException>()),
      );
    });

    test('onError runs once per failed request', () async {
      final List<String> log = <String>[];
      final (:client, adapter: _) = makeClient(
        (_, _) => jsonBody({'m': 'x'}, status: 503),
        interceptors: <MyNetworkInterceptor>[RecordingInterceptor('r', log)],
      );

      await expectLater(
        client.send(const MyNetworkRequest(path: '/x'), decoder: asMap),
        throwsA(isA<MyServerNetworkException>()),
      );
      expect(log, <String>['r.request', 'r.error']);
    });
  });

  group('retries', () {
    test('429 is not retried when removed from retryableStatusCodes', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({}, status: 429),
        retryPolicy: fastRetry.copyWith(retryableStatusCodes: <int>{503}),
      );

      await expectLater(
        client.send(const MyNetworkRequest(path: '/x'), decoder: asMap),
        throwsA(isA<MyRateLimitedNetworkException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('Retry-After sets the wait before the next try', () async {
      final Stopwatch watch = Stopwatch()..start();
      final (:client, :adapter) = makeClient(
        (_, int i) => i == 0
            ? jsonBody(
                {},
                status: 429,
                headers: {
                  'retry-after': ['1'],
                },
              )
            : jsonBody({'ok': true}),
      );

      await client.send(const MyNetworkRequest(path: '/x'), decoder: asMap);

      expect(adapter.requests, hasLength(2));
      expect(watch.elapsed, greaterThanOrEqualTo(const Duration(seconds: 1)));
    });

    test('a Retry-After above maxRetryAfter is not retried', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody(
          {},
          status: 503,
          headers: {
            'retry-after': ['120'],
          },
        ),
      );

      await expectLater(
        client.send(const MyNetworkRequest(path: '/x'), decoder: asMap),
        throwsA(isA<MyServerNetworkException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('parseRetryAfter reads seconds and HTTP dates', () {
      final DateTime now = DateTime.utc(2015, 10, 21, 7, 27, 30);
      expect(MyRetryPolicy.parseRetryAfter('5'), const Duration(seconds: 5));
      expect(
        MyRetryPolicy.parseRetryAfter(
          'Wed, 21 Oct 2015 07:28:00 GMT',
          now: now,
        ),
        const Duration(seconds: 30),
      );
      expect(
        MyRetryPolicy.parseRetryAfter(
          'Wed, 21 Oct 2015 07:00:00 GMT',
          now: now,
        ),
        Duration.zero,
      );
      expect(MyRetryPolicy.parseRetryAfter('soon'), isNull);
      expect(MyRetryPolicy.parseRetryAfter('-1'), isNull);
    });

    test('maxRetryAfter: null ignores the header', () {
      const MyRetryPolicy policy = MyRetryPolicy(
        maxAttempts: 2,
        baseDelay: Duration.zero,
        useJitter: false,
        maxRetryAfter: null,
      );
      final MyNetworkException e = MyNetworkException.server(
        message: 'x',
        request: const MyNetworkRequest(path: '/x'),
        statusCode: 503,
        headers: const {
          'retry-after': ['120'],
        },
      );
      expect(policy.retryDelay(1, e), Duration.zero);
      expect(
        policy
            .copyWith(maxRetryAfter: const Duration(minutes: 5))
            .maxRetryAfter,
        const Duration(minutes: 5),
      );
    });

    test('cancelling during the wait ends it at once', () async {
      final MyDioCancelToken token = MyDioCancelToken();
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({}, status: 503),
        retryPolicy: const MyRetryPolicy(
          maxAttempts: 3,
          baseDelay: Duration(seconds: 30),
          maxDelay: Duration(seconds: 30),
          useJitter: false,
        ),
      );

      final Stopwatch watch = Stopwatch()..start();
      final Future<void> request = client.send(
        MyNetworkRequest(path: '/x', cancelToken: token),
        decoder: asMap,
      );
      Timer(const Duration(milliseconds: 50), token.cancel);

      await expectLater(request, throwsA(isA<MyCancelledNetworkException>()));
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
      expect(adapter.requests, hasLength(1));
    });
  });

  group('token refresh', () {
    test('requests that fail together share one refresh', () async {
      final FakeTokens tokens = FakeTokens();
      final _SlowRefresh refresh = _SlowRefresh(tokens);
      final (:client, :adapter) = makeClient(
        (RequestOptions o, _) => o.headers['Authorization'] == 'Bearer new'
            ? jsonBody({'ok': true})
            : jsonBody({}, status: 401),
        tokenProvider: tokens,
        authRefreshStrategy: refresh,
      );

      final List<MyNetworkResponse<Map<String, Object?>>> responses =
          await Future.wait(<Future<MyNetworkResponse<Map<String, Object?>>>>[
            for (int i = 0; i < 5; i++) client.send(_me, decoder: asMap),
          ]);

      expect(responses.map((r) => r.data), everyElement({'ok': true}));
      expect(refresh.calls, 1);
      expect(adapter.requests, hasLength(10));
    });

    test('a 401 after another refresh retries without refreshing', () async {
      final FakeTokens tokens = FakeTokens();
      final FakeRefresh refresh = FakeRefresh(tokens);
      final (:client, adapter: _) = makeClient(
        (RequestOptions o, _) {
          // The token changes while the request is on its way.
          tokens.token = 'new';
          return o.headers['Authorization'] == 'Bearer new'
              ? jsonBody({'ok': true})
              : jsonBody({}, status: 401);
        },
        tokenProvider: tokens,
        authRefreshStrategy: refresh,
      );

      final MyNetworkResponse<Map<String, Object?>> response = await client
          .send(_me, decoder: asMap);

      expect(response.data, {'ok': true});
      expect(refresh.calls, 0);
    });
  });

  group('copyWith', () {
    test('clears nullable fields when given null', () {
      final MyNetworkRequest request = MyNetworkRequest(
        path: '/x',
        contentType: 'text/plain',
        timeout: const Duration(seconds: 1),
        retryPolicy: MyRetryPolicy.none,
        cachePolicy: MyCachePolicy.none,
        cancelToken: MyDioCancelToken(),
        onSendProgress: (_, _) {},
        onReceiveProgress: (_, _) {},
      );
      final MyNetworkRequest cleared = request.copyWith(
        contentType: null,
        timeout: null,
        retryPolicy: null,
        cachePolicy: null,
        cancelToken: null,
        onSendProgress: null,
        onReceiveProgress: null,
      );
      expect(cleared.contentType, isNull);
      expect(cleared.timeout, isNull);
      expect(cleared.retryPolicy, isNull);
      expect(cleared.cachePolicy, isNull);
      expect(cleared.cancelToken, isNull);
      expect(cleared.onSendProgress, isNull);
      expect(cleared.onReceiveProgress, isNull);
      expect(request.copyWith().timeout, const Duration(seconds: 1));

      final MyDownloadRequest download = const MyDownloadRequest(
        path: '/f',
        timeout: Duration(seconds: 1),
      ).copyWith(timeout: null);
      expect(download.timeout, isNull);

      final MyNetworkConfig config = MyNetworkConfig(
        cacheStore: MyMemoryCacheStore(),
      ).copyWith(cacheStore: null);
      expect(config.cacheStore, isNull);
    });

    test('MyNetworkResponse.copyWith keeps the data type', () {
      const MyNetworkResponse<int> response = MyNetworkResponse<int>(
        data: 1,
        statusCode: 200,
        headers: {},
        rawData: '1',
        request: MyNetworkRequest(path: '/x'),
      );
      final MyNetworkResponse<int> copy = response.copyWith(
        data: 2,
        rawData: null,
      );
      expect(copy.data, 2);
      expect(copy.rawData, isNull);
      expect(copy.statusCode, 200);
    });
  });

  test('exceptions describe the request in toString', () {
    final MyNetworkException e = MyNetworkException.timeout(
      message: 'Request timed out',
      request: const MyNetworkRequest(
        path: '/slow',
        method: MyRequestMethod.post,
      ),
    );
    expect(
      e.toString(),
      'MyTimeoutNetworkException: POST /slow: Request timed out',
    );
  });
}

final class _Stamp extends MyNetworkInterceptor {
  @override
  Future<MyNetworkResponse<T>> onResponse<T>(
    MyNetworkResponse<T> response,
  ) async => response.copyWith(statusCode: 299);
}

final class _BrokenTokens implements MyTokenProvider {
  @override
  Future<String?> getToken() async => throw StateError('keychain locked');
}

final class _SlowRefresh implements MyAuthRefreshStrategy {
  _SlowRefresh(this._tokens);

  final FakeTokens _tokens;
  int calls = 0;

  @override
  Future<bool> refreshToken() async {
    calls += 1;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    _tokens.token = 'new';
    return true;
  }
}
