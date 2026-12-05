/// Shared console logger used across the nexa packages.
///
/// Messages are printed only in debug builds (when assertions are enabled),
/// so release builds stay silent.
const logger = NexaLogger._();

/// The severity of a [NexaLogger] message, from least to most severe.
enum NexaLogLevel {
  /// Fine-grained tracing output.
  trace,

  /// Diagnostic output for developers.
  debug,

  /// Informational messages.
  info,

  /// Something unexpected that the code recovered from.
  warn,

  /// A failure.
  error,

  /// A failure the app cannot recover from.
  fatal,
}

/// A minimal debug-only console logger; use the shared [logger] instance.
///
/// It has no dependencies, so it works on every platform, Wasm included.
final class NexaLogger {
  const NexaLogger._();

  /// The number of stack frames printed when `showDetails` is `true` and no
  /// stack trace is given.
  static const int detailFrames = 12;

  /// Logs [message] at [NexaLogLevel.trace].
  void trace(Object? message, {bool showDetails = false}) =>
      log(NexaLogLevel.trace, message, showDetails: showDetails);

  /// Logs [message] at [NexaLogLevel.debug].
  void debug(Object? message, {bool showDetails = false}) =>
      log(NexaLogLevel.debug, message, showDetails: showDetails);

  /// Logs [message] at [NexaLogLevel.info].
  void info(Object? message, {bool showDetails = false}) =>
      log(NexaLogLevel.info, message, showDetails: showDetails);

  /// Logs [message] at [NexaLogLevel.warn].
  void warn(Object? message, {bool showDetails = false}) =>
      log(NexaLogLevel.warn, message, showDetails: showDetails);

  /// Logs [message] at [NexaLogLevel.error], followed by [stackTrace] if
  /// given.
  void error(
    Object? message, {
    StackTrace? stackTrace,
    bool showDetails = false,
  }) => log(
    NexaLogLevel.error,
    message,
    stackTrace: stackTrace,
    showDetails: showDetails,
  );

  /// Logs [message] at [NexaLogLevel.fatal], followed by [stackTrace] if
  /// given.
  void fatal(
    Object? message, {
    StackTrace? stackTrace,
    bool showDetails = false,
  }) => log(
    NexaLogLevel.fatal,
    message,
    stackTrace: stackTrace,
    showDetails: showDetails,
  );

  /// Prints `[nexa] LEVEL message` in debug builds.
  ///
  /// [stackTrace] is printed after the message. With [showDetails] and no
  /// [stackTrace], the first [detailFrames] frames of the caller's stack are
  /// printed instead.
  void log(
    NexaLogLevel level,
    Object? message, {
    StackTrace? stackTrace,
    bool showDetails = false,
  }) {
    var enabled = false;
    assert(enabled = true, 'debug builds only');
    if (!enabled) return;

    final buffer = StringBuffer('[nexa] ${level.name.toUpperCase()} $message');
    final trace =
        stackTrace ?? (showDetails ? _callerFrames(StackTrace.current) : null);
    final text = trace?.toString().trimRight() ?? '';
    if (text.isNotEmpty) buffer.write('\n$text');
    // ignore: avoid_print
    print(buffer);
  }

  static String _callerFrames(StackTrace trace) {
    // Drop the logger's own frames (and the "Error" line of JS traces);
    // counting them is unreliable because compilers inline calls.
    return trace
        .toString()
        .split('\n')
        .skipWhile(
          (line) =>
              line.trim().isEmpty ||
              line.trim() == 'Error' ||
              line.contains('NexaLogger') ||
              line.contains('utilities/logger.dart'),
        )
        .take(detailFrames)
        .join('\n');
  }
}
