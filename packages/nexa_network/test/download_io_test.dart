@TestOn('vm')
library;

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/fakes.dart';

final List<int> _payload = List<int>.generate(4096, (int i) => i % 256);

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('nexa_network_download_test_');
  });

  tearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  String target([String name = 'file.bin']) => p.join(dir.path, name);

  List<String> leftovers() =>
      dir
          .listSync(recursive: true)
          .map((FileSystemEntity e) => p.relative(e.path, from: dir.path))
          .toList()
        ..sort();

  test('downloads to savePath and reports metadata and progress', () async {
    final List<(int, int)> progress = <(int, int)>[];
    final (:client, :adapter) = makeClient(
      (_, _) => bytesBody(
        _payload,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['image/png; charset=binary'],
        },
      ),
    );

    final MyDownloadResult result = await client.download(
      MyDownloadRequest(
        path: '/files/report.png',
        savePath: target('nested/out.png'),
        query: const <String, dynamic>{'v': 2},
        extra: const <String, Object?>{'tag': 't'},
        onReceiveProgress: (int count, int total) =>
            progress.add((count, total)),
      ),
    );

    expect(result.statusCode, 200);
    expect(result.filePath, target('nested/out.png'));
    expect(result.bytesWritten, _payload.length);
    expect(result.contentLength, _payload.length);
    expect(result.mimeType, 'image/png');
    expect(result.file.mimeType, 'image/png');
    expect(result.request.extra, <String, Object?>{'tag': 't'});
    expect(await result.file.readAsBytes(), _payload);
    expect(await File(target('nested/out.png')).readAsBytes(), _payload);
    expect(progress, isNotEmpty);
    expect(progress.last, (_payload.length, _payload.length));
    expect(
      adapter.requests.single.uri.toString(),
      'https://api.test/files/report.png?v=2',
    );
    expect(leftovers(), <String>['nested', 'nested/out.png']);
  });

  test(
    'without savePath it writes to a temp file named after the URL',
    () async {
      final (:client, adapter: _) = makeClient((_, _) => bytesBody(_payload));

      final MyDownloadResult result = await client.download(
        const MyDownloadRequest(path: 'https://cdn.test/a/archive.zip'),
      );
      addTearDown(() => File(result.filePath!).parent.delete(recursive: true));

      expect(p.basename(result.filePath!), 'archive.zip');
      expect(await File(result.filePath!).length(), _payload.length);
      expect(result.file.name, 'archive.zip');
    },
  );

  test('without savePath it uses the Content-Disposition name', () async {
    final (:client, adapter: _) = makeClient(
      (_, _) => bytesBody(
        _payload,
        headers: <String, List<String>>{
          'content-disposition': <String>['attachment; filename="report.pdf"'],
        },
      ),
    );

    final MyDownloadResult result = await client.download(
      const MyDownloadRequest(path: 'https://cdn.test/files/1234'),
    );
    addTearDown(() => File(result.filePath!).parent.delete(recursive: true));

    expect(p.basename(result.filePath!), 'report.pdf');
    expect(result.file.name, 'report.pdf');
  });

  test('a Content-Disposition name cannot leave the download folder', () async {
    final (:client, adapter: _) = makeClient(
      (_, _) => bytesBody(
        _payload,
        headers: <String, List<String>>{
          'content-disposition': <String>[
            'attachment; filename="../../evil.sh"',
          ],
        },
      ),
    );

    final MyDownloadResult result = await client.download(
      const MyDownloadRequest(path: 'https://cdn.test/files/x.bin'),
    );
    final Directory folder = File(result.filePath!).parent;
    addTearDown(() => folder.delete(recursive: true));

    expect(p.basename(result.filePath!), 'evil.sh');
    expect(p.dirname(folder.path), Directory.systemTemp.path);
  });

  test('a failed download without savePath leaves nothing behind', () async {
    List<String> ours() =>
        Directory.systemTemp
            .listSync()
            .map((FileSystemEntity e) => p.basename(e.path))
            .where((String name) => name.startsWith('nexa_download_'))
            .toList()
          ..sort();
    final List<String> before = ours();
    final (:client, adapter: _) = makeClient(
      (_, _) => bytesBody(_payload, status: 404),
    );

    await expectLater(
      client.download(const MyDownloadRequest(path: 'https://cdn.test/x.bin')),
      throwsA(isA<MyNotFoundNetworkException>()),
    );
    expect(ours(), before);
  });

  test('replaces an existing file and leaves no backup', () async {
    await File(target()).writeAsString('old');
    final (:client, adapter: _) = makeClient((_, _) => bytesBody(_payload));

    await client.download(MyDownloadRequest(path: '/f', savePath: target()));

    expect(await File(target()).readAsBytes(), _payload);
    expect(leftovers(), <String>['file.bin']);
  });

  test('refuses to overwrite when overwriteExisting is false', () async {
    await File(target()).writeAsString('old');
    final RecordingInterceptor interceptor = RecordingInterceptor(
      'a',
      <String>[],
    );
    final (:client, :adapter) = makeClient(
      (_, _) => bytesBody(_payload),
      interceptors: <MyNetworkInterceptor>[interceptor],
    );

    await expectLater(
      client.download(
        MyDownloadRequest(
          path: '/f',
          savePath: target(),
          overwriteExisting: false,
        ),
      ),
      throwsA(isA<MyStorageNetworkException>()),
    );
    expect(adapter.requests, isEmpty);
    expect(await File(target()).readAsString(), 'old');
    expect(interceptor.errors.single, isA<MyStorageNetworkException>());
  });

  test('a 401 refreshes the token and retries with the new one', () async {
    final FakeTokens tokens = FakeTokens();
    final FakeRefresh refresh = FakeRefresh(tokens);
    final (:client, :adapter) = makeClient(
      (RequestOptions o, _) => o.headers['Authorization'] == 'Bearer new'
          ? bytesBody(_payload)
          : bytesBody(<int>[1, 2, 3], status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
      retryPolicy: MyRetryPolicy.none,
    );

    final MyDownloadResult result = await client.download(
      MyDownloadRequest(path: '/f', savePath: target(), requiresAuth: true),
    );

    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(2));
    expect(adapter.requests.first.headers['Authorization'], 'Bearer old');
    expect(result.bytesWritten, _payload.length);
    expect(leftovers(), <String>['file.bin']);
  });

  test('a 401 with a failing refresh is reported', () async {
    final FakeTokens tokens = FakeTokens();
    final FakeRefresh refresh = FakeRefresh(tokens, succeeds: false);
    final (:client, :adapter) = makeClient(
      (_, _) => bytesBody(<int>[1], status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
    );

    await expectLater(
      client.download(
        MyDownloadRequest(path: '/f', savePath: target(), requiresAuth: true),
      ),
      throwsA(isA<MyUnauthorizedNetworkException>()),
    );
    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(1));
    expect(leftovers(), isEmpty);
  });

  test('a failed response leaves no partial file behind', () async {
    final RecordingInterceptor interceptor = RecordingInterceptor(
      'a',
      <String>[],
    );
    final (:client, :adapter) = makeClient(
      (_, _) => bytesBody(<int>[1, 2, 3], status: 500),
      interceptors: <MyNetworkInterceptor>[interceptor],
    );

    await expectLater(
      client.download(MyDownloadRequest(path: '/f', savePath: target())),
      throwsA(isA<MyServerNetworkException>()),
    );
    expect(adapter.requests, hasLength(3), reason: 'GET 500 is retried');
    expect(leftovers(), isEmpty);
    expect(interceptor.errors.single, isA<MyServerNetworkException>());
  });

  test('a transient failure is retried and then succeeds', () async {
    final (:client, :adapter) = makeClient(
      (RequestOptions o, int i) => i == 0
          ? throw DioException.connectionError(requestOptions: o, reason: 'x')
          : bytesBody(_payload),
    );

    final MyDownloadResult result = await client.download(
      MyDownloadRequest(path: '/f', savePath: target()),
    );

    expect(adapter.requests, hasLength(2));
    expect(result.bytesWritten, _payload.length);
    expect(leftovers(), <String>['file.bin']);
  });

  test(
    'a transport error leaves no partial file and keeps the old one',
    () async {
      await File(target()).writeAsString('old');
      final (:client, adapter: _) = makeClient(
        (RequestOptions o, _) =>
            throw DioException.connectionError(requestOptions: o, reason: 'x'),
        retryPolicy: MyRetryPolicy.none,
      );

      await expectLater(
        client.download(MyDownloadRequest(path: '/f', savePath: target())),
        throwsA(isA<MyConnectionNetworkException>()),
      );
      expect(leftovers(), <String>['file.bin']);
      expect(await File(target()).readAsString(), 'old');
    },
  );

  test('a file system error maps to MyStorageNetworkException', () async {
    final (:client, adapter: _) = makeClient(
      (_, _) => throw const FileSystemException('disk full'),
      retryPolicy: MyRetryPolicy.none,
    );

    await expectLater(
      client.download(MyDownloadRequest(path: '/f', savePath: target())),
      throwsA(
        isA<MyStorageNetworkException>().having(
          (e) => e.message,
          'message',
          'disk full',
        ),
      ),
    );
  });

  test('an unwritable destination maps to MyStorageNetworkException', () async {
    // A regular file where a directory is needed.
    await File(target('blocker')).writeAsString('x');
    final (:client, :adapter) = makeClient((_, _) => bytesBody(_payload));

    await expectLater(
      client.download(
        MyDownloadRequest(path: '/f', savePath: target('blocker/sub/out.bin')),
      ),
      throwsA(isA<MyStorageNetworkException>()),
    );
    expect(adapter.requests, isEmpty);
  });

  test('offline downloads fail without dispatching', () async {
    final (:client, :adapter) = makeClient(
      (_, _) => bytesBody(_payload),
      connectivityProbe: FakeProbe(false),
    );

    await expectLater(
      client.download(MyDownloadRequest(path: '/f', savePath: target())),
      throwsA(isA<MyConnectionNetworkException>()),
    );
    expect(adapter.requests, isEmpty);
  });

  test('a cancelled download maps to MyCancelledNetworkException', () async {
    final MyDioCancelToken token = MyDioCancelToken()..cancel();
    final (:client, adapter: _) = makeClient((_, _) => bytesBody(_payload));

    await expectLater(
      client.download(
        MyDownloadRequest(path: '/f', savePath: target(), cancelToken: token),
      ),
      throwsA(isA<MyCancelledNetworkException>()),
    );
    expect(leftovers(), isEmpty);
  });

  test('request interceptors apply to downloads', () async {
    final (:client, :adapter) = makeClient(
      (_, _) => bytesBody(_payload),
      interceptors: <MyNetworkInterceptor>[
        RecordingInterceptor(
          'a',
          <String>[],
          onRequestHook: (MyNetworkRequest r) => r.copyWith(
            path: '/signed',
            headers: <String, String>{'X-Sig': 'abc'},
          ),
        ),
      ],
    );

    final MyDownloadResult result = await client.download(
      MyDownloadRequest(path: '/f', savePath: target()),
    );

    expect(adapter.requests.single.path, '/signed');
    expect(adapter.requests.single.headers['X-Sig'], 'abc');
    expect(result.request.path, '/signed');
    expect(result.request.extra, isEmpty, reason: 'internal keys removed');
  });

  test('download bodies are omitted from body logs', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = makeClient(
      (_, _) => bytesBody(_payload),
      loggerConfig: MyNetworkLoggerConfig(
        level: MyNetworkLogLevel.body,
        sink: logs.add,
      ),
    );

    await client.download(MyDownloadRequest(path: '/f', savePath: target()));

    expect(logs, contains('[dio] Response body: <download body omitted>'));
  });

  test('download error bodies are omitted from body logs', () async {
    final List<String> logs = <String>[];
    final (:client, adapter: _) = makeClient(
      (RequestOptions o, _) =>
          throw DioException.connectionError(requestOptions: o, reason: 'x'),
      retryPolicy: MyRetryPolicy.none,
      loggerConfig: MyNetworkLoggerConfig(
        level: MyNetworkLogLevel.body,
        sink: logs.add,
      ),
    );

    await expectLater(
      client.download(MyDownloadRequest(path: '/f', savePath: target())),
      throwsA(isA<MyConnectionNetworkException>()),
    );

    expect(logs, contains('[dio] Error body: <download body omitted>'));
  });

  group('MyDownloadRequest.copyWith', () {
    test('keeps values unless overridden and can clear savePath', () {
      final MyDioCancelToken token = MyDioCancelToken();
      void onProgress(int a, int b) {}
      const MyDownloadRequest original = MyDownloadRequest(
        path: '/a',
        savePath: '/tmp/a',
      );
      final MyDownloadRequest copy = original.copyWith(
        path: '/b',
        query: <String, dynamic>{'q': 1},
        headers: <String, String>{'h': 'v'},
        timeout: const Duration(seconds: 1),
        requiresAuth: true,
        retryPolicy: MyRetryPolicy.none,
        cancelToken: token,
        extra: <String, Object?>{'e': 1},
        onReceiveProgress: onProgress,
        overwriteExisting: false,
      );
      expect(copy.path, '/b');
      expect(copy.savePath, '/tmp/a');
      expect(copy.query, <String, dynamic>{'q': 1});
      expect(copy.headers, <String, String>{'h': 'v'});
      expect(copy.timeout, const Duration(seconds: 1));
      expect(copy.requiresAuth, isTrue);
      expect(copy.retryPolicy, MyRetryPolicy.none);
      expect(copy.cancelToken, same(token));
      expect(copy.extra, <String, Object?>{'e': 1});
      expect(copy.onReceiveProgress, same(onProgress));
      expect(copy.overwriteExisting, isFalse);
      expect(original.copyWith(savePath: null).savePath, isNull);
      expect(original.copyWith(savePath: '/c').savePath, '/c');
    });
  });

  test('a custom delegate can wrap the platform default', () async {
    final _RecordingDelegate delegate = _RecordingDelegate(
      createDioDownloadDelegate(),
    );
    final (:client, adapter: _) = makeClient(
      (_, _) => bytesBody(_payload),
      downloadDelegate: delegate,
    );

    final MyDownloadResult result = await client.download(
      MyDownloadRequest(path: '/files/a.bin', savePath: target('a.bin')),
    );

    expect(await File(target('a.bin')).readAsBytes(), _payload);
    expect(result.bytesWritten, _payload.length);
    // Each attempt clears leftovers of the previous one before dispatching.
    expect(delegate.calls, <String>[
      'prepare',
      'cleanup',
      'dispatch',
      'finalize',
    ]);
  });
}

/// Forwards to [inner] and records each step. Written against the public
/// `package:nexa_network/nexa_network.dart` API only.
final class _RecordingDelegate implements MyDioDownloadDelegate {
  _RecordingDelegate(this.inner);

  final MyDioDownloadDelegate inner;
  final List<String> calls = <String>[];

  @override
  Future<MyPreparedDownload> prepare({
    required MyDownloadRequest request,
    required MyNetworkRequest networkRequest,
  }) {
    calls.add('prepare');
    return inner.prepare(request: request, networkRequest: networkRequest);
  }

  @override
  Future<Response<dynamic>> dispatch({
    required Dio dio,
    required MyNetworkRequest request,
    required MyPreparedDownload preparedDownload,
    required Map<String, String> headers,
    required CancelToken? cancelToken,
    required Duration timeout,
  }) {
    calls.add('dispatch');
    return inner.dispatch(
      dio: dio,
      request: request,
      preparedDownload: preparedDownload,
      headers: headers,
      cancelToken: cancelToken,
      timeout: timeout,
    );
  }

  @override
  Future<MyDownloadArtifact> finalize({
    required MyDownloadRequest request,
    required MyNetworkRequest networkRequest,
    required MyPreparedDownload preparedDownload,
    required Response<dynamic> response,
  }) {
    calls.add('finalize');
    return inner.finalize(
      request: request,
      networkRequest: networkRequest,
      preparedDownload: preparedDownload,
      response: response,
    );
  }

  @override
  Future<void> cleanup({
    required MyPreparedDownload preparedDownload,
    required MyNetworkRequest networkRequest,
    bool bestEffort = false,
  }) {
    calls.add('cleanup');
    return inner.cleanup(
      preparedDownload: preparedDownload,
      networkRequest: networkRequest,
      bestEffort: bestEffort,
    );
  }

  @override
  bool isStorageError(Object? error) => inner.isStorageError(error);

  @override
  String? storageErrorMessage(Object? error) =>
      inner.storageErrorMessage(error);
}
