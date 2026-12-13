import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/controllers/booking_controller.dart';
import 'package:movies_app/models/showtime_model.dart';

ShowtimeModel show(int id, int hour, {double price = 100}) => ShowtimeModel(
      id: id,
      movieId: 1,
      startsAt: DateTime(2026, 6, 1, hour),
      language: 'SUB',
      format: '2D',
      price: price,
      durationMinutes: 120,
    );

void main() {
  final all = [show(1, 15), show(2, 18, price: 150), show(3, 23)];
  List<int> ids({TimeOfDay? from, TimeOfDay? until, double? maxPrice}) => BookingController.fitting(
        all,
        from: from,
        until: until,
        maxPrice: maxPrice,
      ).map((s) => s.id).toList();

  test('filtra por hora de llegada, de salida y precio', () {
    expect(ids(from: const TimeOfDay(hour: 17, minute: 0)), [2, 3]);
    expect(ids(until: const TimeOfDay(hour: 20, minute: 0)), [1, 2]);
    expect(ids(maxPrice: 120), [1, 3]);
  });

  test('una salida de madrugada es del día siguiente', () {
    expect(ids(until: const TimeOfDay(hour: 1, minute: 0)), [1, 2, 3]);
    expect(ids(until: const TimeOfDay(hour: 0, minute: 30)), [1, 2]);
  });
}
