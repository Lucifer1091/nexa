import 'network_request.dart';

/// Base type for all transport-independent network failures.
sealed class MyNetworkException implements Exception {
  /// Creates a network exception.
  const MyNetworkException({
    required this.message,
    required this.request,
    this.statusCode,
    this.responseBody,
    this.headers = const <String, List<String>>{},
    this.cause,
    this.stackTrace,
  });

  /// Creates a connectivity exception.
  factory MyNetworkException.connection({
    required String message,
    required MyNetworkRequest request,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyConnectionNetworkException(
      message: message,
      request: request,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a timeout exception.
  factory MyNetworkException.timeout({
    required String message,
    required MyNetworkRequest request,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyTimeoutNetworkException(
      message: message,
      request: request,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a cancellation exception.
  factory MyNetworkException.cancelled({
    required String message,
    required MyNetworkRequest request,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyCancelledNetworkException(
      message: message,
      request: request,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates an unauthorized exception.
  factory MyNetworkException.unauthorized({
    required String message,
    required MyNetworkRequest request,
    int statusCode = 401,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyUnauthorizedNetworkException(
      message: message,
      request: request,
      statusCode: statusCode,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a forbidden exception.
  factory MyNetworkException.forbidden({
    required String message,
    required MyNetworkRequest request,
    int statusCode = 403,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyForbiddenNetworkException(
      message: message,
      request: request,
      statusCode: statusCode,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a not-found exception.
  factory MyNetworkException.notFound({
    required String message,
    required MyNetworkRequest request,
    int statusCode = 404,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyNotFoundNetworkException(
      message: message,
      request: request,
      statusCode: statusCode,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a validation exception.
  factory MyNetworkException.validation({
    required String message,
    required MyNetworkRequest request,
    required int statusCode,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyValidationNetworkException(
      message: message,
      request: request,
      statusCode: statusCode,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a rate-limited exception.
  factory MyNetworkException.rateLimited({
    required String message,
    required MyNetworkRequest request,
    int statusCode = 429,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyRateLimitedNetworkException(
      message: message,
      request: request,
      statusCode: statusCode,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a server exception.
  factory MyNetworkException.server({
    required String message,
    required MyNetworkRequest request,
    required int statusCode,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyServerNetworkException(
      message: message,
      request: request,
      statusCode: statusCode,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a parsing exception.
  factory MyNetworkException.parsing({
    required String message,
    required MyNetworkRequest request,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyParsingNetworkException(
      message: message,
      request: request,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates a storage exception.
  factory MyNetworkException.storage({
    required String message,
    required MyNetworkRequest request,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyStorageNetworkException(
      message: message,
      request: request,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Creates an unknown exception.
  factory MyNetworkException.unknown({
    required String message,
    required MyNetworkRequest request,
    int? statusCode,
    Object? responseBody,
    Map<String, List<String>> headers = const <String, List<String>>{},
    Object? cause,
    StackTrace? stackTrace,
  }) {
    return MyUnknownNetworkException(
      message: message,
      request: request,
      statusCode: statusCode,
      responseBody: responseBody,
      headers: headers,
      cause: cause,
      stackTrace: stackTrace,
    );
  }

  /// Human-readable explanation of the failure.
  final String message;

  /// Request that produced the failure.
  final MyNetworkRequest request;

  /// HTTP status code when available.
  final int? statusCode;

  /// Raw response body or transport payload associated with the failure.
  final Object? responseBody;

  /// Response headers when available.
  final Map<String, List<String>> headers;

  /// Underlying transport or decoding error.
  final Object? cause;

  /// Stack trace captured for the failure.
  final StackTrace? stackTrace;

  /// Describes the failure and the request it belongs to, for example
  /// `MyNotFoundNetworkException: GET /users/7 → 404: User not found`.
  @override
  String toString() {
    final String status = statusCode == null ? '' : ' → $statusCode';
    return '$_typeName: ${request.method.value} ${request.path}$status: '
        '$message';
  }

  // Spelled out because runtimeType names are minified on the web.
  String get _typeName => switch (this) {
    MyConnectionNetworkException() => 'MyConnectionNetworkException',
    MyTimeoutNetworkException() => 'MyTimeoutNetworkException',
    MyCancelledNetworkException() => 'MyCancelledNetworkException',
    MyUnauthorizedNetworkException() => 'MyUnauthorizedNetworkException',
    MyForbiddenNetworkException() => 'MyForbiddenNetworkException',
    MyNotFoundNetworkException() => 'MyNotFoundNetworkException',
    MyValidationNetworkException() => 'MyValidationNetworkException',
    MyRateLimitedNetworkException() => 'MyRateLimitedNetworkException',
    MyServerNetworkException() => 'MyServerNetworkException',
    MyParsingNetworkException() => 'MyParsingNetworkException',
    MyStorageNetworkException() => 'MyStorageNetworkException',
    MyUnknownNetworkException() => 'MyUnknownNetworkException',
  };
}

/// Raised when the request cannot reach the network.
final class MyConnectionNetworkException extends MyNetworkException {
  /// Creates a connectivity exception.
  const MyConnectionNetworkException({
    required super.message,
    required super.request,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised when the request times out.
final class MyTimeoutNetworkException extends MyNetworkException {
  /// Creates a timeout exception.
  const MyTimeoutNetworkException({
    required super.message,
    required super.request,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised when the request is cancelled.
final class MyCancelledNetworkException extends MyNetworkException {
  /// Creates a cancellation exception.
  const MyCancelledNetworkException({
    required super.message,
    required super.request,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised after a `401 Unauthorized` response.
final class MyUnauthorizedNetworkException extends MyNetworkException {
  /// Creates an unauthorized exception.
  const MyUnauthorizedNetworkException({
    required super.message,
    required super.request,
    super.statusCode = 401,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised after a `403 Forbidden` response.
final class MyForbiddenNetworkException extends MyNetworkException {
  /// Creates a forbidden exception.
  const MyForbiddenNetworkException({
    required super.message,
    required super.request,
    super.statusCode = 403,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised after a `404 Not Found` response.
final class MyNotFoundNetworkException extends MyNetworkException {
  /// Creates a not-found exception.
  const MyNotFoundNetworkException({
    required super.message,
    required super.request,
    super.statusCode = 404,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised after a client-side validation response such as `400` or `422`.
final class MyValidationNetworkException extends MyNetworkException {
  /// Creates a validation exception.
  const MyValidationNetworkException({
    required super.message,
    required super.request,
    required super.statusCode,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised after a `429 Too Many Requests` response.
final class MyRateLimitedNetworkException extends MyNetworkException {
  /// Creates a rate-limited exception.
  const MyRateLimitedNetworkException({
    required super.message,
    required super.request,
    super.statusCode = 429,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised after a `5xx` server-side response.
final class MyServerNetworkException extends MyNetworkException {
  /// Creates a server exception.
  const MyServerNetworkException({
    required super.message,
    required super.request,
    required super.statusCode,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised when the raw payload cannot be decoded into the requested model.
final class MyParsingNetworkException extends MyNetworkException {
  /// Creates a parsing exception.
  const MyParsingNetworkException({
    required super.message,
    required super.request,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised when a local file system operation fails.
final class MyStorageNetworkException extends MyNetworkException {
  /// Creates a storage exception.
  const MyStorageNetworkException({
    required super.message,
    required super.request,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}

/// Raised when no more specific exception matches.
final class MyUnknownNetworkException extends MyNetworkException {
  /// Creates an unknown exception.
  const MyUnknownNetworkException({
    required super.message,
    required super.request,
    super.statusCode,
    super.responseBody,
    super.headers,
    super.cause,
    super.stackTrace,
  });
}
