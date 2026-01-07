import '../utils/cancel_token.dart';
import 'http_method.dart';

class ApiRequest {
  final Uri url;
  final HttpMethod method;
  final Map<String, String> headers;
  final dynamic body; // Can be Map, FormData, bytes
  final bool cacheable;
  final Map<String, dynamic>? queryParameters;
  final Duration? timeout;
  final CancelToken? cancelToken;

  ApiRequest({
    required this.url,
    this.method = HttpMethod.get,
    this.headers = const {},
    this.body,
    this.cacheable = false,
    this.queryParameters,
    this.timeout,
    this.cancelToken,
  });

  Uri get fullUrl {
    if (queryParameters == null || queryParameters!.isEmpty) {
      return url;
    }
    return url.replace(
      queryParameters: queryParameters!.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
    );
  }
}
