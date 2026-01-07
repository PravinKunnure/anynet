import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:anynet/anynet.dart';

class AnyNetClient {
  final String? baseUrl;
  final Map<String, String> defaultHeaders;
  final Duration defaultTimeout;
  final List<AnyNetInterceptor> interceptors;
  final RetryPolicy retryPolicy;
  final RequestCache? cache;

  AnyNetClient({
    this.baseUrl,
    this.defaultHeaders = const {},
    this.defaultTimeout = const Duration(seconds: 10),
    this.interceptors = const [],
    this.retryPolicy = const RetryPolicy(),
    this.cache,
  });

  Future<ApiResponse<T>> send<T>(
    ApiRequest request, {
    required T Function(dynamic json) mapper,
  }) async {
    // 1️⃣ Apply base URL + default headers
    final url = (baseUrl != null
        ? Uri.parse(baseUrl!).resolveUri(request.fullUrl)
        : request.fullUrl);

    final headers = {...defaultHeaders, ...request.headers};
    final reqTimeout = request.timeout ?? defaultTimeout;

    var req = ApiRequest(
      url: url,
      method: request.method,
      headers: headers,
      body: request.body,
      cacheable: request.cacheable,
      timeout: reqTimeout,
      cancelToken: request.cancelToken,
      queryParameters: request.queryParameters,
    );

    // 2️⃣ Apply request interceptors
    for (final i in interceptors) {
      req = await i.onRequest(req);
    }

    // 3️⃣ Check connectivity
    if (!await ConnectivityChecker.isOnline()) {
      final error = ApiError(
        type: ApiErrorType.offline,
        message: 'No internet',
      );
      for (final i in interceptors) {
        await i.onError(error);
      }
      return ApiResponse.failure(error, null);
    }

    final cacheKey = req.url.toString();

    // 4️⃣ Check cache
    if (req.cacheable && cache != null) {
      final cached = await cache!.read(cacheKey);
      if (cached != null) {
        return ApiResponse.success(mapper(cached), 200);
      }
    }

    // 5️⃣ Retry loop
    for (int attempt = 0; attempt <= retryPolicy.maxRetries; attempt++) {
      try {
        req.cancelToken?.throwIfCancelled();

        // --- Make HTTP request ---
        final client = HttpClient();
        final httpRequest = await client.openUrl(
          req.method.name.toUpperCase(),
          req.url,
        );
        req.headers.forEach(httpRequest.headers.set);

        if (req.body != null) {
          if (req.body is FormData) {
            // TODO: Implement multipart/form-data here
          } else {
            httpRequest.add(utf8.encode(jsonEncode(req.body)));
          }
        }

        final httpResponse = await httpRequest.close().timeout(reqTimeout);

        final body = await utf8.decodeStream(httpResponse);
        dynamic json;
        try {
          json = jsonDecode(body);
        } catch (_) {
          json = body; // fallback if response is not JSON
        }

        ApiResponse<T> apiResponse = ApiResponse.success(
          mapper(json),
          httpResponse.statusCode,
        );

        // Apply response interceptors
        for (final i in interceptors) {
          apiResponse = await i.onResponse(apiResponse) as ApiResponse<T>;
        }

        // Save to cache
        if (req.cacheable && cache != null) {
          await cache!.save(cacheKey, json);
        }

        return apiResponse;
      } catch (e) {
        if (e is CancelledException) {
          return ApiResponse.failure(
            ApiError(type: ApiErrorType.unknown, message: 'Request cancelled'),
            null,
          );
        }

        if (attempt == retryPolicy.maxRetries) {
          final error = ApiError(
            type: ApiErrorType.network,
            message: e.toString(),
          );
          for (final i in interceptors) {
            await i.onError(error);
          }
          return ApiResponse.failure(error, null);
        }

        // Exponential backoff before retry
        await Future.delayed(retryPolicy.delayForAttempt(attempt));
      }
    }

    return ApiResponse.failure(
      ApiError(type: ApiErrorType.unknown, message: 'Unknown error'),
      null,
    );
  }
}
