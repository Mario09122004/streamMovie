import 'json_parsers.dart';

class RoomModel {
  const RoomModel({
    required this.id,
    required this.cinemaId,
    required this.name,
    required this.roomType,
    required this.seatsPerRow,
    this.cinema,
  });

  final int id;
  final int cinemaId;
  final String name;
  final String roomType;
  final int seatsPerRow;
  final CinemaModel? cinema;

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    final cinemaMap = json['cinema'];
    return RoomModel(
      id: parseInt(json['id']),
      cinemaId: parseInt(json['cinemaId'] ?? json['cinema_id']),
      name: (json['name'] ?? '').toString(),
      roomType: (json['roomType'] ?? json['room_type'] ?? 'standard').toString(),
      seatsPerRow: parseInt(json['seatsPerRow'] ?? json['seats_per_row'], 8),
      cinema: cinemaMap is Map<String, dynamic> ? CinemaModel.fromJson(cinemaMap) : null,
    );
  }
}

class CinemaModel {
  const CinemaModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    this.phone,
    this.rooms = const [],
  });

  final int id;
  final String name;
  final String address;
  final String city;
  final String? phone;
  final List<RoomModel> rooms;

  List<String> get availableFormats {
    const map = {'vip': 'VIP', 'imax': 'IMAX', '3d': '3D', 'standard': '2D'};
    const order = ['VIP', 'IMAX', '3D', '2D'];
    final found = rooms
        .map((r) => map[r.roomType.toLowerCase()] ?? '2D')
        .toSet();
    final sorted = order.where(found.contains).toList();
    return sorted.isEmpty ? const ['2D'] : sorted;
  }

  factory CinemaModel.fromJson(Map<String, dynamic> json) {
    final rawRooms = json['rooms'];
    final rooms = rawRooms is List
        ? rawRooms.whereType<Map<String, dynamic>>().map(RoomModel.fromJson).toList()
        : <RoomModel>[];

    return CinemaModel(
      id: parseInt(json['id']),
      name: (json['name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      phone: json['phone']?.toString(),
      rooms: rooms,
    );
  }
}

