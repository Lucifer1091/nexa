/// A typed, testable HTTP client for Dart and Flutter built on Dio, with
/// retries, caching, token refresh, interceptors and cross-platform downloads.
///
/// Program against [MyNetworkClient] and create a [MyDioNetworkClient] at your
/// composition root. This library has no Flutter dependency.
///
/// Part of the [nexa](https://github.com/Lucifer1091/nexa) package family.
library;

import 'src/core/network_client.dart';
import 'src/dio/dio_network_client.dart';

export 'src/core/index.dart';
export 'src/dio/index.dart';
export 'src/services/ip_address.dart';
export 'src/services/jwt_decoder.dart';
