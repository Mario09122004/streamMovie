import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/foundation.dart';

import '../core/network/api_client.dart';
import '../models/reservation_model.dart';
import '../models/seat_model.dart';
import '../models/showtime_model.dart';
import '../models/snack_model.dart';
import '../services/bookings_service.dart';

enum ReservationFilter { all, confirmed, cancelled }

class BookingController extends ChangeNotifier {
  BookingController(this._service);

  final BookingsService _service;

  List<ShowtimeModel> _showtimes = [];
  ShowtimeModel? _activeShowtime;
  List<ReservationModel> _myReservations = [];
  ReservationFilter _reservationFilter = ReservationFilter.all;
  final Set<int> _selectedSeatIds = {};
  SeatModel? _hoveredSeat;
  String? _selectedDate;
  bool _is3DView = true;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<ShowtimeModel> get showtimes => _showtimes;
  ShowtimeModel? get activeShowtime => _activeShowtime;
  List<ReservationModel> get myReservations => _myReservations;
  ReservationFilter get reservationFilter => _reservationFilter;

  List<ReservationModel> get filteredReservations {
    switch (_reservationFilter) {
      case ReservationFilter.confirmed:
        return _myReservations.where((r) => !r.isCancelled).toList();
      case ReservationFilter.cancelled:
        return _myReservations.where((r) => r.isCancelled).toList();
      case ReservationFilter.all:
        return _myReservations;
    }
  }

  void setReservationFilter(ReservationFilter filter) {
    if (_reservationFilter == filter) return;
    _reservationFilter = filter;
    notifyListeners();
  }
  Set<int> get selectedSeatIds => _selectedSeatIds;
  SeatModel? get hoveredSeat => _hoveredSeat;
  String? get selectedDate => _selectedDate;
  bool get is3DView => _is3DView;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  double get unitPrice => _activeShowtime?.price ?? 0;

  double get totalAmount => _selectedSeatIds.length * unitPrice;

  List<SeatModel> get selectedSeats {
    final seats = _activeShowtime?.seats ?? const <SeatModel>[];
    return seats.where((s) => _selectedSeatIds.contains(s.id)).toList();
  }

  void toggleViewMode() {
    _is3DView = !_is3DView;
    notifyListeners();
  }

  void setHoveredSeat(SeatModel? seat) {
    if (_hoveredSeat?.id == seat?.id) return;
    _hoveredSeat = seat;
    notifyListeners();
  }

  static String seatRowLabel(String seatCode) =>
      seatCode.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();

  static int seatColumnNumber(String seatCode) =>
      int.tryParse(seatCode.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  /// Pure helper evaluating selected seat positions in the auditorium.
  String getViewQualityLabel() {
    final chosen = selectedSeats;
    if (chosen.isEmpty) return '';

    var allOptimal = true;
    var hasFrontRow = false;

    for (final seat in chosen) {
      final row = seatRowLabel(seat.seatCode);
      final col = seatColumnNumber(seat.seatCode);
      final isCenterCol = col >= 3 && col <= 6;
      final isOptimalRow = row == 'C' || row == 'D' || row == 'E';
      if (!(isOptimalRow && isCenterCol)) {
        allOptimal = false;
      }
      if (row == 'A' || row == 'B') {
        hasFrontRow = true;
      }
    }

    if (allOptimal) return 'Vista Óptima · Centro de Sala';
    if (hasFrontRow) return 'Cerca de Pantalla';
    return 'Vista Panorámica';
  }

  Future<void> loadShowtimes({int? movieId, int? cinemaId, String? date}) async {
    _selectedDate = date;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _showtimes = await _service.getShowtimes(
        movieId: movieId,
        cinemaId: cinemaId,
        date: date,
      );
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSeatMap(int showtimeId) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedSeatIds.clear();
    _hoveredSeat = null;
    notifyListeners();
    try {
      _activeShowtime = await _service.getShowtimeDetail(showtimeId);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static const int maxSeats = 10;

  /// "¿Me da tiempo?": funciones que empiezan desde [from], terminan antes de
  /// [until] y no pasan de [maxPrice]. Las horas se miden sobre el día de cada función.
  static List<ShowtimeModel> fitting(
    List<ShowtimeModel> showtimes, {
    TimeOfDay? from,
    TimeOfDay? until,
    double? maxPrice,
  }) {
    return showtimes.where((st) {
      final start = st.startsAt.toLocal();
      DateTime at(TimeOfDay time, [int extraDays = 0]) =>
          DateTime(start.year, start.month, start.day + extraDays, time.hour, time.minute);
      if (maxPrice != null && st.price > maxPrice) return false;
      if (from != null && start.isBefore(at(from))) return false;
      if (until != null) {
        // Una hora de madrugada se entiende como la del día siguiente.
        final limit = at(until, until.hour < 6 ? 1 : 0);
        if (start.add(Duration(minutes: st.durationMinutes)).isAfter(limit)) return false;
      }
      return true;
    }).toList();
  }

  /// [count] butacas libres, juntas en una fila y lo más centradas posible.
  /// Con [accessible] el grupo incluye una accesible; sin él se dejan libres
  /// las accesibles mientras haya otra opción. Vacío si no hay hueco.
  static List<SeatModel> bestSeats(List<SeatModel> seats, int count, {bool accessible = false}) {
    if (count < 1 || seats.isEmpty) return const [];
    final rows = <String, List<SeatModel>>{};
    var lastColumn = 0;
    for (final seat in seats) {
      rows.putIfAbsent(seatRowLabel(seat.seatCode), () => []).add(seat);
      final column = seatColumnNumber(seat.seatCode);
      if (column > lastColumn) lastColumn = column;
    }
    final labels = rows.keys.toList()..sort();
    final idealRow = (labels.length * 0.6).floor().clamp(0, labels.length - 1);
    final center = (lastColumn + 1) / 2;
    // El auditorio dibuja el pasillo después de esta columna.
    final aisle = (lastColumn + 1) ~/ 2;

    List<SeatModel> best = const [];
    var bestScore = double.infinity;
    for (var r = 0; r < labels.length; r++) {
      final row = rows[labels[r]]!
        ..sort((a, b) => seatColumnNumber(a.seatCode).compareTo(seatColumnNumber(b.seatCode)));
      for (var i = 0; i + count <= row.length; i++) {
        final block = row.sublist(i, i + count);
        final first = seatColumnNumber(block.first.seatCode);
        final last = seatColumnNumber(block.last.seatCode);
        if (last - first != count - 1 || block.any((s) => s.isOccupied)) continue;
        final usesAccessible = block.any((s) => s.seatType == 'accessible');
        if (accessible && !usesAccessible) continue;
        final crossesAisle = first <= aisle && last > aisle;
        // Las penalizaciones pesan más que cualquier distancia: solo se usan si no
        // queda otra, y ocupar una accesible pesa más que separarse por el pasillo.
        final score = (r - idealRow).abs() * 2 +
            ((first + last) / 2 - center).abs() +
            (crossesAisle ? 100 : 0) +
            (!accessible && usesAccessible ? 1000 : 0);
        if (score < bestScore) {
          bestScore = score;
          best = block;
        }
      }
    }
    return best;
  }

  /// Sustituye la selección por las mejores butacas. false si no hay hueco.
  bool pickBestSeats(int count, {bool accessible = false}) {
    final block = bestSeats(_activeShowtime?.seats ?? const [], count, accessible: accessible);
    if (block.isEmpty) return false;
    _selectedSeatIds
      ..clear()
      ..addAll(block.map((s) => s.id));
    notifyListeners();
    return true;
  }

  /// Devuelve false si no se añadió por superar el máximo por reserva.
  bool toggleSeat(int seatId) {
    if (!_selectedSeatIds.remove(seatId)) {
      if (_selectedSeatIds.length >= maxSeats) return false;
      _selectedSeatIds.add(seatId);
    }
    notifyListeners();
    return true;
  }

  void clearSelection() {
    if (_selectedSeatIds.isEmpty) return;
    _selectedSeatIds.clear();
    notifyListeners();
  }

  /// La dulcería es opcional: si no carga, se puede comprar sin ella.
  Future<List<SnackModel>> loadSnacks() async {
    try {
      return await _service.getSnacks();
    } on ApiException {
      return const [];
    }
  }

  Future<ReservationModel?> confirmBooking(int showtimeId, {Map<int, int> snacks = const {}, String? couponCode}) async {
    if (_selectedSeatIds.isEmpty || _isSubmitting) return null;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final created = await _service.createReservation(
        showtimeId,
        _selectedSeatIds.toList(),
        snacks,
        couponCode,
      );
      _selectedSeatIds.clear();
      await _refreshSeatMapSilently(showtimeId);
      return created;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      await _refreshSeatMapSilently(showtimeId);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> _refreshSeatMapSilently(int showtimeId) async {
    try {
      _activeShowtime = await _service.getShowtimeDetail(showtimeId);
    } catch (_) {
      // Keep existing showtime if silent refresh fails
    }
  }

  Future<void> loadMyReservations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _myReservations = await _service.getMyReservations();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> cancelReservation(int id) async {
    try {
      await _service.cancelReservation(id);
      await loadMyReservations();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
