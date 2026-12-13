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

final MyNetworkClient client = MyDioNetworkClient(
  config: MyNetworkConfig(
    baseUrl: 'https://api.example.com',
    tokenProvider: tokens, // adds `Authorization: Bearer …`
    authRefreshStrategy: refresher, // on a 401: refreshed once, then retried
    defaultRetryPolicy: MyRetryPolicy.standard,
    cacheStore: MyMemoryCacheStore(),
    cacheScope: () => session.userId, // never share cached data between users
  ),
);

try {
  final response = await client.send(
    const MyNetworkRequest(
      path: '/users/me',
      requiresAuth: true,
      // An expired copy is still used if the network fails.
      cachePolicy: MyCachePolicy(ttl: Duration(minutes: 1), staleIfError: true),
    ),
    decoder: (json) => User.fromJson(json! as Map<String, Object?>),
  );
  print(response.data.name);
} on MyNetworkException catch (error) {
  switch (error) {
    case MyConnectionNetworkException():
      showOffline();
    case MyUnauthorizedNetworkException():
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
  const MyDownloadRequest(path: '/reports/latest.pdf'),
);
final bytes = await result.file.readAsBytes();
```

Call `client.clearCache()` when the user signs out.

### Highlights

- `MyNetworkClient` is an interface; `MyDioNetworkClient` implements it. Fake it
  in tests, or pass your own `Dio` to `MyDioNetworkClient`.
- `MyRetryPolicy`: attempts, exponential backoff with jitter, which methods,
  status codes and errors are retried. A server's `Retry-After` is honoured.
- Requests that get a 401 at the same time share one token refresh.
- Every failure is a `MyNetworkException`, including errors thrown by your
  token provider or interceptors.
- `MyNetworkInterceptor` hooks for requests, responses and errors.
- Logs redact auth headers, passwords and tokens in bodies and URLs.
- `MyJwtDecoder` (read claims and expiry) and `MyIPAddressService` (public IP
  lookup).

See [example/main.dart](example/main.dart).

## License

MIT. See [LICENSE](LICENSE).
