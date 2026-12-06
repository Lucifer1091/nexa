import 'dart:async';

/// Provides an inmemory cache used to avoid repeating an async callback within a
/// certain [duration]
class InMemoryCache<T> {
  /// Creates an [InMemoryCache] whose entries stay valid for [duration].
  InMemoryCache(this.duration);

  /// How long a cached value is reused before [fetch] runs its callback again.
  final Duration duration;
  final Map<Object, _CacheEntry<T>?> _cache = {};
  final Map<Object, Future<T>> _inFlight = {};

  void _cacheValue(T value, Object key) {
    _cache[key] = _CacheEntry(timestamp: DateTime.now(), data: value);
  }

  /// Returns a cached value from a previous call to [fetch], or runs [callback]
  /// to compute a new one.
  ///
  /// Entries are stored per [key]; when [key] is omitted the [callback]
  /// function itself is the key. If a value for the key was fetched less than
  /// [duration] ago it is returned without running [callback].
  ///
  /// Concurrent calls for the same key share one fetch: while a [callback]
  /// for a key is running, further calls for that key return the same future
  /// instead of running their own callback.
  ///
  /// Failures are not cached: if [callback] throws, every caller waiting on
  /// that fetch gets the error and the next call for the key runs a callback
  /// again.
  Future<T> fetch(Future<T> Function() callback, {String? key}) {
    final Object effectiveKey = key ?? callback;
    final entry = _cache[effectiveKey];
    if (entry != null &&
        DateTime.now().difference(entry.timestamp) <= duration) {
      return Future<T>.value(entry.data);
    }

    final Future<T>? pending = _inFlight[effectiveKey];
    if (pending != null) return pending;

    final Future<T> future = Future<T>.sync(callback).then((T value) {
      _cacheValue(value, effectiveKey);
      return value;
    });
    _inFlight[effectiveKey] = future;
    // Registered before any caller listens, so the key is free again by the
    // time a caller sees the result (and can retry after a failure).
    void release() {
      if (identical(_inFlight[effectiveKey], future)) {
        // The removed future is the settled `future` itself.
        unawaited(_inFlight.remove(effectiveKey));
      }
    }

    unawaited(
      future.then<void>((_) => release(), onError: (Object _) => release()),
    );
    return future;
  }
}

class _CacheEntry<T> {
  _CacheEntry({required this.timestamp, required this.data});

  final DateTime timestamp;
  final T data;
}
