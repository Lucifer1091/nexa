// ignore_for_file: avoid_print

import 'package:nexa_network/nexa_network.dart';

/// A user returned by the API.
final class User {
  const User({required this.id, required this.name});

  factory User.fromJson(Map<String, Object?> json) =>
      User(id: json['id']! as int, name: json['name']! as String);

  final int id;
  final String name;
}

/// Reads the signed-in user's access token, for example from secure storage.
final class SessionTokens implements TokenProvider {
  String? accessToken = 'secret';

  @override
  Future<String?> getToken() async => accessToken;
}

Future<void> main() async {
  final tokens = SessionTokens();
  final NetworkClient client = DioNetworkClient(
    config: NetworkConfig(
      baseUrl: 'https://api.example.com',
      tokenProvider: tokens,
      // Up to 3 attempts on connection errors, timeouts, 408, 429 and 5xx,
      // with exponential backoff and jitter.
      defaultRetryPolicy: RetryPolicy.standard,
      // Keeps cached responses of different users apart.
      cacheScope: () => tokens.accessToken,
      cacheStore: MemoryCacheStore(),
    ),
  );

  try {
    final response = await client.send(
      const NetworkRequest(
        path: '/users/me',
        requiresAuth: true,
        cachePolicy: CachePolicy.memory(ttl: Duration(minutes: 1)),
      ),
      decoder: (json) => User.fromJson(json! as Map<String, Object?>),
    );
    print('Hello, ${response.data.name}');

    final download = await client.download(
      const DownloadRequest(path: '/reports/latest.pdf'),
    );
    print('Saved ${download.bytesWritten} bytes to ${download.filePath}');
  } on NetworkException catch (error) {
    // NetworkException is sealed: switch over it to handle each case.
    final message = switch (error) {
      ConnectionNetworkException() => 'You are offline.',
      UnauthorizedNetworkException() => 'Please sign in again.',
      NotFoundNetworkException() => 'Not found.',
      _ => error.message,
    };
    print(message);
  }

  // On sign-out, forget cached responses.
  await client.clearCache();
}
