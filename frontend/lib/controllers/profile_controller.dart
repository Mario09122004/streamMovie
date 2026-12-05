import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/movie_model.dart';
import '../services/bookings_service.dart';

class ProfileController extends ChangeNotifier {
  ProfileController(this._service);

  final BookingsService _service;

  List<MovieModel> _favorites = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MovieModel> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfileData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _favorites = await _service.getFavorites();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

