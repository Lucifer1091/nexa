import '../core/network_client.dart';
import '../core/network_config.dart';
import '../core/network_request.dart';
import '../dio/dio_network_client.dart';

/// IP protocol endpoint to use when resolving the public address.
enum MyIPAddressVersion {
  /// Resolve through the IPv4-only endpoint.
  v4,

  /// Resolve through the IPv6-only endpoint.
  v6,

  /// Resolve through the dual-stack endpoint, which returns IPv6 when the
  /// device has it and IPv4 otherwise.
  v64,
}

/// Thrown when the public IP address can't be found.
class MyIPAddressException implements Exception {
  /// Creates an IP address lookup exception.
  const MyIPAddressException(this.message, {this.cause});

  /// Human-readable error message.
  final String message;

  /// The original failure, usually a `MyNetworkException`.
  final Object? cause;

  @override
  String toString() => cause == null ? message : '$message ($cause)';
}

/// Looks up the device's public IP address with the ipify API.
///
/// ```dart
/// final String ip = await MyIPAddressService().getIPAddress();
/// ```
class MyIPAddressService {
  /// Creates an IP address service. Pass [networkClient] to share your
  /// client's configuration, or a fake in tests.
  MyIPAddressService({MyNetworkClient? networkClient})
    : _networkClient =
          networkClient ?? MyDioNetworkClient(config: const MyNetworkConfig());

  final MyNetworkClient _networkClient;

  /// Returns the public IP address, such as `203.0.113.7`.
  ///
  /// Throws an [MyIPAddressException] when the lookup fails or the response is
  /// empty.
  Future<String> getIPAddress({
    MyIPAddressVersion version = MyIPAddressVersion.v64,
  }) async {
    final String address;
    try {
      address = (await _networkClient.send<String>(
        MyNetworkRequest(path: _urlFor(version)),
        decoder: (Object? rawData) => '${rawData ?? ''}'.trim(),
      )).data;
    } catch (error) {
      throw MyIPAddressException('Could not get the IP address', cause: error);
    }
    if (address.isEmpty) {
      throw const MyIPAddressException('The IP address response was empty');
    }
    return address;
  }
}

/// Returns the public IP address; see [MyIPAddressService.getIPAddress].
Future<String> getIPAddress({
  MyIPAddressVersion version = MyIPAddressVersion.v64,
  MyNetworkClient? networkClient,
}) {
  return MyIPAddressService(networkClient: networkClient)
      .getIPAddress(version: version);
}

String _urlFor(MyIPAddressVersion version) {
  return switch (version) {
    MyIPAddressVersion.v64 => 'https://api64.ipify.org',
    MyIPAddressVersion.v4 => 'https://api4.ipify.org',
    MyIPAddressVersion.v6 => 'https://api6.ipify.org',
  };
}
