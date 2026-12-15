import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/event_model.dart';
import '../models/movie_model.dart';
import '../models/ticket_validation_result.dart';
import '../models/coupon_model.dart';

class AdminService {
  AdminService(this._client);

  final ApiClient _client;

  Future<Map<String, dynamic>> getStats() async {
    final res = await _client.get(ApiConstants.adminStats) as Map<String, dynamic>;
    return res['data'] as Map<String, dynamic>? ?? {};
  }

  Future<List<TmdbPreviewModel>> searchTmdb(String query) async {
    final res = await _client.get(
      ApiConstants.adminTmdbSearch,
      queryParameters: {'q': query},
    ) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(TmdbPreviewModel.fromJson).toList();
  }

  Future<void> importTmdbMovie({
    required int tmdbId,
    required String status,
    bool isFeatured = false,
  }) =>
      _client.post(
        ApiConstants.adminImportTmdb,
        body: {'tmdbId': tmdbId, 'status': status, 'isFeatured': isFeatured},
      );

  Future<void> updateMovie(int id, Map<String, dynamic> payload) =>
      _client.put('${ApiConstants.adminMovies}/$id', body: payload);

  Future<void> deleteMovie(int id) =>
      _client.delete('${ApiConstants.adminMovies}/$id');

  Future<void> createEvent(Map<String, dynamic> payload) =>
      _client.post(ApiConstants.events, body: payload);

  Future<List<EventModel>> getEvents() async {
    final res = await _client.get(ApiConstants.events) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(EventModel.fromJson).toList();
  }

  Future<void> updateEvent(int id, Map<String, dynamic> payload) =>
      _client.put('${ApiConstants.adminEvents}/$id', body: payload);

  Future<void> deleteEvent(int id) => _client.delete('${ApiConstants.adminEvents}/$id');

  Future<void> createRoom(Map<String, dynamic> payload) =>
      _client.post(ApiConstants.adminRooms, body: payload);

  Future<void> createShowtime(Map<String, dynamic> payload) =>
      _client.post(ApiConstants.adminShowtimes, body: payload);

  Future<TicketValidationResult> validateTicket(String reservationCode) async {
    final res = await _client.post(
      ApiConstants.adminValidateTicket,
      body: {'reservationCode': reservationCode},
    ) as Map<String, dynamic>;
    return TicketValidationResult.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<List<CouponModel>> getCoupons() async {
    final res = await _client.get(ApiConstants.adminCoupons) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(CouponModel.fromJson).toList();
  }

  Future<void> createCoupon(Map<String, dynamic> payload) =>
      _client.post(ApiConstants.adminCoupons, body: payload);

  Future<void> updateCoupon(int id, Map<String, dynamic> payload) =>
      _client.put('${ApiConstants.adminCoupons}/$id', body: payload);

  Future<void> deleteCoupon(int id) => _client.delete('${ApiConstants.adminCoupons}/$id');
}
