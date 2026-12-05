import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:3333/api/v1';
  static const String localBaseUrl = 'http://localhost:3333/api/v1';

  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return androidEmulatorBaseUrl;
    }
    return localBaseUrl;
  }

  static const Duration requestTimeout = Duration(seconds: 15);
  static const String tokenStorageKey = 'auth_access_token';

  // Endpoints
  static const String health = '/health';
  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authLogout = '/auth/logout';
  static const String usersMe = '/users/me';
  static const String movies = '/movies';
  static const String genres = '/genres';
  static const String events = '/events';
  static const String cinemas = '/cinemas';
  static const String showtimes = '/showtimes';
  static const String favorites = '/favorites';
  static const String reviews = '/reviews';
  static const String reservations = '/reservations';
}

