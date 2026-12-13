@TestOn('browser')
library;

import 'package:dio/dio.dart';
import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

final List<int> _payload = List<int>.generate(512, (int i) => i % 256);

void main() {
  test(
    'downloads into an in-memory file named by content-disposition',
    () async {
      final List<(int, int)> progress = <(int, int)>[];
      final (:client, :adapter) = makeClient(
        (_, _) => bytesBody(
          _payload,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>['application/pdf'],
            'content-disposition': <String>[
              'attachment; filename="report.pdf"',
            ],
          },
        ),
      );

      final MyDownloadResult result = await client.download(
        MyDownloadRequest(
          path: '/files/123',
          onReceiveProgress: (int count, int total) =>
              progress.add((count, total)),
        ),
      );

      expect(result.filePath, isNull);
      expect(result.statusCode, 200);
      expect(result.bytesWritten, _payload.length);
      expect(result.mimeType, 'application/pdf');
      expect(result.file.name, 'report.pdf');
      expect(result.file.mimeType, 'application/pdf');
      expect(await result.file.readAsBytes(), _payload);
      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.responseType, ResponseType.bytes);
    },
  );

  test('decodes RFC 5987 file names', () async {
    final (:client, adapter: _) = makeClient(
      (_, _) => bytesBody(
        _payload,
        headers: <String, List<String>>{
          'content-disposition': <String>[
            "attachment; filename*=UTF-8''r%C3%A9sum%C3%A9.txt",
          ],
        },
      ),
    );

    final MyDownloadResult result = await client.download(
      const MyDownloadRequest(path: '/f'),
    );
    expect(result.file.name, 'résumé.txt');
  });

  test('accepts unquoted file names', () async {
    final (:client, adapter: _) = makeClient(
      (_, _) => bytesBody(
        _payload,
        headers: <String, List<String>>{
          'content-disposition': <String>['attachment; filename=plain.csv'],
        },
      ),
    );

    final MyDownloadResult result = await client.download(
      const MyDownloadRequest(path: '/f'),
    );
    expect(result.file.name, 'plain.csv');
  });

  test('falls back to the URL file name', () async {
    final (:client, adapter: _) = makeClient((_, _) => bytesBody(_payload));

    final MyDownloadResult result = await client.download(
      const MyDownloadRequest(path: '/files/data.json?x=1'),
    );
    expect(result.file.name, 'data.json');
  });

  test('a 401 refreshes the token and retries', () async {
    final FakeTokens tokens = FakeTokens();
    final FakeRefresh refresh = FakeRefresh(tokens);
    final (:client, :adapter) = makeClient(
      (RequestOptions o, _) => o.headers['Authorization'] == 'Bearer new'
          ? bytesBody(_payload)
          : bytesBody(<int>[], status: 401),
      tokenProvider: tokens,
      authRefreshStrategy: refresh,
    );

    final MyDownloadResult result = await client.download(
      const MyDownloadRequest(path: '/f', requiresAuth: true),
    );

    expect(refresh.calls, 1);
    expect(adapter.requests, hasLength(2));
    expect(result.bytesWritten, _payload.length);
  });

  test('a failed response maps to a MyNetworkException', () async {
    final (:client, adapter: _) = makeClient(
      (_, _) => bytesBody(<int>[], status: 404),
    );

    await expectLater(
      client.download(const MyDownloadRequest(path: '/f')),
      throwsA(isA<MyNotFoundNetworkException>()),
    );
  });
}
