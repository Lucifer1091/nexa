/// A cached network payload with metadata used by the transport.
class MyNetworkCacheEntry {
  /// Creates a cache entry.
  const MyNetworkCacheEntry({
    required this.rawData,
    required this.statusCode,
    required this.headers,
    required this.cachedAt,
    required this.ttl,
  });

  /// Raw response data stored for later decoding.
  final Object? rawData;

  /// HTTP status code associated with the cached response.
  final int statusCode;

  /// Cached response headers.
  final Map<String, List<String>> headers;

  /// Timestamp when the entry was cached.
  final DateTime cachedAt;

  /// Time-to-live for the entry.
  final Duration ttl;

  /// Returns `true` when the entry is stale.
  bool get isExpired => DateTime.now().isAfter(cachedAt.add(ttl));
}

/// Storage contract for cached network responses.
abstract interface class MyCacheStore {
  /// Reads a cached entry for [key].
  Future<MyNetworkCacheEntry?> read(String key);

  /// Writes [entry] to [key].
  Future<void> write(String key, MyNetworkCacheEntry entry);

  /// Removes an entry from the store.
  Future<void> remove(String key);

  /// Clears the complete cache store.
  Future<void> clear();
}

/// In-memory cache store for lightweight caching needs.
class MyMemoryCacheStore implements MyCacheStore {
  /// Creates an in-memory cache store.
  MyMemoryCacheStore();

  final Map<String, MyNetworkCacheEntry> _entries =
      <String, MyNetworkCacheEntry>{};

  @override
  Future<void> clear() async {
    _entries.clear();
  }

  /// Returns the entry for [key], expired or not.
  ///
  /// Expired entries are kept so the client can serve them when the request's
  /// `MyCachePolicy.allowStale` is set; otherwise the client removes them.
  @override
  Future<MyNetworkCacheEntry?> read(String key) async => _entries[key];

  @override
  Future<void> remove(String key) async {
    _entries.remove(key);
  }

  @override
  Future<void> write(String key, MyNetworkCacheEntry entry) async {
    _entries[key] = entry;
  }
}
