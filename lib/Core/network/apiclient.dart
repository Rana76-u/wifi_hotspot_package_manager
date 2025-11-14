import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:wifi_hotspot_package_manager/Core/constants/api/api_constants.dart';

class ApiResult<T> {
  final T? data;
  final String? error;
  final int? statusCode;
  final bool isSuccess;

  ApiResult.success(this.data, this.statusCode)
    : isSuccess = true,
      error = null;

  ApiResult.failure(this.error, this.statusCode)
    : isSuccess = false,
      data = null;
}

enum HttpMethod { get, post, put, delete }

class ApiClient {
  final http.Client _client;
  final String baseUrl = ApiConstants().baseUrl;
  final String apiKey = ApiConstants().apiKey;

  ApiClient({required http.Client? client}) : _client = client ?? http.Client();

  Future<ApiResult<T>> request<T>({
    required String endpoint,
    required HttpMethod method,
    Map<String, dynamic>? body,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final header = {'Content-Type': 'application/json', 'apiKey': apiKey};

    try {
      final http.Response response;

      switch (method) {
        case HttpMethod.get:
          response = await _client.get(url, headers: header).timeout(timeout);
        case HttpMethod.post:
          response = await _client
              .post(
                url,
                headers: header,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(timeout);
        case HttpMethod.put:
          response = await _client
              .put(
                url,
                headers: header,
                body: body != null ? jsonEncode(body) : null,
              )
              .timeout(timeout);
        case HttpMethod.delete:
          response = await _client
              .delete(url, headers: header)
              .timeout(timeout);
      }
      // Handle successful responses (200-299)
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return ApiResult.success(null, response.statusCode);
        }

        try {
          final data = jsonDecode(response.body);
          return ApiResult.success(data as T, response.statusCode);
        } catch (e) {
          return ApiResult.failure(
            'Failed to parse response: $e',
            response.statusCode,
          );
        }
      }

      return ApiResult.failure(
        'Request failed: ${response.body}',
        response.statusCode,
      );
    } on TimeoutException {
      return ApiResult.failure('Request timeout', null);
    } on SocketException {
      return ApiResult.failure('No internet connection', null);
    } catch (e) {
      return ApiResult.failure('Unexpected error: $e', null);
    }
  }

  void dispose() => _client.close();
}
