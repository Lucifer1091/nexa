import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

FakeClient _logged(
  List<String> logs,
  MyNetworkLogLevel level,
  FakeHandler handler, {
  int maxBodyCharacters = 2048,
}) => makeClient(
  handler,
  retryPolicy: MyRetryPolicy.none,
  tokenProvider: FakeTokens('secret-token'),
  loggerConfig: MyNetworkLoggerConfig(
    level: level,
    sink: logs.add,
    maxBodyCharacters: maxBodyCharacters,
  ),
);

const MyNetworkRequest _post = MyNetworkRequest(
  path: '/login',
  method: MyRequestMethod.post,
  requiresAuth: true,
  headers: <String, String>{'X-Api-Key': 'k-123', 'X-Visible': 'yes'},
  body: <String, Object?>{
    'user': 'ann',
    'token': 'body-secret',
    'nested': <Object?>[
      <String, Object?>{'access_token': 'deep-secret'},
    ],
  },
);

void main() {
  group('MyNetworkLoggerConfig', () {
    test('is off by default and when the level is off', () {
      expect(const MyNetworkLoggerConfig().isEnabled, isFalse);
      expect(
        const MyNetworkLoggerConfig(enabledInRelease: true).isEnabled,
        isFalse,
      );
    });

    test('is on in debug builds (tests run with asserts)', () {
      expect(
        const MyNetworkLoggerConfig(level: MyNetworkLogLevel.basic).isEnabled,
        isTrue,
      );
      expect(
        const MyNetworkLoggerConfig(
          level: MyNetworkLogLevel.basic,
          enabledInRelease: true,
        ).isEnabled,
        isTrue,
      );
    });

    test('copyWith overrides only the given values', () {
      void sink(String _) {}
      final MyNetworkLoggerConfig config = const MyNetworkLoggerConfig()
          .copyWith(
            level: MyNetworkLogLevel.body,
            enabledInRelease: true,
            maxBodyCharacters: 5,
            redactedHeaders: <String>{'x'},
            sink: sink,
          );
      expect(config.level, MyNetworkLogLevel.body);
      expect(config.enabledInRelease, isTrue);
      expect(config.maxBodyCharacters, 5);
      expect(config.redactedHeaders, <String>{'x'});
      expect(config.sink, same(sink));
      expect(config.copyWith().level, MyNetworkLogLevel.body);
    });

    test('redacts the common credential headers by default', () {
      expect(
        const MyNetworkLoggerConfig().redactedHeaders,
        containsAll(<String>['authorization', 'cookie', 'x-api-key']),
      );
    });
  });

  test('a disabled logger installs no interceptor and logs nothing', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.off,
      (_, _) => jsonBody({}),
    );
    await client.send(_post, decoder: asMap);
    expect(logs, isEmpty);
    expect(client.dio.interceptors.length, 1, reason: 'only ImplyContentType');
  });

  test('basic logs the request and response lines only', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.basic,
      (_, _) => jsonBody({'ok': true}),
    );

    await client.send(_post, decoder: asMap);

    expect(logs, hasLength(2));
    expect(logs[0], '[dio] REQUEST POST https://api.test/login');
    expect(
      logs[1],
      matches(RegExp(r'^\[dio\] RESPONSE POST .*/login 200 \(\d+ms\)$')),
    );
  });

  test('headers level redacts sensitive headers', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.headers,
      (_, _) => jsonBody(
        {'ok': true},
        headers: <String, List<String>>{
          'set-cookie': <String>['sid=abc'],
        },
      ),
    );

    await client.send(_post, decoder: asMap);
    final String all = logs.join('\n');

    expect(all, contains('[dio] Request headers'));
    expect(all, contains('[dio] Response headers'));
    expect(all, contains('"X-Visible":"yes"'));
    expect(all, contains('"Authorization":"<redacted>"'));
    expect(all, contains('"X-Api-Key":"<redacted>"'));
    expect(all, contains('"set-cookie":"<redacted>"'));
    expect(all, isNot(contains('secret-token')));
    expect(all, isNot(contains('k-123')));
    expect(all, isNot(contains('sid=abc')));
    expect(all, isNot(contains('body')), reason: 'no bodies at this level');
  });

  test('passwords and secret query parameters are redacted', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.body,
      (_, _) => jsonBody({'ok': true}),
    );

    await client.send(
      const MyNetworkRequest(
        path: '/login',
        method: MyRequestMethod.post,
        query: <String, dynamic>{'access_token': 'q-secret', 'page': 2},
        body: <String, Object?>{
          'user': 'ann',
          'Password': 'hunter2',
          'nested': <String, Object?>{'client_secret': 'cs'},
        },
      ),
      decoder: asMap,
    );
    final String all = logs.join('\n');

    expect(all, contains('access_token=<redacted>'));
    expect(all, contains('page=2'));
    expect(all, contains('"user": "ann"'));
    expect(all, isNot(contains('q-secret')));
    expect(all, isNot(contains('hunter2')));
    expect(all, isNot(contains('"cs"')));
  });

  test('body level redacts sensitive keys in bodies', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.body,
      (_, _) => jsonBody({'refresh_token': 'r-secret', 'name': 'ann'}),
    );

    await client.send(_post, decoder: asMap);
    final String all = logs.join('\n');

    expect(all, contains('[dio] Request body'));
    expect(all, contains('"user": "ann"'));
    expect(all, contains('[dio] Response body'));
    expect(all, contains('"name": "ann"'));
    for (final String secret in <String>[
      'body-secret',
      'deep-secret',
      'r-secret',
      'secret-token',
    ]) {
      expect(all, isNot(contains(secret)));
    }
  });

  test('body level truncates long bodies at maxBodyCharacters', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.body,
      (_, _) => textBody('abcdefghijklmnopqrstuvwxyz'),
      maxBodyCharacters: 10,
    );

    await client.send<Object?>(
      const MyNetworkRequest(path: '/text'),
      decoder: (Object? raw) => raw,
    );

    expect(logs, contains('[dio] Request body: <empty>'));
    expect(logs, contains('[dio] Response body: abcdefghij...<truncated>'));
  });

  test('errors are logged with request headers and bodies', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.body,
      (RequestOptions o, _) =>
          throw DioException.connectionError(requestOptions: o, reason: 'down'),
    );

    await expectLater(
      client.send(_post, decoder: asMap),
      throwsA(isA<MyConnectionNetworkException>()),
    );

    final List<String> errorLogs = logs
        .skipWhile((String line) => !line.startsWith('[dio] ERROR'))
        .toList();
    expect(
      errorLogs.first,
      matches(RegExp(r'^\[dio\] ERROR POST https://api.test/login \(\d+ms\) ')),
    );
    expect(errorLogs.first, contains('connectionError'));
    expect(errorLogs, contains(startsWith('[dio] Request headers')));
    expect(errorLogs, contains(startsWith('[dio] Request body')));
    expect(errorLogs, contains('[dio] Error body: <empty>'));
    expect(logs.join('\n'), isNot(contains('secret')));
  });

  test('headers level logs request headers on error but no bodies', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.headers,
      (RequestOptions o, _) =>
          throw DioException.connectionError(requestOptions: o, reason: 'down'),
    );

    await expectLater(
      client.send(_post, decoder: asMap),
      throwsA(isA<MyConnectionNetworkException>()),
    );

    final List<String> errorLogs = logs
        .skipWhile((String line) => !line.startsWith('[dio] ERROR'))
        .toList();
    expect(errorLogs, hasLength(2));
    expect(errorLogs.last, startsWith('[dio] Request headers'));
  });

  test('a non-JSON-encodable body falls back to toString', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      MyNetworkLogLevel.body,
      (_, _) => jsonBody({}),
    );

    await client
        .send(
          const MyNetworkRequest(
            path: '/x',
            method: MyRequestMethod.put,
            body: <String, Object?>{'when': _Opaque()},
          ),
          decoder: asMap,
        )
        .catchError(
          // Dio itself may refuse to encode the body; only the log matters here.
          (Object _) => MyNetworkResponse<Map<String, Object?>>(
            data: const <String, Object?>{},
            statusCode: 0,
            headers: const <String, List<String>>{},
            rawData: null,
            request: const MyNetworkRequest(path: '/x'),
          ),
        );

    expect(logs, contains(contains('opaque')));
  });
}

final class _Opaque {
  const _Opaque();

  @override
  String toString() => 'opaque';
}
