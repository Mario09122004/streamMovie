import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:movies_app/core/network/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<bool> expiresOn401({String? token}) async {
    SharedPreferences.setMockInitialValues({});
    final client = ApiClient(
      httpClient: MockClient((request) async => http.Response('{}', 401, request: request)),
    );
    if (token != null) await client.saveToken(token);
    var expired = false;
    client.onSessionExpired = () => expired = true;
    await expectLater(client.get('/users/me'), throwsA(isA<ApiException>()));
    expect(await client.getToken(), isNull);
    return expired;
  }

  test('un token rechazado cierra la sesión', () async {
    expect(await expiresOn401(token: 'vencido'), isTrue);
  });

  test('un 401 sin token no cierra nada', () async {
    expect(await expiresOn401(), isFalse);
  });
}
