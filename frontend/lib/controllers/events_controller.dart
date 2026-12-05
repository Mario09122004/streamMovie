import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/cinema_model.dart';
import '../models/event_model.dart';
import '../services/events_service.dart';

class EventsController extends ChangeNotifier {
  EventsController(this._service);

  final EventsService _service;

  List<EventModel> _events = [];
  List<CinemaModel> _cinemas = [];
  final Set<int> _remindedEventIds = {};
  String? _selectedType;
  bool _showBranches = false;
  bool _isLoading = false;
  String? _errorMessage;

  List<EventModel> get events => _events;
  List<CinemaModel> get cinemas => _cinemas;
  String? get selectedType => _selectedType;
  bool get showBranches => _showBranches;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isReminded(int eventId) => _remindedEventIds.contains(eventId);

  void markReminded(int eventId) {
    if (_remindedEventIds.add(eventId)) {
      notifyListeners();
    }
  }

  bool toggleReminder(int eventId) {
    final added = _remindedEventIds.add(eventId);
    if (!added) {
      _remindedEventIds.remove(eventId);
    }
    notifyListeners();
    return added;
  }

  void setShowBranches(bool show) {
    if (_showBranches == show) return;
    _showBranches = show;
    notifyListeners();
    if (show && _cinemas.isEmpty && !_isLoading) {
      loadCinemas();
    }
  }

  String buildPassCode(EventModel event) {
    final idPart = event.id.toString().padLeft(3, '0');
    final dayPart = event.eventDate.day.toString().padLeft(2, '0');
    final monthPart = event.eventDate.month.toString().padLeft(2, '0');
    return 'CINEHUB-$idPart-$dayPart$monthPart';
  }

  Future<void> loadInitial() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.getEvents(type: _selectedType),
        _service.getCinemas(),
      ]);
      _events = results[0] as List<EventModel>;
      _cinemas = results[1] as List<CinemaModel>;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadEvents({String? type}) async {
    _selectedType = type;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _events = await _service.getEvents(type: type);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCinemas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _cinemas = await _service.getCinemas();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
