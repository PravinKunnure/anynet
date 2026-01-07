import '../core/api_request.dart';
import '../core/api_response.dart';
import '../core/api_error.dart';

abstract class AnyNetInterceptor {
  /// Called before request is sent
  Future<ApiRequest> onRequest(ApiRequest request) async => request;

  /// Called after response is received
  Future<ApiResponse> onResponse(ApiResponse response) async => response;

  /// Called if request fails
  Future<ApiError> onError(ApiError error) async => error;
}
