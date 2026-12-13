import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/controllers/booking_controller.dart';
import 'package:movies_app/models/seat_model.dart';

/// Sala de 6 filas por 8 columnas; A1 y A2 son accesibles.
List<SeatModel> room({Set<String> occupied = const {}}) => [
      for (var r = 0; r < 6; r++)
        for (var c = 1; c <= 8; c++)
          SeatModel(
            id: r * 10 + c,
            seatCode: '${'ABCDEF'[r]}$c',
            seatType: r == 0 && c <= 2 ? 'accessible' : 'standard',
            isOccupied: occupied.contains('${'ABCDEF'[r]}$c'),
          ),
    ];

List<String> pick(List<SeatModel> seats, int n, {bool accessible = false}) =>
    BookingController.bestSeats(seats, n, accessible: accessible).map((s) => s.seatCode).toList();

void main() {
  test('elige juntas y centradas en la fila ideal', () {
    expect(pick(room(), 2), ['D3', 'D4']);
    expect(pick(room(), 6), ['D2', 'D3', 'D4', 'D5', 'D6', 'D7']);
  });

  test('no separa al grupo con el pasillo si hay otra opción', () {
    expect(pick(room(), 4), ['D1', 'D2', 'D3', 'D4']);
  });

  test('salta las ocupadas sin partir el grupo', () {
    final seats = pick(room(occupied: {'D4'}), 3);
    expect(seats, isNot(contains('D4')));
    expect(seats.length, 3);
  });

  test('accesible incluye una accesible', () {
    expect(pick(room(), 2, accessible: true), ['A2', 'A3']);
  });

  test('vacío si no cabe el grupo', () {
    expect(pick(room(), 9), isEmpty);
  });
}
