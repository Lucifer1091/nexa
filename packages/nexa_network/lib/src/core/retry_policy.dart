import 'dart:math';

import 'network_exception.dart';
import 'network_method.dart';

const Object _unset = Object();

/// Configures automatic retries for transient failures.
class MyRetryPolicy {
  /// Creates a retry policy.
  ///
  /// [maxAttempts] must be at least 1 (checked by an assert). In release
  /// builds, where asserts are off, a value below 1 behaves as 1: the request
  /// is sent once and never retried.
  const MyRetryPolicy({
    this.maxAttempts = 1,
    this.baseDelay = const Duration(milliseconds: 250),
    this.maxDelay = const Duration(seconds: 5),
    this.useExponentialBackoff = true,
    this.useJitter = true,
    this.retryableMethods = const <MyRequestMethod>{
      MyRequestMethod.get,
      MyRequestMethod.put,
      MyRequestMethod.delete,
      MyRequestMethod.head,
    },
    this.retryableStatusCodes = const <int>{408, 429, 500, 502, 503, 504},
    this.retryConnectionErrors = true,
    this.retryTimeouts = true,
    this.maxRetryAfter = const Duration(seconds: 30),
  }) : assert(maxAttempts >= 1, 'maxAttempts must be at least 1');

  /// Disables retries.
  static const MyRetryPolicy none = MyRetryPolicy();

  /// Sensible default policy for idempotent requests.
  static const MyRetryPolicy standard = MyRetryPolicy(maxAttempts: 3);

  /// Total number of attempts including the first try, so `1` means no
  /// retries. Must be at least 1.
  ///
  /// A retry after a successful token refresh does not count as an attempt.
  final int maxAttempts;

  /// Delay used for the first retry.
  final Duration baseDelay;

  /// Upper bound for retry delay growth.
  final Duration maxDelay;

  /// Enables exponential delay growth between attempts.
  final bool useExponentialBackoff;

  /// Adds jitter to reduce synchronized retries.
  final bool useJitter;

  /// Methods eligible for automatic retries.
  final Set<MyRequestMethod> retryableMethods;

  /// Status codes eligible for automatic retries.
  final Set<int> retryableStatusCodes;

  /// Whether connectivity failures should be retried.
  final bool retryConnectionErrors;

  /// Whether timeout failures should be retried.
  final bool retryTimeouts;

  /// The longest `Retry-After` wait this policy accepts.
  ///
  /// When a failed response carries a `Retry-After` header (in seconds or as
  /// an HTTP date), the next try waits exactly that long instead of using
  /// [delayForAttempt]. If the server asks for longer than this, the request
  /// is not retried and the error is thrown. Set to `null` to ignore the
  /// header.
  final Duration? maxRetryAfter;

  /// Returns `true` when [method] may be retried under this policy.
  bool allowsMethod(MyRequestMethod method) {
    return retryableMethods.contains(method);
  }

  /// Returns `true` when [exception] qualifies for a retry.
  bool allowsException(MyNetworkException exception) {
    return switch (exception) {
      MyConnectionNetworkException() => retryConnectionErrors,
      MyTimeoutNetworkException() => retryTimeouts,
      _ => retryableStatusCodes.contains(exception.statusCode),
    };
  }

  /// The wait before retrying after [exception] on attempt [attemptNumber],
  /// or `null` when the server's `Retry-After` is longer than
  /// [maxRetryAfter], meaning the request should not be retried.
  Duration? retryDelay(int attemptNumber, MyNetworkException exception) {
    final Duration? limit = maxRetryAfter;
    final String? header = _headerValue(exception.headers, 'retry-after');
    if (limit != null && header != null) {
      final Duration? requested = parseRetryAfter(header);
      if (requested != null) return requested > limit ? null : requested;
    }
    return delayForAttempt(attemptNumber);
  }

  /// Parses a `Retry-After` value: whole seconds (`120`) or an HTTP date
  /// (`Wed, 21 Oct 2015 07:28:00 GMT`). Dates in the past give
  /// [Duration.zero]. Returns `null` when [value] is neither.
  static Duration? parseRetryAfter(String value, {DateTime? now}) {
    final String text = value.trim();
    final int? seconds = int.tryParse(text);
    if (seconds != null) {
      return seconds < 0 ? null : Duration(seconds: seconds);
    }
    final DateTime? date = _parseHttpDate(text);
    if (date == null) return null;
    final Duration wait = date.difference((now ?? DateTime.now()).toUtc());
    return wait.isNegative ? Duration.zero : wait;
  }

  static final RegExp _httpDate = RegExp(
    r'^[A-Za-z]{3}, (\d{2}) ([A-Za-z]{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$',
  );

  static const List<String> _months = <String>[
    'jan',
    'feb',
    'mar',
    'apr',
    'may',
    'jun',
    'jul',
    'aug',
    'sep',
    'oct',
    'nov',
    'dec',
  ];

  static DateTime? _parseHttpDate(String text) {
    final RegExpMatch? match = _httpDate.firstMatch(text);
    if (match == null) return null;
    final int month = _months.indexOf(match[2]!.toLowerCase()) + 1;
    if (month == 0) return null;
    return DateTime.utc(
      int.parse(match[3]!),
      month,
      int.parse(match[1]!),
      int.parse(match[4]!),
      int.parse(match[5]!),
      int.parse(match[6]!),
    );
  }

  static String? _headerValue(Map<String, List<String>> headers, String name) {
    for (final MapEntry<String, List<String>> entry in headers.entries) {
      if (entry.key.toLowerCase() == name && entry.value.isNotEmpty) {
        return entry.value.first;
      }
    }
    return null;
  }

  /// Computes the delay before the retry for [attemptNumber].
  Duration delayForAttempt(int attemptNumber) {
    int delayInMilliseconds = baseDelay.inMilliseconds;
    if (useExponentialBackoff && attemptNumber > 1) {
      // Grow in floating point: `1 << n` overflows for large attempt numbers.
      final num grown = delayInMilliseconds * pow(2.0, attemptNumber - 1);
      delayInMilliseconds = grown >= maxDelay.inMilliseconds
          ? maxDelay.inMilliseconds
          : grown.toInt();
    }
    if (delayInMilliseconds > maxDelay.inMilliseconds) {
      delayInMilliseconds = maxDelay.inMilliseconds;
    }
    if (useJitter && delayInMilliseconds > 0) {
      final int jitter = Random().nextInt(delayInMilliseconds + 1);
      delayInMilliseconds = min(
        maxDelay.inMilliseconds,
        delayInMilliseconds + jitter,
      );
    }
    return Duration(milliseconds: delayInMilliseconds);
  }

  /// Creates a new policy with overridden values.
  MyRetryPolicy copyWith({
    int? maxAttempts,
    Duration? baseDelay,
    Duration? maxDelay,
    bool? useExponentialBackoff,
    bool? useJitter,
    Set<MyRequestMethod>? retryableMethods,
    Set<int>? retryableStatusCodes,
    bool? retryConnectionErrors,
    bool? retryTimeouts,
    Object? maxRetryAfter = _unset,
  }) {
    return MyRetryPolicy(
      maxAttempts: maxAttempts ?? this.maxAttempts,
      baseDelay: baseDelay ?? this.baseDelay,
      maxDelay: maxDelay ?? this.maxDelay,
      useExponentialBackoff:
          useExponentialBackoff ?? this.useExponentialBackoff,
      useJitter: useJitter ?? this.useJitter,
      retryableMethods: retryableMethods ?? this.retryableMethods,
      retryableStatusCodes: retryableStatusCodes ?? this.retryableStatusCodes,
      retryConnectionErrors:
          retryConnectionErrors ?? this.retryConnectionErrors,
      retryTimeouts: retryTimeouts ?? this.retryTimeouts,
      maxRetryAfter: identical(maxRetryAfter, _unset)
          ? this.maxRetryAfter
          : maxRetryAfter as Duration?,
    );
  }
}
