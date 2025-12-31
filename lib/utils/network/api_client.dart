import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:project_startup/utils/helper/sharedprefStorage.dart';
import 'package:project_startup/utils/mixin/connectivity_mixin.dart';
import 'package:project_startup/utils/network/api_response.dart';

class ApiClient with ConnectivityMixin {
  final String baseUrl;
  final http.Client _client;
  final bool shouldAuthenticate;

  ApiClient({
    required this.baseUrl,
    http.Client? client,
    this.shouldAuthenticate = true,
  }) : _client = client ?? http.Client();

  Future<ApiResponse<T>> get<T>(
    String endPoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryparams,
    required T Function(dynamic) fromJson,
  }) async {
    if (!(await isConnected)) {
      return noInternetResponse();
    }

    try {
      final uri = Uri.parse(
        '$baseUrl$endPoint',
      ).replace(queryParameters: queryparams);
      final authHeader = await _getHeaders(headers);

      final response = await _client.get(uri, headers: authHeader);
      return _handleResponse(response, fromJson);
    } catch (e) {
      return ApiResponse.error(message: "Something went wrong", error: e);
    }
  }

  // Generic POST
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, String>? headers,
    Object? body,
    required T Function(dynamic) fromJson,
  }) async {
    if (!(await isConnected)) {
      return noInternetResponse();
    }

    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await _client.post(
        uri,
        headers: headers ?? {'Content-Type': 'application/json'},
        body: body is Map ? jsonEncode(body) : body,
      );

      return _handleResponse(response, fromJson);
    } catch (e) {
      return ApiResponse.error(
        message: "Connection problem post not working",
        error: e,
      );
    }
  }

  // Common header
  Future<Map<String, String>> _getHeaders(
    Map<String, String>? additionalHeaders,
  ) async {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (shouldAuthenticate) {
      final token = await SharedprefStorage.instance.getString("accessToken");
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }

    return headers;
  }

  // Common response handler
  ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(dynamic) fromJson,
  ) {
    final statusCode = response.statusCode;

    if (statusCode == 200 || statusCode == 201 || statusCode == 204) {
      if (response.body.isEmpty) {
        return ApiResponse.success(data: null as T, statusCode: statusCode);
      }

      final json = jsonDecode(response.body);
      final data = fromJson(json);
      return ApiResponse.success(
        data: data,
        statusCode: statusCode,
        message: json['message'] ?? "",
      );
    } else if (statusCode == 401) {
      final SharedprefStorage sharedprefStorage = SharedprefStorage.instance;
      dynamic errorJson;

      try {
        errorJson = jsonDecode(response.body);
      } catch (_) {
        errorJson = response.body;
      }

      return ApiResponse.error(
        message: errorJson['message'] ?? "you are not authenticated",
        statusCode: statusCode,
        error: errorJson,
      );
    } else {
      dynamic errorJson;
      try {
        errorJson = jsonDecode(response.body);
      } catch (_) {
        errorJson = response.body;
      }

      return ApiResponse.error(
        message:
            errorJson['message'] ?? "Something went wrong. Please try again",
        statusCode: statusCode,
        error: errorJson,
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
