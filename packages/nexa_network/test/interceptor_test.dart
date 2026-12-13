import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

void main() {
  test('request and response interceptors run in order', () async {
    final List<String> log = <String>[];
    final (:client, adapter: _) = makeClient(
      (_, _) => jsonBody({'ok': 1}),
      interceptors: <MyNetworkInterceptor>[
        RecordingInterceptor('a', log),
        RecordingInterceptor('b', log),
      ],
    );

    await client.send(const MyNetworkRequest(path: '/x'), decoder: asMap);

    expect(log, <String>['a.request', 'b.request', 'a.response', 'b.response']);
  });

  test('request interceptors can rewrite the request', () async {
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({'ok': 1}),
      defaultHeaders: <String, String>{'X-App': 'nexa'},
      interceptors: <MyNetworkInterceptor>[
        RecordingInterceptor(
          'a',
          <String>[],
          onRequestHook: (MyNetworkRequest r) => r.copyWith(
            path: '/rewritten',
            headers: <String, String>{...r.headers, 'X-Trace': '1'},
          ),
        ),
        RecordingInterceptor(
          'b',
          <String>[],
          onRequestHook: (MyNetworkRequest r) => r.copyWith(
            query: <String, dynamic>{'seen': r.headers['X-Trace']},
          ),
        ),
      ],
    );

    final MyNetworkResponse<Map<String, Object?>> response = await client.send(
      const MyNetworkRequest(path: '/x'),
      decoder: asMap,
    );

    final sent = adapter.requests.single;
    expect(sent.uri.toString(), 'https://api.test/rewritten?seen=1');
    expect(sent.headers['X-Trace'], '1');
    expect(sent.headers['X-App'], 'nexa');
    expect(response.request.path, '/rewritten');
  });

  test('response interceptors can replace the response', () async {
    final (:client, adapter: _) = makeClient(
      (_, _) => jsonBody({'n': 1}),
      interceptors: <MyNetworkInterceptor>[
        RecordingInterceptor(
          'a',
          <String>[],
          onResponseHook: (MyNetworkResponse<dynamic> r) =>
              MyNetworkResponse<Map<String, Object?>>(
                data: <String, Object?>{
                  ...(r.data as Map<String, Object?>),
                  'a': true,
                },
                statusCode: r.statusCode,
                headers: r.headers,
                rawData: r.rawData,
                request: r.request,
              ),
        ),
        RecordingInterceptor(
          'b',
          <String>[],
          onResponseHook: (MyNetworkResponse<dynamic> r) =>
              MyNetworkResponse<Map<String, Object?>>(
                data: <String, Object?>{
                  ...(r.data as Map<String, Object?>),
                  'b': r.data['a'],
                },
                statusCode: 299,
                headers: r.headers,
                rawData: r.rawData,
                request: r.request,
              ),
        ),
      ],
    );

    final MyNetworkResponse<Map<String, Object?>> response = await client.send(
      const MyNetworkRequest(path: '/x'),
      decoder: asMap,
    );

    expect(response.data, {'n': 1, 'a': true, 'b': true});
    expect(response.statusCode, 299);
  });

  test('error interceptors see the final exception once, in order', () async {
    final List<String> log = <String>[];
    final RecordingInterceptor a = RecordingInterceptor('a', log);
    final RecordingInterceptor b = RecordingInterceptor('b', log);
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({}, status: 503),
      interceptors: <MyNetworkInterceptor>[a, b],
    );

    await expectLater(
      client.send(const MyNetworkRequest(path: '/x'), decoder: asMap),
      throwsA(isA<MyServerNetworkException>()),
    );

    // Retried attempts are not reported, only the final failure.
    expect(adapter.requests, hasLength(3));
    expect(log, <String>['a.request', 'b.request', 'a.error', 'b.error']);
    expect(a.errors.single, same(b.errors.single));
  });

  test('error interceptors see parsing failures', () async {
    final RecordingInterceptor a = RecordingInterceptor('a', <String>[]);
    final (:client, adapter: _) = makeClient(
      (_, _) => jsonBody({}),
      interceptors: <MyNetworkInterceptor>[a],
    );

    await expectLater(
      client.send<int>(
        const MyNetworkRequest(path: '/x'),
        decoder: (Object? raw) => raw! as int,
      ),
      throwsA(isA<MyParsingNetworkException>()),
    );
    expect(a.errors.single, isA<MyParsingNetworkException>());
  });

  test('the default interceptor hooks pass everything through', () async {
    final (:client, :adapter) = makeClient(
      (_, _) => jsonBody({'ok': 1}, status: 200),
      interceptors: <MyNetworkInterceptor>[const _Passthrough()],
    );

    final MyNetworkResponse<Map<String, Object?>> response = await client.send(
      const MyNetworkRequest(path: '/x'),
      decoder: asMap,
    );
    expect(response.data, {'ok': 1});

    final (client: failing, adapter: _) = makeClient(
      (_, _) => jsonBody({}, status: 404),
      interceptors: <MyNetworkInterceptor>[const _Passthrough()],
    );
    await expectLater(
      failing.send(const MyNetworkRequest(path: '/x'), decoder: asMap),
      throwsA(isA<MyNotFoundNetworkException>()),
    );
    expect(adapter.requests, hasLength(1));
  });
}

final class _Passthrough extends MyNetworkInterceptor {
  const _Passthrough();
}
