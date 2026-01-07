import 'dart:developer';
import 'anynet_interceptor.dart';
import '../core/api_request.dart';
import '../core/api_response.dart';
import '../core/api_error.dart';

class LoggingInterceptor extends AnyNetInterceptor {
  @override
  Future<ApiRequest> onRequest(ApiRequest request) async {
    log('[AnyNet] → ${request.method} ${request.url}');
    if (request.body != null) log('[AnyNet] Request Body: ${request.body}');
    return request;
  }

  @override
  Future<ApiResponse> onResponse(ApiResponse response) async {
    log('[AnyNet] ← ${response.statusCode}');
    if (response.data != null) log('[AnyNet] Response Data: ${response.data}');
    return response;
  }

  @override
  Future<ApiError> onError(ApiError error) async {
    log('[AnyNet] ✖ Error: ${error.type} - ${error.message}');
    return error;
  }
}
