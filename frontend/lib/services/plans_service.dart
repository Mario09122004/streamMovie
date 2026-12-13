import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/plan_model.dart';

class PlansService {
  PlansService(this._client);

  final ApiClient _client;

  PlanModel _parse(dynamic res) =>
      PlanModel.fromJson((res as Map<String, dynamic>)['data'] as Map<String, dynamic>);

  /// Los que creaste o en los que votaste.
  Future<List<PlanModel>> mine() async {
    final res = await _client.get(ApiConstants.plans) as Map<String, dynamic>;
    return (res['data'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(PlanModel.fromJson)
        .toList();
  }

  Future<PlanModel> create(List<int> showtimeIds) async =>
      _parse(await _client.post(ApiConstants.plans, body: {'showtimeIds': showtimeIds}));

  Future<PlanModel> get(String code) async =>
      _parse(await _client.get('${ApiConstants.plans}/${Uri.encodeComponent(code)}'));

  Future<PlanModel> vote(String code, int showtimeId) async => _parse(
        await _client.put('${ApiConstants.plans}/$code/vote', body: {'showtimeId': showtimeId}),
      );
}
