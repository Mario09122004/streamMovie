import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:movies_app/controllers/auth_controller.dart';
import 'package:movies_app/controllers/booking_controller.dart';
import 'package:movies_app/core/network/api_client.dart';
import 'package:movies_app/services/auth_service.dart';
import 'package:movies_app/services/bookings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<AuthController> restoreWithStatus(int status) async {
    SharedPreferences.setMockInitialValues({});
    final client = ApiClient(
      httpClient: MockClient((request) async => http.Response('{}', status, request: request)),
    );
    await client.saveToken('token');
    final auth = AuthController(AuthService(client));
    await auth.restoreSession();
    return auth;
  }

  test('un fallo del servidor no manda al login; un 401 sí', () async {
    expect((await restoreWithStatus(503)).restoreFailed, isTrue);
    expect((await restoreWithStatus(401)).restoreFailed, isFalse);
  });

  test('no se seleccionan más de 10 asientos', () {
    final booking = BookingController(BookingsService(ApiClient()));
    for (var id = 1; id <= 10; id++) {
      expect(booking.toggleSeat(id), isTrue);
    }
    expect(booking.toggleSeat(11), isFalse);
    expect(booking.toggleSeat(1), isTrue);
    expect(booking.selectedSeatIds, hasLength(9));
  });
}
