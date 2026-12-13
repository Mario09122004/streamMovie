import 'json_parsers.dart';

class TicketValidationResult {
  const TicketValidationResult({
    required this.reservationId,
    required this.reservationCode,
    required this.status,
    required this.validatedAt,
    required this.totalAmount,
    required this.holderName,
    required this.movieTitle,
    required this.classification,
    required this.cinemaName,
    required this.roomName,
    required this.format,
    required this.date,
    required this.time,
    this.posterUrl,
    this.seats = const [],
    this.snacks = const [],
  });

  final int reservationId;
  final String reservationCode;
  final String status;
  final String validatedAt;
  final double totalAmount;
  final String holderName;
  final String movieTitle;
  final String? posterUrl;
  final String classification;
  final String cinemaName;
  final String roomName;
  final String format;
  final String date;
  final String time;
  final List<String> seats;
  final List<String> snacks;

  factory TicketValidationResult.fromJson(Map<String, dynamic> json) {
    final rawSeats = json['seats'];
    final seats = rawSeats is List
        ? rawSeats.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    return TicketValidationResult(
      reservationId: parseInt(json['reservationId']),
      reservationCode: (json['reservationCode'] ?? '').toString(),
      status: (json['status'] ?? 'validated').toString(),
      validatedAt: (json['validatedAt'] ?? '').toString(),
      totalAmount: parseDouble(json['totalAmount']),
      holderName: (json['holderName'] ?? 'Cliente CineHUB').toString(),
      movieTitle: (json['movieTitle'] ?? 'Función de Cine').toString(),
      posterUrl: json['posterUrl']?.toString(),
      classification: (json['classification'] ?? 'B').toString(),
      cinemaName: (json['cinemaName'] ?? 'CineHUB').toString(),
      roomName: (json['roomName'] ?? 'Sala').toString(),
      format: (json['format'] ?? '2D').toString(),
      date: (json['date'] ?? '').toString(),
      time: (json['time'] ?? '').toString(),
      seats: seats,
      snacks: (json['snacks'] as List<dynamic>? ?? []).map((s) => s.toString()).toList(),
    );
  }
}

