import '../core/format.dart';
import 'json_parsers.dart';

class PlanOption {
  const PlanOption({
    required this.showtimeId,
    required this.startsAt,
    required this.price,
    required this.voters,
    required this.label,
  });

  final int showtimeId;
  final DateTime startsAt;
  final double price;
  final List<String> voters;

  /// Sucursal, sala, formato e idioma.
  final String label;

  factory PlanOption.fromJson(Map<String, dynamic> json) => PlanOption(
        showtimeId: parseInt(json['showtimeId']),
        startsAt: parseDate(json['startsAt']).toLocal(),
        price: parseDouble(json['price']),
        voters: (json['voters'] as List<dynamic>? ?? []).map((v) => v.toString()).toList(),
        label: [json['cinemaName'], json['roomName'], json['format'], json['language']]
            .whereType<String>()
            .join(' · '),
      );
}

class PlanModel {
  const PlanModel({
    required this.code,
    required this.movieTitle,
    required this.isOwner,
    required this.options,
    this.myShowtimeId,
  });

  final String code;
  final String movieTitle;
  final bool isOwner;
  final int? myShowtimeId;
  final List<PlanOption> options;

  /// Resumen para la lista "Mis planes".
  String summary(DateTime now) {
    final upcoming = options.where((o) => o.startsAt.isAfter(now));
    final votes = options.fold(0, (sum, o) => sum + o.voters.length);
    return [
      isOwner ? 'Tú lo creaste' : 'Te invitaron',
      upcoming.isEmpty ? 'Ya pasó' : 'Próximo: ${formatDate(upcoming.first.startsAt)}',
      votes == 1 ? '1 voto' : '$votes votos',
    ].join(' · ');
  }

  factory PlanModel.fromJson(Map<String, dynamic> json) => PlanModel(
        code: (json['code'] ?? '').toString(),
        movieTitle: (json['movieTitle'] ?? '').toString(),
        isOwner: parseBool(json['isOwner']),
        myShowtimeId: json['myShowtimeId'] == null ? null : parseInt(json['myShowtimeId']),
        options: (json['options'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(PlanOption.fromJson)
            .toList(),
      );
}
