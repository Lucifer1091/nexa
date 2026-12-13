import 'network_request.dart';

const Object _unset = Object();

/// Decoded network response returned by the transport.
class MyNetworkResponse<T> {
  /// Creates a decoded response.
  const MyNetworkResponse({
    required this.data,
    required this.statusCode,
    required this.headers,
    required this.rawData,
    required this.request,
    this.isFromCache = false,
  });

  /// Decoded response payload.
  final T data;

  /// HTTP status code.
  final int statusCode;

  /// Response headers.
  final Map<String, List<String>> headers;

  /// Raw response payload before decoding.
  final Object? rawData;

  /// Request that produced the response.
  final MyNetworkRequest request;

  /// Indicates whether the response was served from a cache store.
  final bool isFromCache;

  /// Creates a copy with overridden values; `data` keeps its type.
  MyNetworkResponse<T> copyWith({
    T? data,
    int? statusCode,
    Map<String, List<String>>? headers,
    Object? rawData = _unset,
    MyNetworkRequest? request,
    bool? isFromCache,
  }) {
    return MyNetworkResponse<T>(
      data: data ?? this.data,
      statusCode: statusCode ?? this.statusCode,
      headers: headers ?? this.headers,
      rawData: identical(rawData, _unset) ? this.rawData : rawData,
      request: request ?? this.request,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}
