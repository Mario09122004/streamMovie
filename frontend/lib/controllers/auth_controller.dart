import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/movie_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/movies_service.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._service, [this._moviesService]);

  final AuthService _service;
  final MoviesService? _moviesService;

  UserModel? _user;
  List<String> _loginWallPosters = [];
  bool _postersRequested = false;
  bool _isLoading = false;
  bool _isInitializing = true;
  bool _restoreFailed = false;
  bool _isUpdatingPreferences = false;
  String? _errorMessage;

  UserModel? get user => _user;
  List<String> get loginWallPosters => _loginWallPosters;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;

  /// Hay token pero no se pudo comprobar (sin red o servidor caído).
  bool get restoreFailed => _restoreFailed;
  bool get isUpdatingPreferences => _isUpdatingPreferences;
  String? get errorMessage => _errorMessage;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String? validateFullName(String? value) {
    if (value == null || value.trim().length < 2) {
      return 'Mínimo 2 caracteres';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || !_emailRegex.hasMatch(trimmed)) {
      return 'Ingresa un correo válido (ej. usuario@dominio.com)';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.length < 6) {
      return 'Mínimo 6 caracteres';
    }
    return null;
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  static const String _tmdbPosterBase = 'https://image.tmdb.org/t/p/w500';
  static const List<String> _fallbackWallPosters = [
    '$_tmdbPosterBase/8b8R8l88Qje9dn9OE8PY05Nxl1X.jpg',
    '$_tmdbPosterBase/vpnVM9B6NMmQpWeZvzLvDESb2QY.jpg',
    '$_tmdbPosterBase/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
    '$_tmdbPosterBase/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg',
    '$_tmdbPosterBase/wTnV3PCVW5O92JMrFvvrRcV39RU.jpg',
    '$_tmdbPosterBase/aosm8NMQ3UyoBVpSxyimorCQykC.jpg',
    '$_tmdbPosterBase/lqoMzCcZYEFK729d6qzt349fB4o.jpg',
    '$_tmdbPosterBase/74xTEgt7R36Fpooo50r9T25onhq.jpg',
    '$_tmdbPosterBase/62HCnUTziyWcpDaBO2i1DX17ljH.jpg',
    '$_tmdbPosterBase/8Vt6mWEReuy4Of61Lnj5Xj704m8.jpg',
    '$_tmdbPosterBase/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
    '$_tmdbPosterBase/iuFNMS8U5cb6xfzi51Dbkovj7vM.jpg',
    '$_tmdbPosterBase/t6HIqrRAclMCA60NsSmeqe9RmNV.jpg',
    '$_tmdbPosterBase/vZloFAK7NmvMGKE7VkF5UHaz0I.jpg',
    '$_tmdbPosterBase/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
    '$_tmdbPosterBase/edv5CZvWj09upOsy2Y6IwDhK8bt.jpg',
    '$_tmdbPosterBase/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg',
    '$_tmdbPosterBase/39wmItIWsg5sZMyRUHLkWBcuVCM.jpg',
    '$_tmdbPosterBase/2cxhvwyEwRlysAmRH4iodkvo0z5.jpg',
    '$_tmdbPosterBase/xDGbZ0JJ3mYaGKy4Nzd9Kph6M9L.jpg',
    '$_tmdbPosterBase/4YZpsylmjHbqeWzjKpUEF8gcLNW.jpg',
    '$_tmdbPosterBase/lurEK87kukWNaHd0zYnsi3yzJrs.jpg',
    '$_tmdbPosterBase/d8Ryb8AunYAuycVKDp5HNIW9zK2.jpg',
    '$_tmdbPosterBase/i47IUSsN126K11JUzqQIOi1Mg1M.jpg',
    '$_tmdbPosterBase/5qGIxdEO841C0tdY8vOdLoRVrr0.jpg',
    '$_tmdbPosterBase/b33nnKl1GSFbao4l3fZDDqsMx0F.jpg',
  ];

  Future<void> loadLoginPosterWall() async {
    if (_postersRequested || _moviesService == null) return;
    _postersRequested = true;
    try {
      final results = await Future.wait([
        _moviesService.getMovies(limit: 50),
        _moviesService.getUpcoming(),
      ]);
      final combined = <MovieModel>[...results[0], ...results[1]];
      final seen = <String>{};
      final unique = combined
          .map((m) => m.posterUrl?.trim() ?? '')
          .where((url) => url.isNotEmpty && seen.add(url))
          .take(30)
          .toList();
      for (final fallback in _fallbackWallPosters) {
        if (unique.length >= 28) break;
        if (seen.add(fallback)) unique.add(fallback);
      }
      _loginWallPosters = unique;
      notifyListeners();
    } catch (_) {
      _loginWallPosters = List.unmodifiable(_fallbackWallPosters);
      notifyListeners();
    }
  }

  Future<void> restoreSession() async {
    _isInitializing = true;
    _restoreFailed = false;
    notifyListeners();
    try {
      if (await _service.hasToken()) {
        _user = await _service.getMe();
      }
    } catch (e) {
      _user = null;
      // Con 401 el token ya se borró y toca iniciar sesión.
      _restoreFailed = e is! ApiException || e.statusCode != 401;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    return _runAuthAction(() => _service.login(email, password));
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    return _runAuthAction(
      () => _service.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
      ),
    );
  }

  Future<bool> updateProfile({
    String? fullName,
    String? phone,
    List<int>? preferredGenres,
  }) async {
    return _runAuthAction(
      () => _service.updateProfile(
        fullName: fullName,
        phone: phone,
        preferredGenres: preferredGenres,
      ),
    );
  }

  Future<bool> togglePreferredGenre(int genreId) async {
    if (_user == null || _isUpdatingPreferences) return false;
    final next = Set<int>.from(_user!.preferredGenres);
    if (!next.add(genreId)) {
      next.remove(genreId);
    }
    _isUpdatingPreferences = true;
    notifyListeners();
    try {
      _user = await _service.updateProfile(preferredGenres: next.toList());
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isUpdatingPreferences = false;
      notifyListeners();
    }
  }

  void expireSession() {
    if (_user == null) return;
    _user = null;
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _service.logout();
    } catch (_) {
      // Clear local session regardless of network errors
    } finally {
      _user = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _runAuthAction(Future<UserModel> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _user = await action();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo completar la operación.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

