import "package:flutter/foundation.dart";
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth/session_controller.dart';
import 'api_exception.dart';

class ApiClient {
  final http.Client httpClient;
  final SessionController sessionController;
  final String baseUrl;

  ApiClient({
    required this.httpClient,
    required this.sessionController,
    required this.baseUrl,
  });

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = true,
  }) {
    return _send(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      authenticated: authenticated,
    );
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    bool authenticated = true,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    bool authenticated = true,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool authenticated = true,
  }) {
    return _send(
      method: 'PATCH',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<dynamic> delete(
    String path, {
    Object? body,
    bool authenticated = true,
  }) {
    return _send(
      method: 'DELETE',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<dynamic> _send({
    required String method,
    required String path,
    Map<String, String>? queryParameters,
    Object? body,
    required bool authenticated,
  }) async {
    final request = http.Request(method, _buildUri(path, queryParameters));
    request.headers.addAll(_headers(authenticated: authenticated));
    if (body != null) {
      request.body = jsonEncode(body);
    }

    debugPrint('[ApiClient] $method $path - Body: ${body != null ? jsonEncode(body) : "null"}');

    late http.Response response;
    try {
      final streamed = await httpClient.send(request);
      response = await http.Response.fromStream(streamed);
    } catch (e) {
      debugPrint('[ApiClient] Connection error: $e');
      throw const ApiException(
        'Không thể kết nối tới Laravel API. Hãy kiểm tra server và API_BASE_URL.',
      );
    }

    debugPrint('[ApiClient] Response status: ${response.statusCode}');
    debugPrint('[ApiClient] Response body: ${response.body}');

    final payload = _decodeResponse(response);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload;
    }

    if (response.statusCode == 401 && authenticated) {
      await sessionController.clearSession();
    }

    final errorMsg = _extractErrorMessage(payload) ??
        'Yêu cầu thất bại với mã ${response.statusCode}.';
    debugPrint('[ApiClient] Error: $errorMsg');
    throw ApiException(
      errorMsg,
      statusCode: response.statusCode,
    );
  }

  Uri _buildUri(String path, Map<String, String>? queryParameters) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalizedPath').replace(
      queryParameters: queryParameters,
    );
  }

  Map<String, String> _headers({required bool authenticated}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    final token = sessionController.token;
    if (authenticated && token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  dynamic _decodeResponse(http.Response response) {
    if (response.body.trim().isEmpty) {
      return null;
    }

    try {
      return jsonDecode(response.body);
    } catch (_) {
      return response.body;
    }
  }

  String? _extractErrorMessage(dynamic payload) {
    if (payload is String && payload.trim().isNotEmpty) {
      return payload;
    }

    if (payload is Map<String, dynamic>) {
      final message = payload['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }

      final errors = payload['errors'];
      if (errors is Map<String, dynamic>) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            return value.first.toString();
          }
        }
      }
    }

    return null;
  }
}
