import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../services/movies_service.dart';

class MoviesController extends ChangeNotifier {
  MoviesController(this._service);

  final MoviesService _service;

  List<GenreModel> _genres = [];
  List<MovieModel> _featured = [];
  List<MovieModel> _nowPlaying = [];
  List<MovieModel> _upcoming = [];
  List<MovieModel> _recommendations = [];
  bool _isLoading = false;
  bool _isRecommendationsLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  int? _selectedGenreId;
  int? _selectedYear;
  Timer? _debounce;

  List<GenreModel> get genres => _genres;
  List<MovieModel> get featured => _featured;
  List<MovieModel> get nowPlaying => _nowPlaying;
  List<MovieModel> get upcoming => _upcoming;
  List<MovieModel> get recommendations => _recommendations;
  bool get isRecommendationsLoading => _isRecommendationsLoading;
  bool get isColdStartRecommendations =>
      _recommendations.isNotEmpty && _recommendations.every((m) => m.isColdStart);

  /// Interleaves up to 3 active now-playing titles with up to 3 upcoming
  /// premieres for balanced hero carousel rotation.
  List<MovieModel> get heroCarouselMovies {
    final activePool = _featured.isNotEmpty
        ? [
            ..._featured,
            ..._nowPlaying.where((m) => !_featured.any((f) => f.id == m.id)),
          ]
        : _nowPlaying;
    final nowSlice = activePool.take(3).toList();
    final upSlice = _upcoming.take(3).toList();
    final combined = <MovieModel>[];
    final seenIds = <int>{};
    final maxLen = nowSlice.length > upSlice.length ? nowSlice.length : upSlice.length;
    for (var i = 0; i < maxLen; i++) {
      if (i < nowSlice.length && seenIds.add(nowSlice[i].id)) {
        combined.add(nowSlice[i]);
      }
      if (i < upSlice.length && seenIds.add(upSlice[i].id)) {
        combined.add(upSlice[i]);
      }
    }
    return combined;
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int? get selectedGenreId => _selectedGenreId;
  int? get selectedYear => _selectedYear;
  bool get isFiltering =>
      _searchQuery.trim().isNotEmpty ||
      _selectedGenreId != null ||
      _selectedYear != null;

  Future<void> loadInitialCatalog() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await Future.wait([
        _service.getGenres(),
        _service.getMovies(status: 'now_playing', featured: true, limit: 12),
        _service.getMovies(
          status: 'now_playing',
          search: _searchQuery,
          genreId: _selectedGenreId,
          year: _selectedYear,
          limit: 50,
        ),
        _service.getUpcoming(),
      ]);
      _genres = res[0] as List<GenreModel>;
      _featured = res[1] as List<MovieModel>;
      _nowPlaying = res[2] as List<MovieModel>;
      _upcoming = res[3] as List<MovieModel>;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudo cargar el catálogo.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNowPlaying() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final hasSearch = _searchQuery.trim().isNotEmpty;
      _nowPlaying = await _service.getMovies(
        status: hasSearch ? null : 'now_playing',
        search: _searchQuery,
        genreId: _selectedGenreId,
        year: _selectedYear,
        limit: 50,
      );
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUpcoming() async {
    _isLoading = true;
    notifyListeners();
    try {
      _upcoming = await _service.getUpcoming();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRecommendations() async {
    _isRecommendationsLoading = true;
    notifyListeners();
    try {
      if (_genres.isEmpty) {
        final results = await Future.wait([
          _service.getRecommendations(),
          _service.getGenres(),
        ]);
        _recommendations = results[0] as List<MovieModel>;
        _genres = results[1] as List<GenreModel>;
      } else {
        _recommendations = await _service.getRecommendations();
      }
    } catch (_) {
      // Ignored gracefully
    } finally {
      _isRecommendationsLoading = false;
      notifyListeners();
    }
  }

  void onSearchChanged(String query) {
    _searchQuery = query;
    notifyListeners();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), fetchNowPlaying);
  }

  void selectGenre(int? genreId) {
    _selectedGenreId = _selectedGenreId == genreId ? null : genreId;
    fetchNowPlaying();
  }

  void selectYear(int? year) {
    _selectedYear = year;
    fetchNowPlaying();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedGenreId = null;
    _selectedYear = null;
    fetchNowPlaying();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

