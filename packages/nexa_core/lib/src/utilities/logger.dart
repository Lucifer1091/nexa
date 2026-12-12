/// Shared logger used across the nexa packages.
///
/// By default, messages are printed only in debug builds (when assertions
/// are enabled), so release builds stay silent. See [MyLogger] for the
/// settings.
///
/// ```dart
/// logs.info('Signed in');
/// try {
///   await upload();
/// } catch (e, s) {
///   logs.error('Upload failed', error: e, stackTrace: s, tag: 'Upload');
/// }
/// ```
const logs = MyLogger._();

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

/// Receives every message that [MyLogger] lets through.
typedef MyLogSink = void Function(MyLogRecord record);

/// One logged message, as passed to [MyLogger.sink].
final class MyLogRecord {
  /// Creates a log record.
  const MyLogRecord({
    required this.level,
    required this.message,
    required this.tag,
    required this.time,
    this.error,
    this.stackTrace,
  });

  /// The severity of the message.
  final MyLogLevel level;

  /// The message text.
  final String message;

  /// The tag shown in brackets, such as `nexa` or `Auth`.
  final String tag;

  /// When the message was logged.
  final DateTime time;

  /// The error passed to [MyLogger.error] or [MyLogger.fatal], if any.
  final Object? error;

  /// The stack trace passed in, or the caller's stack when `withStack` was
  /// set.
  final StackTrace? stackTrace;

  /// The record as printed by [MyLogger.printSink]:
  /// `[tag] LEVEL message`, preceded by the time when [MyLogger.showTime] is
  /// set, then the error and the stack trace on their own lines.
  @override
  String toString() {
    final buffer = StringBuffer();
    if (MyLogger.showTime) buffer.write('${_clock(time)} ');
    buffer.write('[$tag] ${level.name.toUpperCase()} $message');
    if (error != null) buffer.write('\n$error');
    final trace = stackTrace?.toString().trimRight() ?? '';
    if (trace.isNotEmpty) buffer.write('\n$trace');
    return buffer.toString();
  }

  static String _clock(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    final ms = t.millisecond.toString().padLeft(3, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}.$ms';
  }
}

/// A small logger with no dependencies, so it works on every platform, Wasm
/// included. Use the shared [logs] instance.
///
/// The settings are static, so they apply to every message, including those
/// logged by the nexa packages:
///
/// ```dart
/// MyLogger.minLevel = MyLogLevel.info; // skip trace and debug
/// MyLogger.tag = 'MyApp';              // prints [MyApp] instead of [nexa]
/// MyLogger.showTime = true;            // 12:03:04.512 [MyApp] INFO …
/// MyLogger.colors = false;             // plain text, e.g. for Xcode
/// MyLogger.icons = false;              // no 💡 / ⛔ in front
///
/// // Send errors to a crash reporter, in release builds too.
/// MyLogger.enabled = true;
/// MyLogger.sink = (record) {
///   MyLogger.printSink(record);
///   if (record.level.index >= MyLogLevel.error.index) {
///     crashReporter.record(record.error ?? record.message, record.stackTrace);
///   }
/// };
/// ```
final class MyLogger {
  const MyLogger._();

  /// Whether messages are logged at all. Defaults to `true` in debug builds
  /// and `false` in release builds.
  static bool enabled = _isDebugBuild();

  /// The least severe level that is logged. Messages below it are skipped
  /// without building their text.
  static MyLogLevel minLevel = MyLogLevel.trace;

  /// The tag used when a call doesn't pass its own `tag`.
  static String tag = 'nexa';

  /// Whether [MyLogRecord.toString] starts with the time of day.
  static bool showTime = false;

  /// Whether [printSink] colours its output with ANSI escape codes.
  ///
  /// Each level has its own colour: trace grey, debug cyan, info green,
  /// warn yellow, error red, and fatal white on red. The level name is bold
  /// and stack frames are dimmed.
  ///
  /// Terminals, VS Code, Android Studio and Chrome DevTools show the
  /// colours. Xcode's console doesn't and prints the codes as text, so turn
  /// this off when debugging on iOS from Xcode. Records passed to a custom
  /// [sink] never contain colour codes.
  static bool colors = true;

  /// Whether [printSink] starts each message with an icon for its level:
  /// 🔎 trace, 🐛 debug, 💡 info, ⚠️ warn, ⛔ error and 💀 fatal.
  ///
  /// Records passed to a custom [sink] never contain icons.
  static bool icons = true;

  /// Where records go. Defaults to [printSink].
  static MyLogSink sink = printSink;

  /// The number of stack frames kept when `withStack` is `true` and no stack
  /// trace is given.
  static const int stackFrames = 12;

  /// The longest line [printSink] prints in one piece. Longer lines are
  /// split, because Android's logcat cuts off long lines.
  static const int maxLineLength = 800;

  /// Prints [record] to the console, one line at a time, splitting lines
  /// longer than [maxLineLength]. Uses colours when [colors] is `true` and
  /// starts the message with an icon when [icons] is `true`.
  static void printSink(MyLogRecord record) {
    final lines = record.toString().split('\n');
    // The message and the error use the level's colour; the stack trace,
    // which follows them, is dimmed.
    final colored =
        record.message.split('\n').length +
        (record.error == null ? 0 : '${record.error}'.split('\n').length);
    for (var i = 0; i < lines.length; i++) {
      var first = i == 0;
      for (final chunk in _chunks(lines[i])) {
        final icon = first && icons ? '${_icon(record.level)} ' : '';
        if (!colors) {
          // ignore: avoid_print
          print('$icon$chunk');
          first = false;
          continue;
        }
        final style = i < colored ? _style(record.level) : _dim;
        final text = first ? _boldLevel(chunk, record.level, style) : chunk;
        first = false;
        // ignore: avoid_print
        print('$icon$style$text$_reset');
      }
    }
  }

  static const String _reset = '\x1B[0m';
  static const String _dim = '\x1B[2m';

  static String _icon(MyLogLevel level) => switch (level) {
    MyLogLevel.trace => '🔎',
    MyLogLevel.debug => '🐛',
    MyLogLevel.info => '💡',
    MyLogLevel.warn => '⚠️',
    MyLogLevel.error => '⛔',
    MyLogLevel.fatal => '💀',
  };

  static String _style(MyLogLevel level) => switch (level) {
    MyLogLevel.trace => '\x1B[90m',
    MyLogLevel.debug => '\x1B[36m',
    MyLogLevel.info => '\x1B[32m',
    MyLogLevel.warn => '\x1B[33m',
    MyLogLevel.error => '\x1B[31m',
    MyLogLevel.fatal => '\x1B[97;41m',
  };

  /// Makes the level name in the first line bold, then restores [style].
  static String _boldLevel(String line, MyLogLevel level, String style) {
    final name = ' ${level.name.toUpperCase()} ';
    final at = line.indexOf(name);
    if (at < 0) return line;
    final end = at + name.length - 1;
    return '${line.substring(0, at + 1)}\x1B[1m'
        '${line.substring(at + 1, end)}$_reset$style${line.substring(end)}';
  }

  static Iterable<String> _chunks(String line) sync* {
    if (line.length <= maxLineLength) {
      yield line;
      return;
    }
    for (var i = 0; i < line.length; i += maxLineLength) {
      final end = i + maxLineLength;
      yield line.substring(i, end < line.length ? end : line.length);
    }
  }

  /// Logs [message] at [MyLogLevel.trace]. See [log] for the parameters.
  void trace(Object? message, {String? tag, bool withStack = false}) =>
      log(MyLogLevel.trace, message, tag: tag, withStack: withStack);

  /// Logs [message] at [MyLogLevel.debug]. See [log] for the parameters.
  void debug(Object? message, {String? tag, bool withStack = false}) =>
      log(MyLogLevel.debug, message, tag: tag, withStack: withStack);

  /// Logs [message] at [MyLogLevel.info]. See [log] for the parameters.
  void info(Object? message, {String? tag, bool withStack = false}) =>
      log(MyLogLevel.info, message, tag: tag, withStack: withStack);

  /// Logs [message] at [MyLogLevel.warn]. See [log] for the parameters.
  void warn(Object? message, {String? tag, bool withStack = false}) =>
      log(MyLogLevel.warn, message, tag: tag, withStack: withStack);

  /// Logs [message] at [MyLogLevel.error]. See [log] for the parameters.
  void error(
    Object? message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
    bool withStack = false,
  }) => log(
    MyLogLevel.error,
    message,
    error: error,
    stackTrace: stackTrace,
    tag: tag,
    withStack: withStack,
  );

  /// Logs [message] at [MyLogLevel.fatal]. See [log] for the parameters.
  void fatal(
    Object? message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
    bool withStack = false,
  }) => log(
    MyLogLevel.fatal,
    message,
    error: error,
    stackTrace: stackTrace,
    tag: tag,
    withStack: withStack,
  );

  /// Sends a [MyLogRecord] to [sink], unless logging is disabled or [level]
  /// is below [minLevel].
  ///
  /// - [message] may be a function returning the message, such as
  ///   `() => expensiveDump()`. It is called only when the message is
  ///   logged.
  /// - [error] is the caught exception, printed on its own line.
  /// - [stackTrace] is printed after the error. With [withStack] and no
  ///   [stackTrace], the caller's stack (its first [stackFrames] frames) is
  ///   used instead.
  /// - [tag] replaces [MyLogger.tag] for this message.
  void log(
    MyLogLevel level,
    Object? message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
    bool withStack = false,
  }) {
    if (!enabled || level.index < minLevel.index) return;

    final text = message is Object? Function() ? message() : message;
    sink(
      MyLogRecord(
        level: level,
        message: '$text',
        tag: tag ?? MyLogger.tag,
        time: DateTime.now(),
        error: error,
        stackTrace:
            stackTrace ?? (withStack ? _callerStack(StackTrace.current) : null),
      ),
    );
  }

  static bool _isDebugBuild() {
    var debug = false;
    assert(debug = true, 'debug builds only');
    return debug;
  }

  static StackTrace _callerStack(StackTrace trace) {
    // Drop the logger's own frames (and the "Error" line of JS traces);
    // counting them is unreliable because compilers inline calls.
    return StackTrace.fromString(
      trace
          .toString()
          .split('\n')
          .skipWhile(
            (line) =>
                line.trim().isEmpty ||
                line.trim() == 'Error' ||
                line.contains('MyLogger') ||
                line.contains('utilities/logger.dart'),
          )
          .take(stackFrames)
          .join('\n'),
    );
  }
}
