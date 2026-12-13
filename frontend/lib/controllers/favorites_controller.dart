import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/movie_model.dart';
import '../services/bookings_service.dart';
import '../services/movies_service.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController(
    this._bookingsService,
    this._moviesService, {
    this.onFavoritesChanged,
  });

  final BookingsService _bookingsService;
  final MoviesService _moviesService;
  VoidCallback? onFavoritesChanged;
  void Function(String message)? onError;

  List<MovieModel> _favoriteMovies = [];
  Set<int> _favoriteMovieIds = {};
  final Set<int> _pendingIds = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<MovieModel> get favoriteMovies => _favoriteMovies;
  Set<int> get favoriteMovieIds => _favoriteMovieIds;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isFavorite(int movieId) => _favoriteMovieIds.contains(movieId);
  bool isPending(int movieId) => _pendingIds.contains(movieId);

  void clear() {
    _favoriteMovies = [];
    _favoriteMovieIds = {};
    _pendingIds.clear();
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final list = await _bookingsService.getFavorites();
      _favoriteMovies = list.map((m) => m.copyWith(isFavorite: true)).toList();
      _favoriteMovieIds = list.map((m) => m.id).toSet();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> toggleFavorite(MovieModel movie) async {
    if (_pendingIds.contains(movie.id)) return null;

    final prevMovies = List<MovieModel>.from(_favoriteMovies);
    final prevIds = Set<int>.from(_favoriteMovieIds);
    final wasFavorite = _favoriteMovieIds.contains(movie.id);

    _pendingIds.add(movie.id);
    _errorMessage = null;
    if (wasFavorite) {
      _favoriteMovieIds = Set<int>.from(_favoriteMovieIds)..remove(movie.id);
      _favoriteMovies = _favoriteMovies.where((m) => m.id != movie.id).toList();
    } else {
      _favoriteMovieIds = Set<int>.from(_favoriteMovieIds)..add(movie.id);
      _favoriteMovies = [movie.copyWith(isFavorite: true), ..._favoriteMovies];
    }
    notifyListeners();

    try {
      if (wasFavorite) {
        await _moviesService.removeFavorite(movie.id);
      } else {
        await _moviesService.addFavorite(movie.id);
      }
      await _syncSilently();
      onFavoritesChanged?.call();
      return null;
    } on ApiException catch (e) {
      _favoriteMovies = prevMovies;
      _favoriteMovieIds = prevIds;
      _errorMessage = e.message;
      notifyListeners();
      onError?.call(e.message);
      return e.message;
    } catch (_) {
      _favoriteMovies = prevMovies;
      _favoriteMovieIds = prevIds;
      const msg = 'No se pudo actualizar favoritos.';
      _errorMessage = msg;
      notifyListeners();
      onError?.call(msg);
      return msg;
    } finally {
      _pendingIds.remove(movie.id);
      notifyListeners();
    }
  }

  Future<void> _syncSilently() async {
    try {
      final list = await _bookingsService.getFavorites();
      _favoriteMovies = list.map((m) => m.copyWith(isFavorite: true)).toList();
      _favoriteMovieIds = list.map((m) => m.id).toSet();
    } catch (_) {
      // Keep optimistic state if silent refresh fails transiently
    }
  }
}

