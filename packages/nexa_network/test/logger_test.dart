import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

FakeClient _logged(
  List<String> logs,
  LogLevel level,
  FakeHandler handler, {
  int maxBodyCharacters = 2048,
}) => makeClient(
  handler,
  retryPolicy: RetryPolicy.none,
  tokenProvider: FakeTokens('secret-token'),
  loggerConfig: NetworkLoggerConfig(
    level: level,
    sink: logs.add,
    maxBodyCharacters: maxBodyCharacters,
  ),
);

const NetworkRequest _post = NetworkRequest(
  path: '/login',
  method: RequestMethod.post,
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
  group('NetworkLoggerConfig', () {
    test('is off by default and when the level is off', () {
      expect(const NetworkLoggerConfig().isEnabled, isFalse);
      expect(
        const NetworkLoggerConfig(enabledInRelease: true).isEnabled,
        isFalse,
      );
    });

    test('is on in debug builds (tests run with asserts)', () {
      expect(
        const NetworkLoggerConfig(level: LogLevel.basic).isEnabled,
        isTrue,
      );
      expect(
        const NetworkLoggerConfig(
          level: LogLevel.basic,
          enabledInRelease: true,
        ).isEnabled,
        isTrue,
      );
    });

    test('copyWith overrides only the given values', () {
      void sink(String _) {}
      final NetworkLoggerConfig config = const NetworkLoggerConfig().copyWith(
        level: LogLevel.body,
        enabledInRelease: true,
        maxBodyCharacters: 5,
        redactedHeaders: <String>{'x'},
        sink: sink,
      );
      expect(config.level, LogLevel.body);
      expect(config.enabledInRelease, isTrue);
      expect(config.maxBodyCharacters, 5);
      expect(config.redactedHeaders, <String>{'x'});
      expect(config.sink, same(sink));
      expect(config.copyWith().level, LogLevel.body);
    });

    test('redacts the common credential headers by default', () {
      expect(
        const NetworkLoggerConfig().redactedHeaders,
        containsAll(<String>['authorization', 'cookie', 'x-api-key']),
      );
    });
  });

  test('a disabled logger installs no interceptor and logs nothing', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      LogLevel.off,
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
      LogLevel.basic,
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
      LogLevel.headers,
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

  test('body level redacts sensitive keys in bodies', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      LogLevel.body,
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
      LogLevel.body,
      (_, _) => textBody('abcdefghijklmnopqrstuvwxyz'),
      maxBodyCharacters: 10,
    );

    await client.send<Object?>(
      const NetworkRequest(path: '/text'),
      decoder: (Object? raw) => raw,
    );

    expect(logs, contains('[dio] Request body: <empty>'));
    expect(logs, contains('[dio] Response body: abcdefghij...<truncated>'));
  });

  test('errors are logged with request headers and bodies', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = _logged(
      logs,
      LogLevel.body,
      (RequestOptions o, _) =>
          throw DioException.connectionError(requestOptions: o, reason: 'down'),
    );

    await expectLater(
      client.send(_post, decoder: asMap),
      throwsA(isA<ConnectionNetworkException>()),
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
      LogLevel.headers,
      (RequestOptions o, _) =>
          throw DioException.connectionError(requestOptions: o, reason: 'down'),
    );

    await expectLater(
      client.send(_post, decoder: asMap),
      throwsA(isA<ConnectionNetworkException>()),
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
      LogLevel.body,
      (_, _) => jsonBody({}),
    );

    await client
        .send(
          const NetworkRequest(
            path: '/x',
            method: RequestMethod.put,
            body: <String, Object?>{'when': _Opaque()},
          ),
          decoder: asMap,
        )
        .catchError(
          // Dio itself may refuse to encode the body; only the log matters here.
          (Object _) => NetworkResponse<Map<String, Object?>>(
            data: const <String, Object?>{},
            statusCode: 0,
            headers: const <String, List<String>>{},
            rawData: null,
            request: const NetworkRequest(path: '/x'),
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
