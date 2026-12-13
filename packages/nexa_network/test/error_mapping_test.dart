import 'dart:async';

import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

const MyNetworkRequest _get = MyNetworkRequest(
  path: '/items',
  retryPolicy: MyRetryPolicy.none,
);

Future<MyNetworkException> _failure(
  FakeHandler handler, {
  MyNetworkRequest request = _get,
  MyNetworkResponseDecoder<Object?>? decoder,
}) async {
  final (:client, adapter: _) = makeClient(handler);
  try {
    await client.send<Object?>(
      request,
      decoder: decoder ?? (Object? raw) => raw,
    );
  } on MyNetworkException catch (exception) {
    return exception;
  }
  fail('Expected a MyNetworkException');
}

void main() {
  group('status codes', () {
    test('400 and 422 map to MyValidationNetworkException', () async {
      for (final int status in <int>[400, 422]) {
        final MyNetworkException e = await _failure(
          (_, _) => jsonBody({'message': 'bad email'}, status: status),
        );
        expect(e, isA<MyValidationNetworkException>());
        expect(e.statusCode, status);
        expect(e.message, 'bad email');
        expect(e.responseBody, {'message': 'bad email'});
        expect(e.request.path, '/items');
      }
    });

    test('401 maps to MyUnauthorizedNetworkException', () async {
      final MyNetworkException e = await _failure(
        (_, _) => jsonBody({'detail': 'no session'}, status: 401),
      );
      expect(e, isA<MyUnauthorizedNetworkException>());
      expect(e.statusCode, 401);
      expect(e.message, 'no session');
    });

    test('403 maps to MyForbiddenNetworkException', () async {
      final MyNetworkException e = await _failure(
        (_, _) => jsonBody({'title': 'nope'}, status: 403),
      );
      expect(e, isA<MyForbiddenNetworkException>());
      expect(e.statusCode, 403);
      expect(e.message, 'nope');
    });

    test('404 maps to MyNotFoundNetworkException', () async {
      final MyNetworkException e = await _failure(
        (_, _) => textBody('gone', status: 404),
      );
      expect(e, isA<MyNotFoundNetworkException>());
      expect(e.statusCode, 404);
      expect(e.message, 'gone');
    });

    test('429 maps to MyRateLimitedNetworkException with headers', () async {
      final MyNetworkException e = await _failure(
        (_, _) => jsonBody(
          {'error': 'slow down'},
          status: 429,
          headers: <String, List<String>>{
            'retry-after': <String>['10'],
          },
        ),
      );
      expect(e, isA<MyRateLimitedNetworkException>());
      expect(e.statusCode, 429);
      expect(e.headers['retry-after'], <String>['10']);
      expect(() => e.headers['x'] = <String>[], throwsUnsupportedError);
    });

    test('5xx maps to MyServerNetworkException', () async {
      for (final int status in <int>[500, 503, 599]) {
        final MyNetworkException e = await _failure(
          (_, _) => jsonBody(<String, Object?>{}, status: status),
        );
        expect(e, isA<MyServerNetworkException>());
        expect(e.statusCode, status);
        expect(e.message, 'Request failed with status $status');
      }
    });

    test('other non-2xx codes map to MyUnknownNetworkException', () async {
      final MyNetworkException e = await _failure(
        (_, _) => jsonBody(<String, Object?>{'message': '  '}, status: 409),
      );
      expect(e, isA<MyUnknownNetworkException>());
      expect(e.statusCode, 409);
      expect(e.message, 'Request failed with status 409');
      expect(
        e.toString(),
        'MyUnknownNetworkException: GET /items → 409: '
        'Request failed with status 409',
      );
    });
  });

  group('transport errors', () {
    test('timeouts map to MyTimeoutNetworkException', () async {
      final List<DioException Function(RequestOptions)> errors =
          <DioException Function(RequestOptions)>[
            (o) => DioException.connectionTimeout(
              timeout: Duration.zero,
              requestOptions: o,
            ),
            (o) => DioException.sendTimeout(
              timeout: Duration.zero,
              requestOptions: o,
            ),
            (o) => DioException.receiveTimeout(
              timeout: Duration.zero,
              requestOptions: o,
            ),
            (o) => DioException.transformTimeout(
              timeout: Duration.zero,
              requestOptions: o,
            ),
          ];
      for (final DioException Function(RequestOptions) error in errors) {
        final MyNetworkException e = await _failure(
          (RequestOptions o, _) => throw error(o),
        );
        expect(e, isA<MyTimeoutNetworkException>());
        expect(e.cause, isA<DioException>());
        expect(e.stackTrace, isNotNull);
      }
    });

    test(
      'a nested TimeoutException maps to MyTimeoutNetworkException',
      () async {
        final MyNetworkException e = await _failure(
          (_, _) => throw TimeoutException('took too long'),
        );
        expect(e, isA<MyTimeoutNetworkException>());
        expect(e.message, 'took too long');
      },
    );

    test('connection errors map to MyConnectionNetworkException', () async {
      final MyNetworkException e = await _failure(
        (RequestOptions o, _) =>
            throw DioException.connectionError(requestOptions: o, reason: 'x'),
      );
      expect(e, isA<MyConnectionNetworkException>());
      expect(e.statusCode, isNull);
    });

    test('bad certificates and unknown errors map to Unknown', () async {
      final MyNetworkException cert = await _failure(
        (RequestOptions o, _) =>
            throw DioException.badCertificate(requestOptions: o),
      );
      expect(cert, isA<MyUnknownNetworkException>());

      final MyNetworkException unknown = await _failure(
        (_, _) => throw StateError('boom'),
      );
      expect(unknown, isA<MyUnknownNetworkException>());
    });

    test('a badResponse DioException maps by its status code', () async {
      final MyNetworkException e = await _failure(
        (RequestOptions o, _) => throw DioException.badResponse(
          statusCode: 403,
          requestOptions: o,
          response: Response<dynamic>(
            requestOptions: o,
            statusCode: 403,
            data: <String, Object?>{'error': 'denied'},
          ),
        ),
      );
      expect(e, isA<MyForbiddenNetworkException>());
      expect(e.message, 'denied');
    });

    test('a badResponse without a response maps to Unknown', () async {
      final MyNetworkException e = await _failure(
        (RequestOptions o, _) => throw DioException(
          requestOptions: o,
          type: DioExceptionType.badResponse,
          message: 'weird',
        ),
      );
      expect(e, isA<MyUnknownNetworkException>());
      expect(e.message, 'weird');
    });

    test('a DioException wrapping another maps the inner one', () async {
      final MyNetworkException e = await _failure(
        (RequestOptions o, _) => throw DioException(
          requestOptions: o,
          error: DioException.connectionError(requestOptions: o, reason: 'x'),
        ),
      );
      expect(e, isA<MyConnectionNetworkException>());
    });
  });

  group('cancellation', () {
    test(
      'a cancelled MyDioCancelToken maps to MyCancelledNetworkException',
      () async {
        final MyDioCancelToken token = MyDioCancelToken();
        expect(token.isCancelled, isFalse);
        expect(token.rawValue, isA<CancelToken>());
        token.cancel('user left');
        expect(token.isCancelled, isTrue);

        final MyNetworkException e = await _failure(
          (_, _) => jsonBody({}),
          request: MyNetworkRequest(path: '/items', cancelToken: token),
        );
        expect(e, isA<MyCancelledNetworkException>());
      },
    );

    test('a MyDioCancelToken can wrap an existing CancelToken', () {
      final CancelToken raw = CancelToken();
      final MyDioCancelToken token = MyDioCancelToken(token: raw);
      expect(token.rawValue, same(raw));
      raw.cancel();
      expect(token.isCancelled, isTrue);
    });

    test('a non-Dio cancel token is ignored', () async {
      final (:client, :adapter) = makeClient((_, _) => jsonBody({'ok': 1}));
      await client.send(
        MyNetworkRequest(path: '/x', cancelToken: _ForeignToken()),
        decoder: asMap,
      );
      expect(adapter.requests.single.cancelToken, isNull);
    });
  });

  test('a throwing decoder maps to MyParsingNetworkException', () async {
    final FormatException cause = const FormatException('not a user');
    final MyNetworkException e = await _failure(
      (_, _) => jsonBody({'id': 'x'}),
      decoder: (Object? raw) => throw cause,
    );
    expect(e, isA<MyParsingNetworkException>());
    expect(e.cause, same(cause));
    expect(e.responseBody, {'id': 'x'});
    expect(e.message, contains('not a user'));
  });

  test('an async throwing decoder maps to MyParsingNetworkException', () async {
    final MyNetworkException e = await _failure(
      (_, _) => jsonBody({'id': 'x'}),
      decoder: (Object? raw) async => throw StateError('async'),
    );
    expect(e, isA<MyParsingNetworkException>());
  });

  group('connectivity', () {
    test('an offline probe throws without dispatching', () async {
      final FakeProbe probe = FakeProbe(false);
      final RecordingInterceptor interceptor = RecordingInterceptor(
        'a',
        <String>[],
      );
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({}),
        connectivityProbe: probe,
        interceptors: <MyNetworkInterceptor>[interceptor],
      );

      await expectLater(
        client.send(_get, decoder: asMap),
        throwsA(
          isA<MyConnectionNetworkException>().having(
            (e) => e.message,
            'message',
            'No internet connection',
          ),
        ),
      );
      expect(adapter.requests, isEmpty);
      expect(probe.calls, 1);
      expect(interceptor.errors.single, isA<MyConnectionNetworkException>());
    });

    test('an online probe lets the request through', () async {
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({'ok': 1}),
        connectivityProbe: FakeProbe(true),
      );

      await client.send(_get, decoder: asMap);
      expect(adapter.requests, hasLength(1));
    });

    test('a cached response is served even when offline', () async {
      final FakeProbe probe = FakeProbe(true);
      final (:client, :adapter) = makeClient(
        (_, _) => jsonBody({'ok': 1}),
        connectivityProbe: probe,
        cacheStore: MyMemoryCacheStore(),
      );

      await client.send(_get, decoder: asMap);
      probe.online = false;
      final MyNetworkResponse<Map<String, Object?>> cached = await client.send(
        _get,
        decoder: asMap,
      );

      expect(cached.isFromCache, isTrue);
      expect(adapter.requests, hasLength(1));
    });
  });

  group('MyNetworkException factories', () {
    const MyNetworkRequest request = MyNetworkRequest(path: '/');

    test('create the matching subclass with defaults', () {
      expect(
        MyNetworkException.unauthorized(
          message: 'm',
          request: request,
        ).statusCode,
        401,
      );
      expect(
        MyNetworkException.forbidden(message: 'm', request: request).statusCode,
        403,
      );
      expect(
        MyNetworkException.notFound(message: 'm', request: request).statusCode,
        404,
      );
      expect(
        MyNetworkException.rateLimited(
          message: 'm',
          request: request,
        ).statusCode,
        429,
      );
      expect(
        MyNetworkException.cancelled(message: 'm', request: request),
        isA<MyCancelledNetworkException>(),
      );
      expect(
        MyNetworkException.storage(message: 'm', request: request),
        isA<MyStorageNetworkException>(),
      );
      expect(
        MyNetworkException.validation(
          message: 'm',
          request: request,
          statusCode: 422,
        ).statusCode,
        422,
      );
      expect(
        MyNetworkException.timeout(message: 'm', request: request).headers,
        isEmpty,
      );
    });
  });
}

final class _ForeignToken implements MyNetworkCancelToken {
  @override
  bool get isCancelled => false;

  @override
  Object get rawValue => Object();
}
