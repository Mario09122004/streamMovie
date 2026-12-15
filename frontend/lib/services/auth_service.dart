import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  Future<UserModel> login(String email, String password) async {
    final res = await _client.post(
      ApiConstants.authLogin,
      body: {'email': email, 'password': password},
      includeAuth: false,
    ) as Map<String, dynamic>;
    await _client.saveToken((res['token'] ?? '').toString());
    return UserModel.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final res = await _client.post(
      ApiConstants.authRegister,
      body: {
        'fullName': fullName,
        'email': email,
        'password': password,
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      },
      includeAuth: false,
    ) as Map<String, dynamic>;
    await _client.saveToken((res['token'] ?? '').toString());
    return UserModel.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<void> requestPasswordReset(String email) async {
    await _client.post(
      ApiConstants.authForgotPassword,
      body: {'email': email.trim()},
      includeAuth: false,
    );
  }

  Future<void> resetPassword({required String token, required String password}) async {
    await _client.post(
      ApiConstants.authResetPassword,
      body: {'token': token.trim(), 'password': password},
      includeAuth: false,
    );
  }

  Future<UserModel> getMe() async {
    final res = await _client.get(ApiConstants.usersMe) as Map<String, dynamic>;
    return UserModel.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<UserModel> updateProfile({
    String? fullName,
    String? phone,
    List<int>? preferredGenres,
  }) async {
    final res = await _client.patch(
      ApiConstants.usersMe,
      body: {
        'fullName': ?fullName,
        'phone': ?phone,
        'preferredGenres': ?preferredGenres,
      },
    ) as Map<String, dynamic>;
    return UserModel.fromJson(res['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _client.post(ApiConstants.authLogout);
    } finally {
      await _client.clearToken();
    }
  }

  Future<bool> hasToken() async {
    final token = await _client.getToken();
    return token != null && token.isNotEmpty;
  }
}
