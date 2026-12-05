import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.details,
  });

  final String message;
  final int? statusCode;
  final dynamic details;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConstants.tokenStorageKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConstants.tokenStorageKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiConstants.tokenStorageKey);
  }

  Future<Map<String, String>> _buildHeaders({
    Map<String, String>? extraHeaders,
    bool includeAuth = true,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }

    return headers;
  }

  Uri _buildUri(String path, [Map<String, dynamic>? queryParameters]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('${ApiConstants.baseUrl}$normalizedPath');

    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(
      queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    return _sendRequest(
      () async => _httpClient
          .get(
            _buildUri(path, queryParameters),
            headers: await _buildHeaders(
              extraHeaders: headers,
              includeAuth: includeAuth,
            ),
          )
          .timeout(ApiConstants.requestTimeout),
    );
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    return _sendRequest(
      () async => _httpClient
          .post(
            _buildUri(path, queryParameters),
            headers: await _buildHeaders(
              extraHeaders: headers,
              includeAuth: includeAuth,
            ),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConstants.requestTimeout),
    );
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    return _sendRequest(
      () async => _httpClient
          .put(
            _buildUri(path, queryParameters),
            headers: await _buildHeaders(
              extraHeaders: headers,
              includeAuth: includeAuth,
            ),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConstants.requestTimeout),
    );
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    return _sendRequest(
      () async => _httpClient
          .patch(
            _buildUri(path, queryParameters),
            headers: await _buildHeaders(
              extraHeaders: headers,
              includeAuth: includeAuth,
            ),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConstants.requestTimeout),
    );
  }

  Future<dynamic> delete(
    String path, {
    Object? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool includeAuth = true,
  }) async {
    return _sendRequest(
      () async => _httpClient
          .delete(
            _buildUri(path, queryParameters),
            headers: await _buildHeaders(
              extraHeaders: headers,
              includeAuth: includeAuth,
            ),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConstants.requestTimeout),
    );
  }

  Future<dynamic> _sendRequest(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn();
      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException(
        message: 'La solicitud excedió el tiempo de espera.',
      );
    } on SocketException {
      throw ApiException(
        message: 'No se pudo conectar con el servidor. Verifica tu conexión.',
      );
    } on http.ClientException catch (e) {
      throw ApiException(message: 'Error de red: ${e.message}');
    } on FormatException {
      throw ApiException(
        message: 'La respuesta del servidor no tiene un formato válido.',
      );
    }
  }

  dynamic _handleResponse(http.Response response) {
    final decoded =
        response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String errorMessage = 'Error inesperado del servidor (${response.statusCode}).';
    if (decoded is Map<String, dynamic>) {
      if (decoded['message'] is String) {
        errorMessage = decoded['message'] as String;
      } else if (decoded['errors'] is List && (decoded['errors'] as List).isNotEmpty) {
        final firstError = (decoded['errors'] as List).first;
        if (firstError is Map<String, dynamic> && firstError['message'] is String) {
          errorMessage = firstError['message'] as String;
        }
      }
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: errorMessage,
      details: decoded,
    );
  }

  void dispose() {
    _httpClient.close();
  }
}

