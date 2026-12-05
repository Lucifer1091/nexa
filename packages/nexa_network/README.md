# nexa_network

A typed HTTP client for Dart and Flutter, built on Dio: auth tokens with
automatic refresh, retries with backoff, response caching per user,
downloads on every platform, and a sealed exception type you can switch on.
Pure Dart, so it also runs on the server and in tests without Flutter.

Part of the [nexa](https://pub.dev/packages/nexa) family.

## Install

```sh
dart pub add nexa_network
```

## Usage

```dart
import 'package:nexa_network/nexa_network.dart';

final NetworkClient client = DioNetworkClient(
  config: NetworkConfig(
    baseUrl: 'https://api.example.com',
    tokenProvider: tokens, // adds `Authorization: Bearer …`
    authRefreshStrategy: refresher, // called once on a 401, then retried
    defaultRetryPolicy: RetryPolicy.standard,
    cacheStore: MemoryCacheStore(),
    cacheScope: () => session.userId, // never share cached data between users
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
  print(response.data.name);
} on NetworkException catch (error) {
  switch (error) {
    case ConnectionNetworkException():
      showOffline();
    case UnauthorizedNetworkException():
      signOut();
    default:
      showError(error.message);
  }
}
```

Downloads write to disk on native platforms and stay in memory on the web;
either way you get a `MyPickedFile`:

```dart
final result = await client.download(
  const DownloadRequest(path: '/reports/latest.pdf'),
);
final bytes = await result.file.readAsBytes();
```

Call `client.clearCache()` when the user signs out.

### Highlights

- `NetworkClient` is an interface; `DioNetworkClient` implements it. Fake it
  in tests, or pass your own `Dio` to `DioNetworkClient`.
- `RetryPolicy`: attempts, exponential backoff with jitter, which methods,
  status codes and errors are retried.
- `NetworkInterceptor` hooks for requests, responses and errors.
- `JwtDecoder` (read claims and expiry) and `IPAddressService` (public IP
  lookup).

See [example/main.dart](example/main.dart).

## License

MIT. See [LICENSE](LICENSE).
