import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/movie_model.dart';
import '../models/ticket_validation_result.dart';
import '../services/admin_service.dart';

class AdminController extends ChangeNotifier {
  AdminController(this._service);

  final AdminService _service;

  Map<String, dynamic> _stats = {};
  List<TmdbPreviewModel> _tmdbResults = [];
  bool _isLoading = false;
  bool _isSearching = false;
  bool _isImporting = false;
  bool _isValidatingTicket = false;
  String? _errorMessage;
  TicketValidationResult? _lastValidationResult;
  String? _validationError;

  Map<String, dynamic> get stats => _stats;
  List<TmdbPreviewModel> get tmdbResults => _tmdbResults;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  bool get isImporting => _isImporting;
  bool get isValidatingTicket => _isValidatingTicket;
  String? get errorMessage => _errorMessage;
  TicketValidationResult? get lastValidationResult => _lastValidationResult;
  String? get validationError => _validationError;

  Future<void> loadStats() async {
    _isLoading = true;
    notifyListeners();
    try {
      _stats = await _service.getStats();
    } catch (_) {
      // Handled silently on stats
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchTmdb(String query) async {
    if (query.trim().isEmpty) return;
    _isSearching = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _tmdbResults = await _service.searchTmdb(query);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  Future<String?> importMovie(int tmdbId, String status) async {
    _isImporting = true;
    notifyListeners();
    try {
      await _service.importTmdbMovie(
        tmdbId: tmdbId,
        status: status,
        isFeatured: status == 'now_playing',
      );
      await loadStats();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isImporting = false;
      notifyListeners();
    }
  }

  Future<String?> toggleFeatured(MovieModel movie) async {
    try {
      await _service.updateMovie(movie.id, {'isFeatured': !movie.isFeatured});
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> deleteMovie(int id) async {
    try {
      await _service.deleteMovie(id);
      await loadStats();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> createEvent({
    required String title,
    required String description,
    required String eventType,
    required DateTime eventDate,
    required double price,
    int? cinemaId,
    String? imageUrl,
  }) async {
    try {
      final payload = <String, dynamic>{
        'title': title,
        'description': description,
        'eventType': eventType,
        'eventDate': eventDate.toUtc().toIso8601String(),
        'price': price,
        'cinemaId': ?cinemaId,
        if (imageUrl != null && imageUrl.trim().isNotEmpty)
          'imageUrl': imageUrl.trim(),
      };
      await _service.createEvent(payload);
      await loadStats();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> createRoom({
    required int cinemaId,
    required String name,
    required String roomType,
  }) async {
    try {
      await _service.createRoom({
        'cinemaId': cinemaId,
        'name': name,
        'roomType': roomType,
        'totalRows': 6,
        'seatsPerRow': 8,
      });
      await loadStats();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> createShowtime({
    required int movieId,
    required int roomId,
    required DateTime startsAt,
    required String language,
    required String format,
    required double price,
  }) async {
    try {
      await _service.createShowtime({
        'movieId': movieId,
        'roomId': roomId,
        'startsAt': startsAt.toIso8601String(),
        'language': language,
        'format': format,
        'price': price,
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  void resetValidationState() {
    _lastValidationResult = null;
    _validationError = null;
    notifyListeners();
  }

  String extractTicketCode(String rawCode) {
    final trimmed = rawCode.trim();
    if (trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          final inner = decoded['reservationCode'] ?? decoded['code'];
          if (inner != null) return inner.toString().trim().toUpperCase();
        }
      } catch (_) {
        // Fallback to raw text below
      }
    }
    return trimmed.replaceAll(RegExp(r'\s+'), '').toUpperCase();
  }

  Future<void> validateTicketCode(String rawCode) async {
    final code = extractTicketCode(rawCode);
    if (code.length < 4) {
      _lastValidationResult = null;
      _validationError = 'Ingresa o escanea un código válido (ej. MOV-522458).';
      notifyListeners();
      return;
    }
    if (_isValidatingTicket) return;

    _isValidatingTicket = true;
    _lastValidationResult = null;
    _validationError = null;
    notifyListeners();
    try {
      _lastValidationResult = await _service.validateTicket(code);
    } on ApiException catch (e) {
      _validationError = e.message;
    } catch (_) {
      _validationError = 'No se pudo validar el boleto. Intenta de nuevo.';
    } finally {
      _isValidatingTicket = false;
      notifyListeners();
    }
  }
}

