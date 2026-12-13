/// Configures response caching for `GET` requests.
///
/// Caching needs a `MyNetworkConfig.cacheStore`; the store decides where
/// entries live (memory, disk, …). A policy only says how long an entry is
/// fresh and whether an expired one may stand in when the network fails.
///
/// ```dart
/// const MyNetworkRequest(
///   path: '/countries',
///   cachePolicy: MyCachePolicy(ttl: Duration(hours: 1), staleIfError: true),
/// );
/// ```
class MyCachePolicy {
  /// Creates a cache policy. A [ttl] of zero (the default) disables caching.
  const MyCachePolicy({this.ttl = Duration.zero, this.staleIfError = false});

  /// Disables caching.
  static const MyCachePolicy none = MyCachePolicy();

  /// How long a cached response is served without asking the network.
  final Duration ttl;

  /// Whether an expired entry is returned when the network request fails
  /// with a connection error, a timeout or a 5xx response.
  ///
  /// When `false`, expired entries are deleted as soon as they are read.
  /// A stale response has `MyNetworkResponse.isFromCache` set to `true`.
  final bool staleIfError;

  /// Returns `true` when caching is enabled.
  bool get isEnabled => ttl > Duration.zero;

  /// Creates a new policy with overridden values.
  MyCachePolicy copyWith({Duration? ttl, bool? staleIfError}) {
    return MyCachePolicy(
      ttl: ttl ?? this.ttl,
      staleIfError: staleIfError ?? this.staleIfError,
    );
  }
}
