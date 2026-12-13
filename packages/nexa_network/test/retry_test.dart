import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

const MyNetworkRequest _get = MyNetworkRequest(path: '/items');

void main() {
  group('MyRetryPolicy', () {
    test('defaults: none makes one attempt, standard makes three', () {
      expect(MyRetryPolicy.none.maxAttempts, 1);
      expect(MyRetryPolicy.standard.maxAttempts, 3);
    });

    test('allowsMethod covers idempotent methods only by default', () {
      const MyRetryPolicy policy = MyRetryPolicy();
      for (final MyRequestMethod method in MyRequestMethod.values) {
        expect(
          policy.allowsMethod(method),
          method.isIdempotent,
          reason: '$method',
        );
      }
    });

    test('allowsException follows the flags and status codes', () {
      const MyNetworkRequest request = MyNetworkRequest(path: '/');
      const MyRetryPolicy policy = MyRetryPolicy();
      const MyRetryPolicy strict = MyRetryPolicy(
        retryConnectionErrors: false,
        retryTimeouts: false,
      );
      final MyNetworkException connection = MyNetworkException.connection(
        message: 'offline',
        request: request,
      );
      final MyNetworkException timeout = MyNetworkException.timeout(
        message: 'slow',
        request: request,
      );

      expect(policy.allowsException(connection), isTrue);
      expect(strict.allowsException(connection), isFalse);
      expect(policy.allowsException(timeout), isTrue);
      expect(strict.allowsException(timeout), isFalse);
      expect(
        policy.allowsException(
          MyNetworkException.rateLimited(message: '', request: request),
        ),
        isTrue,
      );
      expect(
        policy.allowsException(
          MyNetworkException.server(
            message: '',
            request: request,
            statusCode: 503,
          ),
        ),
        isTrue,
      );
      expect(
        policy.allowsException(
          MyNetworkException.server(
            message: '',
            request: request,
            statusCode: 501,
          ),
        ),
        isFalse,
      );
      expect(
        policy.allowsException(
          MyNetworkException.unknown(
            message: '',
            request: request,
            statusCode: 408,
          ),
        ),
        isTrue,
      );
      expect(
        policy.allowsException(
          MyNetworkException.notFound(message: '', request: request),
        ),
        isFalse,
      );
      expect(
        policy.allowsException(
          MyNetworkException.parsing(message: '', request: request),
        ),
        isFalse,
      );
    });

    group('delayForAttempt', () {
      const MyRetryPolicy policy = MyRetryPolicy(
        baseDelay: Duration(milliseconds: 100),
        maxDelay: Duration(milliseconds: 1000),
        useJitter: false,
      );

      test('grows exponentially from the base delay', () {
        expect(policy.delayForAttempt(1), const Duration(milliseconds: 100));
        expect(policy.delayForAttempt(2), const Duration(milliseconds: 200));
        expect(policy.delayForAttempt(3), const Duration(milliseconds: 400));
        expect(policy.delayForAttempt(4), const Duration(milliseconds: 800));
      });

      test('is capped at maxDelay', () {
        expect(policy.delayForAttempt(5), const Duration(milliseconds: 1000));
        expect(policy.delayForAttempt(20), const Duration(milliseconds: 1000));
      });

      test('stays at maxDelay for very large attempt numbers', () {
        // 1 << 63 and beyond overflow a 64-bit int.
        expect(policy.delayForAttempt(64), const Duration(milliseconds: 1000));
        expect(policy.delayForAttempt(70), const Duration(milliseconds: 1000));
      });

      test('is constant without exponential backoff', () {
        final MyRetryPolicy linear = policy.copyWith(
          useExponentialBackoff: false,
        );
        expect(linear.delayForAttempt(1), const Duration(milliseconds: 100));
        expect(linear.delayForAttempt(5), const Duration(milliseconds: 100));
      });

      test('jitter adds at most the delay itself, within maxDelay', () {
        final MyRetryPolicy jittered = policy.copyWith(useJitter: true);
        for (int i = 0; i < 50; i++) {
          final int first = jittered.delayForAttempt(1).inMilliseconds;
          expect(first, inInclusiveRange(100, 200));
          final int capped = jittered.delayForAttempt(10).inMilliseconds;
          expect(capped, 1000);
        }
      });

      test('a zero base delay never waits', () {
        expect(
          const MyRetryPolicy(baseDelay: Duration.zero).delayForAttempt(3),
          Duration.zero,
        );
      });
    });

    test('copyWith overrides only the given values', () {
      final MyRetryPolicy copy = MyRetryPolicy.standard.copyWith(
        maxAttempts: 5,
        baseDelay: Duration.zero,
        maxDelay: const Duration(seconds: 1),
        useExponentialBackoff: false,
        useJitter: false,
        retryableMethods: <MyRequestMethod>{MyRequestMethod.post},
        retryableStatusCodes: <int>{418},
        retryConnectionErrors: false,
        retryTimeouts: false,
      );
      expect(copy.maxAttempts, 5);
      expect(copy.baseDelay, Duration.zero);
      expect(copy.maxDelay, const Duration(seconds: 1));
      expect(copy.useExponentialBackoff, isFalse);
      expect(copy.useJitter, isFalse);
      expect(copy.retryableMethods, <MyRequestMethod>{MyRequestMethod.post});
      expect(copy.retryableStatusCodes, <int>{418});
      expect(copy.retryConnectionErrors, isFalse);
      expect(copy.retryTimeouts, isFalse);

      final MyRetryPolicy same = MyRetryPolicy.standard.copyWith();
      expect(same.maxAttempts, 3);
      expect(
        same.retryableStatusCodes,
        MyRetryPolicy.standard.retryableStatusCodes,
      );
    });
  });

  group('MyDioNetworkClient retries', () {
    test('retries a 5xx until it succeeds', () async {
      final (:client, :adapter) = makeClient(
        (_, int i) => i < 2
            ? jsonBody({'error': 'busy'}, status: 503)
            : jsonBody({'ok': true}),
      );

      final MyNetworkResponse<Map<String, Object?>> response = await client
          .send(_get, decoder: asMap);

      expect(response.data, {'ok': true});
      expect(adapter.requests, hasLength(3));
    });

    test('gives up after maxAttempts and throws the last failure', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({'error': 'down'}, status: 502),
      );

      await expectLater(
        client.send(_get, decoder: asMap),
        throwsA(
          isA<MyServerNetworkException>()
              .having((e) => e.statusCode, 'statusCode', 502)
              .having((e) => e.message, 'message', 'down'),
        ),
      );
      expect(adapter.requests, hasLength(3));
    });

    test('retries timeouts', () async {
      final (:client, :adapter) = makeClient((RequestOptions options, int i) {
        if (i == 0) {
          throw DioException.receiveTimeout(
            timeout: const Duration(seconds: 1),
            requestOptions: options,
          );
        }
        return jsonBody({'ok': true});
      });

      final MyNetworkResponse<Map<String, Object?>> response = await client
          .send(_get, decoder: asMap);

      expect(response.data, {'ok': true});
      expect(adapter.requests, hasLength(2));
    });

    test('does not retry timeouts when retryTimeouts is false', () async {
      final (:client, :adapter) = makeClient(
        (RequestOptions options, _) => throw DioException.connectionTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: options,
        ),
        retryPolicy: fastRetry.copyWith(retryTimeouts: false),
      );

      await expectLater(
        client.send(_get, decoder: asMap),
        throwsA(isA<MyTimeoutNetworkException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('retries connection errors', () async {
      final (:client, :adapter) = makeClient(
        (RequestOptions options, _) => throw DioException.connectionError(
          requestOptions: options,
          reason: 'refused',
        ),
      );

      await expectLater(
        client.send(_get, decoder: asMap),
        throwsA(isA<MyConnectionNetworkException>()),
      );
      expect(adapter.requests, hasLength(3));
    });

    test('does not retry non-idempotent methods by default', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({'error': 'busy'}, status: 503),
      );

      await expectLater(
        client.send(
          const MyNetworkRequest(path: '/orders', method: MyRequestMethod.post),
          decoder: asMap,
        ),
        throwsA(isA<MyServerNetworkException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test(
      'retries non-idempotent methods when the policy allows them',
      () async {
        final (:client, :adapter) = makeClient(
          (_, int i) =>
              i == 0 ? jsonBody({}, status: 503) : jsonBody({'ok': 1}),
          retryPolicy: fastRetry.copyWith(
            retryableMethods: <MyRequestMethod>{MyRequestMethod.post},
          ),
        );

        await client.send(
          const MyNetworkRequest(path: '/orders', method: MyRequestMethod.post),
          decoder: asMap,
        );
        expect(adapter.requests, hasLength(2));
      },
    );

    test('does not retry client errors such as 404', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({}, status: 404),
      );

      await expectLater(
        client.send(_get, decoder: asMap),
        throwsA(isA<MyNotFoundNetworkException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('retries 429 responses', () async {
      final (:client, :adapter) = makeClient(
        (_, int i) => i == 0 ? jsonBody({}, status: 429) : jsonBody({'ok': 1}),
      );

      await client.send(_get, decoder: asMap);
      expect(adapter.requests, hasLength(2));
    });

    test('a request-level policy overrides the default', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({}, status: 500),
      );

      await expectLater(
        client.send(
          const MyNetworkRequest(path: '/x', retryPolicy: MyRetryPolicy.none),
          decoder: asMap,
        ),
        throwsA(isA<MyServerNetworkException>()),
      );
      expect(adapter.requests, hasLength(1));
    });
  });
}
