import 'network_exception.dart';
import 'network_request.dart';
import 'network_response.dart';

/// Cross-cutting hook for request, response, and error handling.
abstract class MyNetworkInterceptor {
  /// Creates an interceptor.
  const MyNetworkInterceptor();

  /// Called before the transport sends a request.
  Future<MyNetworkRequest> onRequest(MyNetworkRequest request) async => request;

  /// Called after a response has been decoded, including responses served
  /// from the cache.
  ///
  /// Return [response] itself or a copy built with
  /// [MyNetworkResponse.copyWith], which keeps the type of `data`.
  Future<MyNetworkResponse<T>> onResponse<T>(
    MyNetworkResponse<T> response,
  ) async => response;

  /// Called once before a request fails with [exception].
  ///
  /// Errors from token providers, connectivity probes, refresh strategies
  /// and other interceptors arrive here as an [MyUnknownNetworkException]
  /// whose `cause` is the original error.
  Future<void> onError(MyNetworkException exception) async {}
}
