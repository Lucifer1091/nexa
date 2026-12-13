import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

void main() {
  test('MyIPAddressException carries its message and cause', () {
    const MyIPAddressException e = MyIPAddressException('nope', cause: 1);
    expect(e.toString(), 'nope (1)');
    expect(const MyIPAddressException('nope').toString(), 'nope');
    expect(e.cause, 1);
  });

  test('the default service can be created without network access', () {
    expect(MyIPAddressService.new, returnsNormally);
  });

  group('with a fake transport', () {
    test('returns the trimmed address', () async {
      final (:client, :adapter) = makeClient((_, _) => textBody(' 1.2.3.4\n'));

      final String ip = await getIPAddress(networkClient: client);

      expect(ip, '1.2.3.4');
      expect(adapter.requests.single.uri.toString(), 'https://api64.ipify.org');
    });

    test('selects the endpoint for each IP version', () async {
      final (:client, :adapter) = makeClient((_, _) => textBody('::1'));
      final MyIPAddressService service = MyIPAddressService(
        networkClient: client,
      );

      await service.getIPAddress(version: MyIPAddressVersion.v4);
      await service.getIPAddress(version: MyIPAddressVersion.v6);
      await service.getIPAddress(version: MyIPAddressVersion.v64);

      expect(adapter.requests.map((r) => r.uri.host), <String>[
        'api4.ipify.org',
        'api6.ipify.org',
        'api64.ipify.org',
      ]);
    });

    test('converts non-string payloads and rejects empty ones', () async {
      final (:client, adapter: _) = makeClient(
        (_, int i) => i == 0 ? jsonBody(12345) : jsonBody(null),
      );
      final MyIPAddressService service = MyIPAddressService(
        networkClient: client,
      );

      expect(await service.getIPAddress(), '12345');
      await expectLater(
        service.getIPAddress(),
        throwsA(isA<MyIPAddressException>()),
      );
    });

    test(
      'throws MyIPAddressException with the network error as cause',
      () async {
        final (:client, adapter: _) = makeClient(
          (_, _) => textBody('down', status: 404),
        );

        await expectLater(
          getIPAddress(networkClient: client),
          throwsA(
            isA<MyIPAddressException>().having(
              (e) => e.cause,
              'cause',
              isA<MyNotFoundNetworkException>(),
            ),
          ),
        );
      },
    );

    test('non-network failures are handled the same way', () async {
      await expectLater(
        getIPAddress(networkClient: _ThrowingClient()),
        throwsA(
          isA<MyIPAddressException>().having(
            (e) => e.cause,
            'cause',
            isA<StateError>(),
          ),
        ),
      );
    });
  });
}

final class _ThrowingClient implements MyNetworkClient {
  @override
  Future<void> clearCache() async {}

  @override
  Future<MyDownloadResult> download(MyDownloadRequest request) =>
      throw UnimplementedError();

  @override
  Future<MyNetworkResponse<T>> send<T>(
    MyNetworkRequest request, {
    required MyNetworkResponseDecoder<T> decoder,
  }) async => throw StateError('boom');
}
