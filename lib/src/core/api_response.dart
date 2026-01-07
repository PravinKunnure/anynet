import 'api_error.dart';

class ApiResponse<T> {
  final T? data;
  final ApiError? error;
  final int? statusCode;

  bool get isSuccess => error == null;

  ApiResponse.success(this.data, this.statusCode) : error = null;
  ApiResponse.failure(this.error, this.statusCode) : data = null;
}
