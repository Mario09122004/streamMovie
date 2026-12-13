import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

class ApiException implements Exception {
  ApiException({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  /// Se invoca cuando el servidor rechaza un token enviado (vencido o revocado).
  void Function()? onSessionExpired;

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

  Future<Map<String, String>> _headers(bool includeAuth) async {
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
    return headers;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('${ApiConstants.baseUrl}$cleanPath');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) =>
      _send(() async => _httpClient.get(
            _uri(path, queryParameters),
            headers: await _headers(true),
          ));

  Future<dynamic> post(String path, {Object? body, bool includeAuth = true}) =>
      _send(() async => _httpClient.post(
            _uri(path),
            headers: await _headers(includeAuth),
            body: body != null ? jsonEncode(body) : null,
          ));

  Future<dynamic> put(String path, {Object? body}) =>
      _send(() async => _httpClient.put(
            _uri(path),
            headers: await _headers(true),
            body: body != null ? jsonEncode(body) : null,
          ));

  Future<dynamic> patch(String path, {Object? body}) =>
      _send(() async => _httpClient.patch(
            _uri(path),
            headers: await _headers(true),
            body: body != null ? jsonEncode(body) : null,
          ));

  Future<dynamic> delete(String path) =>
      _send(() async => _httpClient.delete(
            _uri(path),
            headers: await _headers(true),
          ));

  Future<dynamic> _send(Future<http.Response> Function() fn) async {
    try {
      final res = await fn().timeout(ApiConstants.requestTimeout);
      final body = res.body.isNotEmpty ? jsonDecode(res.body) : null;
      if (res.statusCode >= 200 && res.statusCode < 300) return body;
      if (res.statusCode == 401 &&
          (res.request?.headers.containsKey('Authorization') ?? false)) {
        await clearToken();
        onSessionExpired?.call();
      }
      throw ApiException(
        statusCode: res.statusCode,
        message: _extractErrorMessage(body, res.statusCode),
      );
    } on TimeoutException {
      throw ApiException(message: 'La solicitud excedió el tiempo de espera.');
    } on SocketException {
      throw ApiException(message: 'No se pudo conectar con el servidor.');
    } on http.ClientException catch (e) {
      throw ApiException(message: 'Error de red: ${e.message}');
    }
  }

  String _extractErrorMessage(dynamic body, int statusCode) {
    if (body is Map<String, dynamic>) {
      if (body['message'] is String) return body['message'] as String;
      if (body['errors'] is List && (body['errors'] as List).isNotEmpty) {
        final first = (body['errors'] as List).first;
        if (first is Map<String, dynamic> && first['message'] is String) {
          return first['message'] as String;
        }
      }
    }
    return 'Error del servidor ($statusCode).';
  }
}
