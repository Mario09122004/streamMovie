import 'json_parsers.dart';

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.userId,
    required this.movieId,
    required this.rating,
    required this.comment,
    required this.authorName,
    this.createdAt,
  });

  final int id;
  final int userId;
  final int movieId;
  final int rating;
  final String comment;
  final String authorName;
  final DateTime? createdAt;

  String get authorInitials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get formattedDate {
    final date = createdAt?.toLocal();
    if (date == null) return 'Reciente';
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Hoy';
    }
    const months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'];
    final author = (json['authorName'] ??
            (userMap is Map<String, dynamic> ? userMap['fullName'] : null) ??
            'Usuario')
        .toString();

    return ReviewModel(
      id: parseInt(json['id']),
      userId: parseInt(
        json['userId'] ??
            json['user_id'] ??
            (userMap is Map<String, dynamic> ? userMap['id'] : null),
      ),
      movieId: parseInt(json['movieId'] ?? json['movie_id']),
      rating: parseInt(json['rating'], 5),
      comment: (json['comment'] ?? '').toString(),
      authorName: author,
      createdAt: DateTime.tryParse(
        (json['createdAt'] ?? json['created_at'] ?? '').toString(),
      ),
    );
  }
}
