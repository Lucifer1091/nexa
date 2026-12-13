import 'download_request.dart';
import 'download_result.dart';
import 'network_request.dart';
import 'network_response.dart';
import 'network_response_decoder.dart';

/// Public contract implemented by concrete network transports.
abstract interface class MyNetworkClient {
  /// Executes [request] and decodes the raw payload with [decoder].
  Future<MyNetworkResponse<T>> send<T>(
    MyNetworkRequest request, {
    required MyNetworkResponseDecoder<T> decoder,
  });

  /// Downloads a file and returns a cross-platform file result.
  Future<MyDownloadResult> download(MyDownloadRequest request);

  /// Removes every cached response, for example when the user signs out.
  Future<void> clearCache();
}
