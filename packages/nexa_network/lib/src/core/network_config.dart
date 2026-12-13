import 'dart:async';

import 'auth_refresh_strategy.dart';
import 'cache_policy.dart';
import 'cache_store.dart';
import 'connectivity_probe.dart';
import 'network_interceptor.dart';
import 'network_logger_config.dart';
import 'retry_policy.dart';
import 'token_provider.dart';

const Object _unset = Object();

/// Returns the scope that cached responses belong to, such as the signed-in
/// user's ID, or `null` for responses shared by everyone.
typedef MyCacheScope = FutureOr<String?> Function();

/// Shared configuration applied to a network client.
class MyNetworkConfig {
  /// Creates a network configuration.
  const MyNetworkConfig({
    this.baseUrl = '',
    this.defaultHeaders = const <String, String>{},
    this.defaultTimeout = const Duration(seconds: 30),
    this.loggerConfig = const MyNetworkLoggerConfig(),
    this.connectivityProbe,
    this.tokenProvider,
    this.authRefreshStrategy,
    this.cacheStore,
    this.cacheScope,
    this.defaultCachePolicy = MyCachePolicy.none,
    this.defaultRetryPolicy = MyRetryPolicy.standard,
    this.interceptors = const <MyNetworkInterceptor>[],
  });

  /// Base URL prepended to relative request paths.
  final String baseUrl;

  /// Headers applied to every request before request-specific overrides.
  final Map<String, String> defaultHeaders;

  /// Default timeout applied when the request does not override it.
  final Duration defaultTimeout;

  /// Logger settings for transport-level diagnostics.
  final MyNetworkLoggerConfig loggerConfig;

  /// Optional connectivity abstraction used before dispatching requests.
  final MyConnectivityProbe? connectivityProbe;

  /// Optional token provider used for authenticated requests.
  final MyTokenProvider? tokenProvider;

  /// Optional refresh strategy used after `401` responses.
  final MyAuthRefreshStrategy? authRefreshStrategy;

  /// Cache store used when a request enables caching.
  final MyCacheStore? cacheStore;

  /// Separates cached responses by scope, read before every cached request.
  ///
  /// Return the signed-in user's ID (or `null` when signed out) so one user
  /// never receives another user's cached responses. Without a scope, every
  /// response is cached under its method and URL only; in that case call
  /// `MyNetworkClient.clearCache` when the user signs out.
  final MyCacheScope? cacheScope;

  /// Default cache policy applied when a request does not override it.
  final MyCachePolicy defaultCachePolicy;

  /// Default retry policy applied when a request does not override it.
  final MyRetryPolicy defaultRetryPolicy;

  /// Cross-cutting request/response/error interceptors.
  final List<MyNetworkInterceptor> interceptors;

  /// Creates a new config with overridden values.
  ///
  /// Pass `null` to clear a nullable field, for example
  /// `copyWith(cacheStore: null)` to turn caching off.
  MyNetworkConfig copyWith({
    String? baseUrl,
    Map<String, String>? defaultHeaders,
    Duration? defaultTimeout,
    MyNetworkLoggerConfig? loggerConfig,
    Object? connectivityProbe = _unset,
    Object? tokenProvider = _unset,
    Object? authRefreshStrategy = _unset,
    Object? cacheStore = _unset,
    Object? cacheScope = _unset,
    MyCachePolicy? defaultCachePolicy,
    MyRetryPolicy? defaultRetryPolicy,
    List<MyNetworkInterceptor>? interceptors,
  }) {
    return MyNetworkConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      defaultHeaders: defaultHeaders ?? this.defaultHeaders,
      defaultTimeout: defaultTimeout ?? this.defaultTimeout,
      loggerConfig: loggerConfig ?? this.loggerConfig,
      connectivityProbe: identical(connectivityProbe, _unset)
          ? this.connectivityProbe
          : connectivityProbe as MyConnectivityProbe?,
      tokenProvider: identical(tokenProvider, _unset)
          ? this.tokenProvider
          : tokenProvider as MyTokenProvider?,
      authRefreshStrategy: identical(authRefreshStrategy, _unset)
          ? this.authRefreshStrategy
          : authRefreshStrategy as MyAuthRefreshStrategy?,
      cacheStore: identical(cacheStore, _unset)
          ? this.cacheStore
          : cacheStore as MyCacheStore?,
      cacheScope: identical(cacheScope, _unset)
          ? this.cacheScope
          : cacheScope as MyCacheScope?,
      defaultCachePolicy: defaultCachePolicy ?? this.defaultCachePolicy,
      defaultRetryPolicy: defaultRetryPolicy ?? this.defaultRetryPolicy,
      interceptors: interceptors ?? this.interceptors,
    );
  }
}
