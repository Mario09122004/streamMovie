import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/cinema_model.dart';
import '../models/event_model.dart';

class EventsService {
  EventsService(this._client);

  final ApiClient _client;

  Future<List<EventModel>> getEvents({String? type}) async {
    final res = await _client.get(
      ApiConstants.events,
      queryParameters: type != null ? {'type': type} : null,
    ) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(EventModel.fromJson).toList();
  }

  Future<List<CinemaModel>> getCinemas() async {
    final res = await _client.get(ApiConstants.cinemas) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(CinemaModel.fromJson).toList();
  }
}

