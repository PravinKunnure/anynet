import 'package:anynet/anynet.dart';

class AnyNet {
  final AnyNetClient _client;

  AnyNet(this._client);

  // -------------------------
  // GET
  // -------------------------
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, String>? headers,
    bool cacheable = false,
    Duration? timeout,
    required T Function(dynamic json) mapper,
  }) {
    return _client.send<T>(
      ApiRequest(
        url: Uri.parse(path),
        method: HttpMethod.get,
        headers: headers ?? const {},
        cacheable: cacheable,
        timeout: timeout,
      ),
      mapper: mapper,
    );
  }

  // -------------------------
  // POST
  // -------------------------
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, String>? headers,
    Duration? timeout,
    required T Function(dynamic json) mapper,
  }) {
    return _client.send<T>(
      ApiRequest(
        url: Uri.parse(path),
        method: HttpMethod.post,
        headers: headers ?? const {'Content-Type': 'application/json'},
        body: data,
        timeout: timeout,
      ),
      mapper: mapper,
    );
  }

  // -------------------------
  // PUT
  // -------------------------
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, String>? headers,
    required T Function(dynamic json) mapper,
  }) {
    return _client.send<T>(
      ApiRequest(
        url: Uri.parse(path),
        method: HttpMethod.put,
        headers: headers ?? const {'Content-Type': 'application/json'},
        body: data,
      ),
      mapper: mapper,
    );
  }

  // -------------------------
  // DELETE
  // -------------------------
  Future<ApiResponse<T>> delete<T>(
    String path, {
    Map<String, String>? headers,
    required T Function(dynamic json) mapper,
  }) {
    return _client.send<T>(
      ApiRequest(
        url: Uri.parse(path),
        method: HttpMethod.delete,
        headers: headers ?? const {},
      ),
      mapper: mapper,
    );
  }
}
