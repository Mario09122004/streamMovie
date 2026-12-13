import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/review_model.dart';
import '../models/showtime_model.dart';
import '../services/movies_service.dart';

class MovieDetailController extends ChangeNotifier {
  MovieDetailController(this._service, [this._currentUserId]);

  final MoviesService _service;
  final int? _currentUserId;

  MovieDetailModel? _detail;
  DateTime? _selectedDate;
  bool _isLoading = false;
  bool _isBusy = false;
  bool _isSubmittingReview = false;
  bool _isModalOpen = false;
  String? _errorMessage;
  String? _reviewErrorMessage;

  MovieDetailModel? get detail => _detail;
  DateTime? get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  bool get isBusy => _isBusy;
  bool get isSubmittingReview => _isSubmittingReview;
  bool get isModalOpen => _isModalOpen;
  String? get errorMessage => _errorMessage;
  String? get reviewErrorMessage => _reviewErrorMessage;

  ReviewModel? get currentUserReview {
    if (_currentUserId == null || _detail == null) return null;
    for (final review in _detail!.reviews) {
      if (review.userId == _currentUserId) return review;
    }
    return null;
  }

  bool get hasCurrentUserReviewed => currentUserReview != null;

  void setModalOpen(bool value) {
    if (_isModalOpen == value) return;
    _isModalOpen = value;
    notifyListeners();
  }

  List<DateTime> get availableDates {
    final showtimes = _detail?.showtimes ?? const [];
    final seen = <String, DateTime>{};
    for (final st in showtimes) {
      final local = st.startsAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      seen.putIfAbsent('${day.year}-${day.month}-${day.day}', () => day);
    }
    return seen.values.toList()..sort();
  }

  List<ShowtimeModel> get filteredShowtimes {
    final showtimes = _detail?.showtimes ?? const [];
    final target = _selectedDate;
    if (target == null) return showtimes;
    return showtimes.where((st) {
      final local = st.startsAt.toLocal();
      return local.year == target.year && local.month == target.month && local.day == target.day;
    }).toList();
  }

  String formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diffDays = date.difference(today).inDays;
    if (diffDays == 0) return 'Hoy';
    if (diffDays == 1) return 'Mañana';
    const weekdays = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    const months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return '${weekdays[date.weekday - 1]} ${date.day} ${months[date.month - 1]}';
  }

  void selectDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void clearReviewError() {
    _reviewErrorMessage = null;
    notifyListeners();
  }

  Future<void> loadDetail(int movieId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _detail = await _service.getMovieDetail(movieId);
      _initDefaultSelectedDate();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudo cargar la película.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _initDefaultSelectedDate() {
    final dates = availableDates;
    if (dates.isEmpty) {
      _selectedDate = null;
      return;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final hasToday = dates.any((d) => d.year == today.year && d.month == today.month && d.day == today.day);
    _selectedDate = hasToday ? today : dates.first;
  }

  Future<String?> toggleFavorite(int movieId) async {
    final movie = _detail?.movie;
    if (movie == null || _isBusy) return null;
    _isBusy = true;
    notifyListeners();
    try {
      if (movie.isFavorite) {
        await _service.removeFavorite(movieId);
      } else {
        await _service.addFavorite(movieId);
      }
      await loadDetail(movieId);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<String?> deleteReview(int reviewId) async {
    try {
      await _service.deleteReview(reviewId);
    } on ApiException catch (e) {
      return e.message;
    }
    final current = _detail;
    if (current != null) {
      _setReviews(current, current.reviews.where((r) => r.id != reviewId).toList());
      notifyListeners();
    }
    return null;
  }

  void _setReviews(MovieDetailModel current, List<ReviewModel> reviews) {
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    final avg = reviews.isEmpty ? 0.0 : double.parse((total / reviews.length).toStringAsFixed(1));
    _detail = current.copyWith(
      movie: current.movie.copyWith(avgRating: avg, reviewsCount: reviews.length),
      reviews: reviews,
    );
  }

  Future<bool> submitReview(
    int movieId,
    int rating,
    String comment, {
    int? editingReviewId,
  }) async {
    final trimmed = comment.trim();
    if (trimmed.length < 3) {
      _reviewErrorMessage = 'Escribe al menos 3 caracteres para publicar tu reseña.';
      notifyListeners();
      return false;
    }
    if (_isSubmittingReview) return false;

    _isSubmittingReview = true;
    _reviewErrorMessage = null;
    notifyListeners();
    try {
      final saved = editingReviewId != null
          ? await _service.updateReview(editingReviewId, rating, trimmed)
          : await _service.postReview(movieId, rating, trimmed);
      final current = _detail;
      if (current != null) {
        final updatedReviews = editingReviewId != null
            ? current.reviews.map((r) => r.id == saved.id ? saved : r).toList()
            : <ReviewModel>[saved, ...current.reviews];
        _setReviews(current, updatedReviews);
      }
      return true;
    } on ApiException catch (e) {
      _reviewErrorMessage = e.message;
      return false;
    } catch (_) {
      _reviewErrorMessage = 'No se pudo publicar la reseña. Intenta de nuevo.';
      return false;
    } finally {
      _isSubmittingReview = false;
      notifyListeners();
    }
  }
}
