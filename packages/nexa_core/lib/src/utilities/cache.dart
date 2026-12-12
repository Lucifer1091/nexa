import 'dart:async';

/// An in-memory cache that reuses the results of async callbacks, keyed by
/// any value with a meaningful `==` and `hashCode`.
///
/// ```dart
/// final users = MyCache<User>(const Duration(minutes: 5), maxEntries: 100);
///
/// final user = await users.fetch(() => api.getUser(id), key: id);
/// final fresh = await users.fetch(() => api.getUser(id), key: id, refresh: true);
/// final shown = users.peek(id); // the cached user, or null
/// users.put(id, updated);       // store a value you already have
/// ```
final class MyCache<T> {
  /// Creates a cache whose entries stay valid for [duration].
  ///
  /// - [maxEntries] caps the number of cached values. When it is exceeded,
  ///   the least recently used entry is dropped. `null` means no limit.
  /// - [clock] returns the time elapsed since some fixed point. It defaults
  ///   to a monotonic [Stopwatch], so changing the device time doesn't expire
  ///   or revive entries; tests can pass their own to move time forward.
  ///
  /// Throws an [ArgumentError] if [duration] is negative or [maxEntries] is
  /// less than 1. [Duration.zero] turns caching off, while concurrent calls
  /// for the same key still share one fetch.
  MyCache(this.duration, {this.maxEntries, Duration Function()? clock})
    : _now = clock ?? _stopwatchClock() {
    _checkTtl(duration, 'duration');
    if (maxEntries != null && maxEntries! < 1) {
      throw ArgumentError.value(maxEntries, 'maxEntries', 'must be at least 1');
    }
  }

  /// How long a cached value is reused, unless a call passes its own `ttl`.
  final Duration duration;

  /// The most values kept at once, or `null` for no limit.
  final int? maxEntries;

  final Duration Function() _now;

  // A LinkedHashMap, so iteration order is least to most recently used.
  final Map<Object, _CacheEntry<T>> _cache = {};
  final Map<Object, Future<T>> _inFlight = {};

  /// Returns the value cached for [key], or runs [callback] to compute it.
  ///
  /// - A value that hasn't expired is returned without running [callback].
  /// - [refresh] ignores the cached value and fetches again, as for
  ///   pull-to-refresh. A fetch already running for [key] is reused, since
  ///   its result is fresh anyway.
  /// - [ttl] sets how long this value stays valid, instead of [duration].
  ///
  /// Concurrent calls for the same key share one fetch: while a [callback]
  /// for a key is running, further calls for that key return the same future.
  ///
  /// Failures are not cached: if [callback] throws, every caller waiting on
  /// that fetch gets the error, and the next call runs a callback again.
  Future<T> fetch(
    FutureOr<T> Function() callback, {
    required Object key,
    Duration? ttl,
    bool refresh = false,
  }) {
    if (ttl != null) _checkTtl(ttl, 'ttl');
    if (refresh) {
      _cache.remove(key);
    } else {
      final entry = _read(key);
      if (entry != null) return Future<T>.value(entry.data);
    }

    final pending = _inFlight[key];
    if (pending != null) return pending;

    final future = Future<T>.sync(callback);
    _inFlight[key] = future;
    // Registered before any caller listens, so the value is cached and the
    // key is free again by the time a caller sees the result. It also counts
    // as a listener, so a failure nobody awaits isn't reported as unhandled.
    unawaited(
      future.then<void>(
        (value) {
          if (!identical(_inFlight[key], future)) return; // Invalidated.
          unawaited(_inFlight.remove(key));
          _store(key, value, ttl);
        },
        onError: (Object _) {
          if (identical(_inFlight[key], future)) {
            unawaited(_inFlight.remove(key));
          }
        },
      ),
    );
    return future;
  }

  /// Returns the value cached for [key] without fetching, or `null` if there
  /// is none or it has expired. Counts as a use for [maxEntries].
  ///
  /// When `T` is nullable, a cached `null` and a missing value look the same.
  T? peek(Object key) => _read(key)?.data;

  /// Stores [value] for [key], valid for [ttl] or else [duration].
  ///
  /// A fetch already running for [key] still completes for its callers, but
  /// its result doesn't replace [value].
  void put(Object key, T value, {Duration? ttl}) {
    if (ttl != null) _checkTtl(ttl, 'ttl');
    unawaited(_inFlight.remove(key));
    _store(key, value, ttl);
  }

  /// Forgets the value for [key]. A fetch already running for [key] still
  /// completes for its callers, but its result isn't cached.
  void invalidate(Object key) {
    _cache.remove(key);
    unawaited(_inFlight.remove(key));
  }

  /// Forgets every value. Fetches already running still complete for their
  /// callers, but their results aren't cached.
  void clear() {
    _cache.clear();
    _inFlight.clear();
  }

  /// Returns the live entry for [key], marking it as most recently used, or
  /// `null` if it is missing or expired (an expired entry is removed).
  _CacheEntry<T>? _read(Object key) {
    final entry = _cache.remove(key);
    if (entry == null || _now() >= entry.expiresAt) return null;
    _cache[key] = entry;
    return entry;
  }

  void _store(Object key, T value, Duration? ttl) {
    final now = _now();
    _cache.remove(key);
    // Stores happen on cache misses, which already cost a fetch, so sweeping
    // here keeps hits O(1) while expired entries can't pile up.
    _cache.removeWhere((_, entry) => now >= entry.expiresAt);
    _cache[key] = _CacheEntry(now + (ttl ?? duration), value);
    final max = maxEntries;
    while (max != null && _cache.length > max) {
      _cache.remove(_cache.keys.first);
    }
  }

  static void _checkTtl(Duration value, String name) {
    if (value.isNegative) {
      throw ArgumentError.value(value, name, 'must not be negative');
    }
  }

  static Duration Function() _stopwatchClock() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }
}

class _CacheEntry<T> {
  _CacheEntry(this.expiresAt, this.data);

  /// The clock reading at which this entry stops being valid.
  final Duration expiresAt;
  final T data;
}
