import 'json_parsers.dart';
import 'showtime_model.dart';

class ReservationModel {
  const ReservationModel({
    required this.id,
    required this.reservationCode,
    required this.totalAmount,
    required this.discountPercentage,
    required this.discountAmount,
    required this.status,
    required this.movieTitle,
    required this.cinemaName,
    required this.roomName,
    required this.format,
    required this.classification,
    required this.duration,
    required this.showtimeDate,
    required this.showtimeTime,
    this.posterUrl,
    this.showtime,
    this.seatCodes = const [],
    this.snackLines = const [],
    this.isSnackOnly = false,
  });

  final int id;
  final String reservationCode;
  final double totalAmount;
  final double discountPercentage;
  final double discountAmount;
  final String status;
  final String movieTitle;
  final String cinemaName;
  final String roomName;
  final String format;
  final String classification;
  final String duration;
  final String showtimeDate;
  final String showtimeTime;
  final String? posterUrl;
  final ShowtimeModel? showtime;
  final List<String> seatCodes;

  /// Dulcería a entregar, p. ej. "2 × Refresco grande".
  final List<String> snackLines;

  /// Pedido de dulcería sin función.
  final bool isSnackOnly;

  bool get isConfirmed => status == 'confirmed';
  bool get isValidated => status == 'validated';
  bool get isCancelled => status == 'cancelled';

  String get statusLabel {
    if (isValidated) return 'UTILIZADO';
    if (isCancelled) return 'CANCELADA';
    return 'CONFIRMADA';
  }

  /// Total antes del descuento de membresía.
  double get subtotal => totalAmount + discountAmount;

  /// Etiqueta del descuento aplicado, p. ej. "-$20.00 MXN (10 %)".
  String get discountLabel {
    if (discountAmount <= 0) return '';
    return '-\$${discountAmount.toStringAsFixed(2)} MXN (${discountPercentage.toStringAsFixed(0)} %)';
  }

  bool get hasDiscount => discountAmount > 0;

  static String _formatDateLabel(DateTime? dt, String? rawDate) {
    if (dt != null && dt.year > 1970) {
      final local = dt.toLocal();
      const weekdays = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
      const months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
      return '${weekdays[local.weekday - 1]} ${local.day} ${months[local.month - 1]}';
    }
    return (rawDate != null && rawDate.isNotEmpty) ? rawDate : 'Fecha por confirmar';
  }

  static String _formatTimeLabel(DateTime? dt, String? rawTime) {
    if (dt != null && dt.year > 1970) {
      final local = dt.toLocal();
      final hh = local.hour.toString().padLeft(2, '0');
      final mm = local.minute.toString().padLeft(2, '0');
      return '$hh:$mm hrs';
    }
    return (rawTime != null && rawTime.isNotEmpty) ? '$rawTime hrs' : 'Horario por confirmar';
  }

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    final showtimeMap = json['showtime'] is Map<String, dynamic>
        ? json['showtime'] as Map<String, dynamic>
        : null;
    final parsedShowtime = showtimeMap != null ? ShowtimeModel.fromJson(showtimeMap) : null;
    final roomMap = showtimeMap?['room'] is Map<String, dynamic>
        ? showtimeMap!['room'] as Map<String, dynamic>
        : null;
    final cinemaMap = roomMap?['cinema'] is Map<String, dynamic>
        ? roomMap!['cinema'] as Map<String, dynamic>
        : null;
    final movieMap = showtimeMap?['movie'] is Map<String, dynamic>
        ? showtimeMap!['movie'] as Map<String, dynamic>
        : null;

    final rawSeats = json['seats'] ?? json['reservationSeats'];
    final codes = <String>[];
    if (rawSeats is List) {
      for (final item in rawSeats) {
        if (item is Map<String, dynamic>) {
          final code = (item['seatCode'] ?? item['seat']?['seatCode'])?.toString();
          if (code != null && code.isNotEmpty) codes.add(code);
        }
      }
    }

    final rawPoster = (json['posterUrl'] ?? showtimeMap?['moviePosterUrl'] ?? movieMap?['posterUrl'])?.toString();
    final startsAt = parsedShowtime?.startsAt;
    final snackOnly = json.containsKey('showtimeId') && json['showtimeId'] == null;
    final orderedAt = DateTime.tryParse((json['createdAt'] ?? '').toString());

    return ReservationModel(
      id: parseInt(json['id']),
      reservationCode: (json['reservationCode'] ?? '').toString(),
      totalAmount: parseDouble(json['totalAmount']),
      discountPercentage: parseDouble(json['discountPercentage']),
      discountAmount: parseDouble(json['discountAmount']),
      status: (json['status'] ?? 'confirmed').toString(),
      isSnackOnly: snackOnly,
      movieTitle: (snackOnly ? 'Pedido de dulcería' : json['movieTitle'] ?? showtimeMap?['movieTitle'] ?? movieMap?['title'] ?? 'Función de Cine').toString(),
      cinemaName: (json['pickupCinemaName'] ?? json['cinemaName'] ?? showtimeMap?['cinemaName'] ?? cinemaMap?['name'] ?? 'CineHUB').toString(),
      roomName: (json['roomName'] ?? showtimeMap?['roomName'] ?? roomMap?['name'] ?? 'Sala').toString(),
      format: (json['format'] ?? showtimeMap?['format'] ?? '2D').toString(),
      classification: (json['classification'] ?? showtimeMap?['movieClassification'] ?? movieMap?['classification'] ?? 'B').toString(),
      duration: (json['duration'] ?? showtimeMap?['movieDuration'] ?? '').toString(),
      showtimeDate: snackOnly
          ? 'Pedido el ${_formatDateLabel(orderedAt, null)}'
          : _formatDateLabel(startsAt, showtimeMap?['date']?.toString()),
      showtimeTime: _formatTimeLabel(startsAt, showtimeMap?['time']?.toString()),
      posterUrl: rawPoster != null && rawPoster.isNotEmpty ? rawPoster : null,
      showtime: parsedShowtime,
      seatCodes: codes,
      snackLines: (json['snacks'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map((s) => '${s['quantity']} × ${s['name']}')
          .toList(),
    );
  }
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.isRead,
    this.type = 'release',
    this.relatedMovieId,
    this.createdAt,
  });

  final int id;
  final String title;
  final String message;
  final bool isRead;
  final String type;
  final int? relatedMovieId;
  final DateTime? createdAt;

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      type: type,
      relatedMovieId: relatedMovieId,
      createdAt: createdAt,
    );
  }

  String get formattedDateLabel {
    final dt = createdAt?.toLocal();
    if (dt == null) return 'Reciente';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m · $h:$min';
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['createdAt']?.toString();
    return NotificationModel(
      id: parseInt(json['id']),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      isRead: parseBool(json['isRead'] ?? json['is_read']),
      type: (json['type'] ?? 'release').toString(),
      relatedMovieId: json['relatedMovieId'] != null ? parseInt(json['relatedMovieId']) : null,
      createdAt: rawDate != null ? DateTime.tryParse(rawDate) : null,
    );
  }
}
