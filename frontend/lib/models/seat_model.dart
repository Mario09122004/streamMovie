import 'json_parsers.dart';

class SeatModel {
  const SeatModel({
    required this.id,
    required this.seatCode,
    required this.seatType,
    required this.isOccupied,
  });

  final int id;
  final String seatCode;
  final String seatType;
  final bool isOccupied;

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    return SeatModel(
      id: parseInt(json['id']),
      seatCode: (json['seatCode'] ?? json['seat_code'] ?? '').toString(),
      seatType: (json['seatType'] ?? json['seat_type'] ?? 'standard').toString(),
      isOccupied: parseBool(json['isOccupied']),
    );
  }
}

