import 'dart:async';

/// Converts raw transport payloads into typed models.
typedef NetworkResponseDecoder<T> = FutureOr<T> Function(Object? rawData);
