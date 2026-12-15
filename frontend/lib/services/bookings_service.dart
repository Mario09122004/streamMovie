import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/movie_model.dart';
import '../models/reservation_model.dart';
import '../models/showtime_model.dart';
import '../models/snack_model.dart';

class BookingsService {
  BookingsService(this._client);

  final ApiClient _client;

  Future<List<ShowtimeModel>> getShowtimes({
    int? movieId,
    int? cinemaId,
    String? date,
  }) async {
    final res = await _client.get(
      ApiConstants.showtimes,
      queryParameters: {
        'movie_id': ?movieId,
        'cinema_id': ?cinemaId,
        if (date != null && date.isNotEmpty) 'date': date,
      },
    ) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(ShowtimeModel.fromJson).toList();
  }

  Future<ShowtimeModel> getShowtimeDetail(int id) async {
    final res = await _client.get('${ApiConstants.showtimes}/$id') as Map<String, dynamic>;
    return ShowtimeModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<List<SnackModel>> getSnacks() async {
    final res = await _client.get(ApiConstants.snacks) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(SnackModel.fromJson).toList();
  }

  /// Pedido solo de dulcería, para recoger en una sucursal.
  Future<ReservationModel> createSnackOrder(int cinemaId, Map<int, int> snacks) async {
    final res = await _client.post(
      '${ApiConstants.reservations}/snacks',
      body: {'cinemaId': cinemaId, 'snacks': _snackList(snacks)},
    ) as Map<String, dynamic>;
    return ReservationModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  List<Map<String, int>> _snackList(Map<int, int> snacks) => [
        for (final entry in snacks.entries) {'snackId': entry.key, 'quantity': entry.value},
      ];

  Future<ReservationModel> createReservation(
    int showtimeId,
    List<int> seatIds, [
    Map<int, int> snacks = const {},
    String? couponCode,
  ]) async {
    final res = await _client.post(
      ApiConstants.reservations,
      body: {
        'showtimeId': showtimeId,
        'seatIds': seatIds,
        if (snacks.isNotEmpty) 'snacks': _snackList(snacks),
        if (couponCode != null && couponCode.trim().isNotEmpty) 'couponCode': couponCode.trim(),
      },
    ) as Map<String, dynamic>;
    return ReservationModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<List<ReservationModel>> getMyReservations() async {
    final res = await _client.get(ApiConstants.myReservations) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(ReservationModel.fromJson).toList();
  }

  Future<void> cancelReservation(int id) =>
      _client.patch('${ApiConstants.reservations}/$id/cancel');

  Future<List<MovieModel>> getFavorites() async {
    final res = await _client.get(ApiConstants.favorites) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .where((e) => e['movie'] is Map<String, dynamic>)
        .map((e) => MovieModel.fromJson(e['movie'] as Map<String, dynamic>))
        .toList();
  }

  Future<List<NotificationModel>> getNotifications() async {
    final res = await _client.get(ApiConstants.notifications) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(NotificationModel.fromJson).toList();
  }

  Future<void> markNotificationRead(int id) =>
      _client.patch('${ApiConstants.notifications}/$id/read');

  Future<void> markAllNotificationsRead() =>
      _client.patch(ApiConstants.notificationsReadAll);

  Future<({NotificationModel notification, bool created, bool scheduled})> createReminder({
    required String title,
    required String message,
    int? relatedMovieId,
    String? scheduledFor,
    String? scheduledTitle,
    String? scheduledMessage,
  }) async {
    final res = await _client.post(
      ApiConstants.notificationReminders,
      body: {
        'title': title,
        'message': message,
        'relatedMovieId': ?relatedMovieId,
        'scheduledFor': ?scheduledFor,
        'scheduledTitle': ?scheduledTitle,
        'scheduledMessage': ?scheduledMessage,
      },
    ) as Map<String, dynamic>;
    final data = res['data'] as Map<String, dynamic>? ?? const {};
    return (
      notification: NotificationModel.fromJson(data),
      created: res['created'] == true,
      scheduled: res['scheduled'] == true,
    );
  }
}
