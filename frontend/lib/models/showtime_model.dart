import 'cinema_model.dart';
import 'json_parsers.dart';
import 'movie_model.dart';
import 'review_model.dart';
import 'seat_model.dart';

class ShowtimeModel {
  const ShowtimeModel({
    required this.id,
    required this.movieId,
    required this.startsAt,
    required this.language,
    required this.format,
    required this.price,
    this.movieTitle,
    this.durationMinutes = 0,
    this.room,
    this.seats = const [],
  });

  final int id;
  final int movieId;
  final DateTime startsAt;
  final String language;
  final String format;
  final double price;
  final String? movieTitle;
  final int durationMinutes;
  final RoomModel? room;
  final List<SeatModel> seats;

  factory ShowtimeModel.fromJson(Map<String, dynamic> json) {
    final roomMap = json['room'];
    final rawSeats = json['seats'];
    return ShowtimeModel(
      id: parseInt(json['id']),
      movieId: parseInt(json['movieId'] ?? json['movie_id']),
      startsAt: parseDate(json['startsAt'] ?? json['starts_at']),
      language: (json['language'] ?? 'SUB').toString(),
      format: (json['format'] ?? '2D').toString(),
      price: parseDouble(json['price'], 85),
      movieTitle: json['movieTitle']?.toString(),
      durationMinutes: parseInt(json['durationMinutes']),
      room: roomMap is Map<String, dynamic> ? RoomModel.fromJson(roomMap) : null,
      seats: rawSeats is List
          ? rawSeats.whereType<Map<String, dynamic>>().map(SeatModel.fromJson).toList()
          : const [],
    );
  }
}

class MovieDetailModel {
  const MovieDetailModel({
    required this.movie,
    required this.reviews,
    required this.showtimes,
  });

  final MovieModel movie;
  final List<ReviewModel> reviews;
  final List<ShowtimeModel> showtimes;

  MovieDetailModel copyWith({
    MovieModel? movie,
    List<ReviewModel>? reviews,
    List<ShowtimeModel>? showtimes,
  }) {
    return MovieDetailModel(
      movie: movie ?? this.movie,
      reviews: reviews ?? this.reviews,
      showtimes: showtimes ?? this.showtimes,
    );
  }

  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    final rawReviews = json['reviews'];
    final rawShowtimes = json['showtimes'];
    return MovieDetailModel(
      movie: MovieModel.fromJson(json),
      reviews: rawReviews is List
          ? rawReviews.whereType<Map<String, dynamic>>().map(ReviewModel.fromJson).toList()
          : const [],
      showtimes: rawShowtimes is List
          ? rawShowtimes.whereType<Map<String, dynamic>>().map(ShowtimeModel.fromJson).toList()
          : const [],
    );
  }
}

