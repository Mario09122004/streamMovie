import 'genre_model.dart';
import 'json_parsers.dart';

class MovieModel {
  const MovieModel({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.classification,
    required this.durationMinutes,
    required this.formattedDuration,
    required this.releaseDate,
    required this.releaseYear,
    required this.tmdbRating,
    required this.status,
    required this.isFeatured,
    this.posterUrl,
    this.backdropUrl,
    this.trailerUrl,
    this.genres = const [],
    this.avgRating,
    this.reviewsCount = 0,
    this.isFavorite = false,
    this.recommendationReason,
    this.matchScore,
    this.matchPercentage,
    this.isColdStart = false,
  });

  final int id;
  final String title;
  final String synopsis;
  final String? posterUrl;
  final String? backdropUrl;
  final String classification;
  final int durationMinutes;
  final String formattedDuration;
  final DateTime releaseDate;
  final int releaseYear;
  final String? trailerUrl;
  final double tmdbRating;
  final String status;
  final bool isFeatured;
  final List<GenreModel> genres;
  final double? avgRating;
  final int reviewsCount;
  final bool isFavorite;
  final String? recommendationReason;
  final double? matchScore;
  final int? matchPercentage;
  final bool isColdStart;

  int get effectiveMatchPercentage => matchPercentage ?? 78;

  bool get isUpcoming {
    if (status == 'upcoming') return true;
    final now = DateTime.now();
    final releaseDay = DateTime(releaseDate.year, releaseDate.month, releaseDate.day);
    final today = DateTime(now.year, now.month, now.day);
    return releaseDay.isAfter(today);
  }

  String get upcomingCountdownTag {
    final now = DateTime.now();
    final releaseDay = DateTime(releaseDate.year, releaseDate.month, releaseDate.day);
    final today = DateTime(now.year, now.month, now.day);
    final daysLeft = releaseDay.difference(today).inDays;
    if (daysLeft > 0) return 'Faltan ${daysLeft}d';
    final hoursLeft = releaseDate.difference(now).inHours;
    if (hoursLeft > 0) return 'Faltan ${hoursLeft}h';
    final d = releaseDate.day.toString().padLeft(2, '0');
    final m = releaseDate.month.toString().padLeft(2, '0');
    return '$d/$m/${releaseDate.year}';
  }

  String get heroBadgeLabel =>
      isUpcoming ? 'PRÓXIMO ESTRENO · $upcomingCountdownTag' : 'EN CARTELERA';

  MovieModel copyWith({double? avgRating, int? reviewsCount, bool? isFavorite}) {
    return MovieModel(
      id: id,
      title: title,
      synopsis: synopsis,
      classification: classification,
      durationMinutes: durationMinutes,
      formattedDuration: formattedDuration,
      releaseDate: releaseDate,
      releaseYear: releaseYear,
      tmdbRating: tmdbRating,
      status: status,
      isFeatured: isFeatured,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      trailerUrl: trailerUrl,
      genres: genres,
      avgRating: avgRating ?? this.avgRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      isFavorite: isFavorite ?? this.isFavorite,
      recommendationReason: recommendationReason,
      matchScore: matchScore,
      matchPercentage: matchPercentage,
      isColdStart: isColdStart,
    );
  }

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final duration = parseInt(json['durationMinutes'] ?? json['duration_minutes'], 120);
    final rawGenres = json['genres'];
    final genres = rawGenres is List
        ? rawGenres.whereType<Map<String, dynamic>>().map(GenreModel.fromJson).toList()
        : <GenreModel>[];

    final rawBackdrop = (json['backdropUrl'] ?? json['backdrop_url'])?.toString();
    final highResBackdrop = rawBackdrop?.replaceFirst('/t/p/w500/', '/t/p/w1280/');

    return MovieModel(
      id: parseInt(json['id']),
      title: (json['title'] ?? '').toString(),
      synopsis: (json['synopsis'] ?? '').toString(),
      posterUrl: (json['posterUrl'] ?? json['poster_url'])?.toString(),
      backdropUrl: highResBackdrop,
      classification: (json['classification'] ?? 'B').toString(),
      durationMinutes: duration,
      formattedDuration: (json['formattedDuration'] ??
              '${duration ~/ 60}h ${(duration % 60).toString().padLeft(2, '0')}m')
          .toString(),
      releaseDate: parseDate(json['releaseDate'] ?? json['release_date']),
      releaseYear: parseInt(json['releaseYear'] ?? json['release_year'], 2026),
      trailerUrl: (json['trailerUrl'] ?? json['trailer_url'])?.toString(),
      tmdbRating: parseDouble(json['tmdbRating'] ?? json['tmdb_rating']),
      status: (json['status'] ?? 'now_playing').toString(),
      isFeatured: parseBool(json['isFeatured'] ?? json['is_featured']),
      genres: genres,
      avgRating: json['avgRating'] != null ? parseDouble(json['avgRating']) : null,
      reviewsCount: parseInt(json['reviewsCount']),
      isFavorite: parseBool(json['isFavorite']),
      recommendationReason: json['recommendationReason']?.toString(),
      matchScore: json['matchScore'] != null ? parseDouble(json['matchScore']) : null,
      matchPercentage: json['matchPercentage'] != null ? parseInt(json['matchPercentage']) : null,
      isColdStart: parseBool(json['isColdStart']),
    );
  }
}

class TmdbPreviewModel {
  const TmdbPreviewModel({
    required this.tmdbId,
    required this.title,
    required this.releaseYear,
    required this.tmdbRating,
    this.posterUrl,
  });

  final int tmdbId;
  final String title;
  final int releaseYear;
  final double tmdbRating;
  final String? posterUrl;

  factory TmdbPreviewModel.fromJson(Map<String, dynamic> json) {
    return TmdbPreviewModel(
      tmdbId: parseInt(json['tmdbId']),
      title: (json['title'] ?? '').toString(),
      releaseYear: parseInt(json['releaseYear'], 2026),
      tmdbRating: parseDouble(json['tmdbRating']),
      posterUrl: json['posterUrl']?.toString(),
    );
  }
}

