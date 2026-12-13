import 'log_level.dart';

/// Signature used by the transport logger to emit messages.
typedef MyNetworkLogSink = void Function(String message);

void _defaultNetworkLogSink(String message) {
  // ignore: avoid_print
  print(message);
}

bool _isDebugMode() {
  bool isDebugMode = false;
  assert(() {
    isDebugMode = true;
    return true;
  }(), 'Debug mode detection should only run in asserts.');
  return isDebugMode;
}

/// Settings for request and response logging.
class MyNetworkLoggerConfig {
  /// Creates logger settings.
  const MyNetworkLoggerConfig({
    this.level = MyNetworkLogLevel.off,
    this.enabledInRelease = false,
    this.maxBodyCharacters = 2048,
    this.redactedHeaders = const <String>{
      'authorization',
      'cookie',
      'set-cookie',
      'x-api-key',
      'api-key',
      'token',
      'access-token',
      'access_token',
      'refresh-token',
      'refresh_token',
    },
    this.redactedFields = const <String>{
      'password',
      'passwd',
      'new_password',
      'old_password',
      'secret',
      'client_secret',
      'token',
      'access_token',
      'refresh_token',
      'id_token',
      'api_key',
      'apikey',
      'otp',
      'pin',
      'cvv',
      'card_number',
    },
    this.sink = _defaultNetworkLogSink,
  });

  /// Requested log level.
  final MyNetworkLogLevel level;

  /// Whether logging remains enabled in release builds.
  final bool enabledInRelease;

  /// Maximum number of body characters printed per payload.
  final int maxBodyCharacters;

  /// Header names that must be redacted when logged.
  final Set<String> redactedHeaders;

  /// Body fields and query parameters whose values are logged as
  /// `<redacted>`, matched without regard to case and at any depth of a
  /// JSON body.
  final Set<String> redactedFields;

  /// Sink that receives formatted log messages.
  final MyNetworkLogSink sink;

  /// Returns `true` when the logger should emit messages.
  bool get isEnabled {
    if (level == MyNetworkLogLevel.off) return false;

    return enabledInRelease || _isDebugMode();
  }

  /// Creates a new config with overridden values.
  MyNetworkLoggerConfig copyWith({
    MyNetworkLogLevel? level,
    bool? enabledInRelease,
    int? maxBodyCharacters,
    Set<String>? redactedHeaders,
    Set<String>? redactedFields,
    MyNetworkLogSink? sink,
  }) {
    return MyNetworkLoggerConfig(
      level: level ?? this.level,
      enabledInRelease: enabledInRelease ?? this.enabledInRelease,
      maxBodyCharacters: maxBodyCharacters ?? this.maxBodyCharacters,
      redactedHeaders: redactedHeaders ?? this.redactedHeaders,
      redactedFields: redactedFields ?? this.redactedFields,
      sink: sink ?? this.sink,
    );
  }
}
