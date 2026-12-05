import 'json_parsers.dart';

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.eventType,
    required this.eventDate,
    required this.price,
    this.cinemaId,
    this.imageUrl,
    this.cinemaName,
  });

  final int id;
  final String title;
  final String description;
  final String eventType;
  final DateTime eventDate;
  final double price;
  final int? cinemaId;
  final String? imageUrl;
  final String? cinemaName;

  String get categoryBadgeLabel {
    switch (eventType) {
      case 'festival':
        return 'FESTIVAL';
      case 'premiere':
        return 'PREESTRENO';
      case 'marathon':
        return 'MARATÓN';
      default:
        return 'ESPECIAL';
    }
  }

  String get formattedDate {
    final d = eventDate.day.toString().padLeft(2, '0');
    final m = eventDate.month.toString().padLeft(2, '0');
    return '$d/$m/${eventDate.year}';
  }

  String get formattedTime {
    final hh = eventDate.hour.toString().padLeft(2, '0');
    final mm = eventDate.minute.toString().padLeft(2, '0');
    return '$hh:$mm hrs';
  }

  String get formattedPrice =>
      price > 0 ? '\$${price.toStringAsFixed(0)} MXN' : 'Entrada Libre';

  factory EventModel.fromJson(Map<String, dynamic> json) {
    final cinema = json['cinema'];
    final rawImg = (json['imageUrl'] ??
            json['image_url'] ??
            json['backdropUrl'] ??
            json['backdrop_url'])
        ?.toString();
    return EventModel(
      id: parseInt(json['id']),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      eventType: (json['eventType'] ?? json['event_type'] ?? 'special').toString(),
      eventDate: parseDate(json['eventDate'] ?? json['event_date']).toLocal(),
      price: parseDouble(json['price']),
      cinemaId: json['cinemaId'] != null ? parseInt(json['cinemaId']) : null,
      imageUrl: rawImg?.replaceFirst('/t/p/w500/', '/t/p/w1280/'),
      cinemaName: (json['cinemaName'] ??
              (cinema is Map<String, dynamic> ? cinema['name'] : null))
          ?.toString(),
    );
  }
}
