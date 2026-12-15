import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:3333/api/v1';
  static const String localBaseUrl = 'http://localhost:3333/api/v1';

  // Se fija al compilar: --dart-define=API_URL=https://mi-api.com/api/v1
  static const String _definedBaseUrl = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return androidEmulatorBaseUrl;
    }
    return localBaseUrl;
  }

  static const Duration requestTimeout = Duration(seconds: 15);
  static const String tokenStorageKey = 'auth_access_token';

  // Public & User Endpoints
  static const String health = '/health';
  static const String authRegister = '/auth/register';
  static const String authLogin = '/auth/login';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authResetPassword = '/auth/reset-password';
  static const String authLogout = '/auth/logout';
  static const String usersMe = '/users/me';
  static const String movies = '/movies';
  static const String moviesUpcoming = '/movies/upcoming';
  static const String moviesSearch = '/movies/search';
  static const String genres = '/genres';
  static const String recommendations = '/recommendations';
  static const String events = '/events';
  static const String cinemas = '/cinemas';
  static const String showtimes = '/showtimes';
  static const String plans = '/plans';
  static const String favorites = '/favorites';
  static const String reviews = '/reviews';
  static const String snacks = '/snacks';
  static const String reservations = '/reservations';
  static const String myReservations = '/reservations/me';
  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static const String notificationReminders = '/notifications/reminders';

  // Memberships Endpoints
  static const String memberships = '/memberships';
  static const String membershipsMe = '/memberships/me';
  static const String membershipsSubscribe = '/memberships/subscribe';
  static const String membershipsExtend = '/memberships/extend';
  static const String membershipsMeCancel = '/memberships/me/cancel';

  // Admin Endpoints
  static const String adminStats = '/admin/stats';
  static const String adminTmdbSearch = '/admin/tmdb/search';
  static const String adminImportTmdb = '/admin/movies/import-tmdb';
  static const String adminMovies = '/admin/movies';
  static const String adminEvents = '/admin/events';
  static const String adminRooms = '/admin/rooms';
  static const String adminShowtimes = '/admin/showtimes';
  static const String adminValidateTicket = '/admin/tickets/validate';
  static const String adminCoupons = '/admin/coupons';
}
