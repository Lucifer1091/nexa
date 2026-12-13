import 'dart:async';

/// Converts raw transport payloads into typed models.
typedef MyNetworkResponseDecoder<T> = FutureOr<T> Function(Object? rawData);
