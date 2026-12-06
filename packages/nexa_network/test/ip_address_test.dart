import 'package:nexa_network/nexa_network.dart';
import 'package:test/test.dart';

import 'support/fakes.dart';

void main() {
  test('handleJSONResponse builds the status map', () {
    expect(handleJSONResponse(), {'status': false, 'ip_address': ''});
    expect(handleJSONResponse(status: true, value: '1.2.3.4'), {
      'status': true,
      'ip_address': '1.2.3.4',
    });
  });

  test('IPAddressException carries its message and cause', () {
    const IPAddressException e = IPAddressException('nope', cause: 1);
    expect(e.toString(), 'nope');
    expect(e.cause, 1);
  });

  test('the default service can be created without network access', () {
    expect(IPAddressService.new, returnsNormally);
  });

  group('with a fake transport', () {
    test('returns the trimmed address as a string by default', () async {
      final (:client, :adapter) = makeClient((_, _) => textBody(' 1.2.3.4\n'));

      final Object ip = await getIPAddress(networkClient: client);

      expect(ip, '1.2.3.4');
      expect(adapter.requests.single.uri.toString(), 'https://api64.ipify.org');
    });

    test('selects the endpoint for each IP version', () async {
      final (:client, :adapter) = makeClient((_, _) => textBody('::1'));
      final IPAddressService service = IPAddressService(networkClient: client);

      await service.getIPAddress(ipAddressVersion: IPAddressVersion.v4);
      await service.getIPAddress(ipAddressVersion: IPAddressVersion.v6);
      await service.getIPAddress(ipAddressVersion: IPAddressVersion.v64);

      expect(adapter.requests.map((r) => r.uri.host), <String>[
        'api4.ipify.org',
        'api6.ipify.org',
        'api64.ipify.org',
      ]);
    });

    test('wraps the address in a map for the json format', () async {
      final (:client, adapter: _) = makeClient((_, _) => textBody('1.2.3.4'));

      final Object result = await getIPAddress(
        networkClient: client,
        ipAddressFormat: IPAddressFormat.json,
      );

      expect(result, {'status': true, 'ip_address': '1.2.3.4'});
    });

    test('converts non-string and empty payloads', () async {
      final (:client, adapter: _) = makeClient(
        (_, int i) => i == 0 ? jsonBody(12345) : jsonBody(null),
      );
      final IPAddressService service = IPAddressService(networkClient: client);

      expect(await service.getIPAddress(), '12345');
      expect(await service.getIPAddress(), '');
    });

    test(
      'throws IPAddressException with the cause for the string format',
      () async {
        final (:client, adapter: _) = makeClient(
          (_, _) => textBody('down', status: 404),
        );

        await expectLater(
          getIPAddress(networkClient: client, defaultErrorMessage: 'no ip'),
          throwsA(
            isA<IPAddressException>()
                .having((e) => e.message, 'message', 'no ip')
                .having(
                  (e) => e.cause,
                  'cause',
                  isA<NotFoundNetworkException>(),
                ),
          ),
        );
      },
    );

    test('returns a failure map for the json format', () async {
      final (:client, adapter: _) = makeClient(
        (_, _) => textBody('down', status: 404),
      );

      final Object result = await getIPAddress(
        networkClient: client,
        ipAddressFormat: IPAddressFormat.json,
        defaultErrorMessage: 'no ip',
      );

      expect(result, {'status': false, 'ip_address': 'no ip'});
    });

    test('non-network failures are handled the same way', () async {
      final _ThrowingClient client = _ThrowingClient();

      await expectLater(
        getIPAddress(networkClient: client),
        throwsA(
          isA<IPAddressException>().having(
            (e) => e.cause,
            'cause',
            isA<StateError>(),
          ),
        ),
      );
      expect(
        await getIPAddress(
          networkClient: client,
          ipAddressFormat: IPAddressFormat.json,
        ),
        {'status': false, 'ip_address': 'Not able to find the IP Address.'},
      );
    });
  });
}

final class _ThrowingClient implements NetworkClient {
  @override
  Future<void> clearCache() async {}

  @override
  Future<DownloadResult> download(DownloadRequest request) =>
      throw UnimplementedError();

  @override
  Future<NetworkResponse<T>> send<T>(
    NetworkRequest request, {
    required NetworkResponseDecoder<T> decoder,
  }) async => throw StateError('boom');
}
