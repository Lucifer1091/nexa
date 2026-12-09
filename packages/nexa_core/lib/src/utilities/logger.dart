/// Shared console logger used across the nexa packages.
///
/// Messages are printed only in debug builds (when assertions are enabled),
/// so release builds stay silent.
const logger = MyLogger._();

/// The severity of a [MyLogger] message, from least to most severe.
enum MyLogLevel {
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
final class MyLogger {
  const MyLogger._();

  /// The number of stack frames printed when `showDetails` is `true` and no
  /// stack trace is given.
  static const int detailFrames = 12;

  /// Logs [message] at [MyLogLevel.trace].
  void trace(Object? message, {bool showDetails = false}) =>
      log(MyLogLevel.trace, message, showDetails: showDetails);

  /// Logs [message] at [MyLogLevel.debug].
  void debug(Object? message, {bool showDetails = false}) =>
      log(MyLogLevel.debug, message, showDetails: showDetails);

  /// Logs [message] at [MyLogLevel.info].
  void info(Object? message, {bool showDetails = false}) =>
      log(MyLogLevel.info, message, showDetails: showDetails);

  /// Logs [message] at [MyLogLevel.warn].
  void warn(Object? message, {bool showDetails = false}) =>
      log(MyLogLevel.warn, message, showDetails: showDetails);

  /// Logs [message] at [MyLogLevel.error], followed by [stackTrace] if
  /// given.
  void error(
    Object? message, {
    StackTrace? stackTrace,
    bool showDetails = false,
  }) => log(
    MyLogLevel.error,
    message,
    stackTrace: stackTrace,
    showDetails: showDetails,
  );

  /// Logs [message] at [MyLogLevel.fatal], followed by [stackTrace] if
  /// given.
  void fatal(
    Object? message, {
    StackTrace? stackTrace,
    bool showDetails = false,
  }) => log(
    MyLogLevel.fatal,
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
    MyLogLevel level,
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
              line.contains('MyLogger') ||
              line.contains('utilities/logger.dart'),
        )
        .take(detailFrames)
        .join('\n');
  }
}
