import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/membership_model.dart';

class MembershipService {
  MembershipService(this._client);

  final ApiClient _client;

  Future<List<MembershipModel>> listActive() async {
    final res = await _client.get(ApiConstants.memberships) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => MembershipModel.fromJson(e))
        .toList();
  }

  Future<List<UserMembershipModel>> listMyMemberships() async {
    final res = await _client.get(ApiConstants.membershipsMe) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => UserMembershipModel.fromJson(e))
        .toList();
  }

  Future<UserMembershipModel> subscribe(int membershipId) async {
    final res = await _client.post(
      ApiConstants.membershipsSubscribe,
      body: {'membershipId': membershipId},
    ) as Map<String, dynamic>;
    return UserMembershipModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> cancelMyMembership() async {
    await _client.patch(ApiConstants.membershipsMeCancel);
  }

  Future<UserMembershipModel> extendMembership(int membershipId) async {
    final res = await _client.post(
      ApiConstants.membershipsExtend,
      body: {'membershipId': membershipId},
    ) as Map<String, dynamic>;
    return UserMembershipModel.fromJson(res['data'] as Map<String, dynamic>);
  }
}
