enum ApiErrorType {
  network,
  timeout,
  server,
  unauthorized,
  parsing,
  offline,
  unknown,
}

class ApiError {
  final ApiErrorType type;
  final String message;
  final dynamic raw;

  ApiError({required this.type, required this.message, this.raw});
}
