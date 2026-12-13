import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../models/review_model.dart';
import '../models/showtime_model.dart';

class MoviesService {
  MoviesService(this._client);

  final ApiClient _client;

  Future<List<GenreModel>> getGenres() async {
    final res = await _client.get(ApiConstants.genres) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(GenreModel.fromJson).toList();
  }

  Future<List<MovieModel>> getMovies({
    String? search,
    int? year,
    int? genreId,
    String? status,
    bool? featured,
    int limit = 50,
  }) async {
    final query = <String, dynamic>{
      'limit': '$limit',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      'year': ?year,
      'genre_id': ?genreId,
      'status': ?status,
      if (featured == true) 'featured': 'true',
    };
    final res = await _client.get(ApiConstants.movies, queryParameters: query)
        as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(MovieModel.fromJson).toList();
  }

  Future<List<MovieModel>> getUpcoming() async {
    final res = await _client.get(ApiConstants.moviesUpcoming) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(MovieModel.fromJson).toList();
  }

  Future<MovieDetailModel> getMovieDetail(int id) async {
    final res = await _client.get('${ApiConstants.movies}/$id') as Map<String, dynamic>;
    return MovieDetailModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<List<MovieModel>> getRecommendations() async {
    final res = await _client.get(ApiConstants.recommendations) as Map<String, dynamic>;
    final list = res['data'] as List<dynamic>? ?? [];
    return list.whereType<Map<String, dynamic>>().map(MovieModel.fromJson).toList();
  }

  Future<void> addFavorite(int movieId) =>
      _client.post(ApiConstants.favorites, body: {'movieId': movieId});

  Future<void> removeFavorite(int movieId) =>
      _client.delete('${ApiConstants.favorites}/$movieId');

  Future<ReviewModel> postReview(int movieId, int rating, String comment) async {
    final res = await _client.post(
      ApiConstants.reviews,
      body: {'movieId': movieId, 'rating': rating, 'comment': comment},
    ) as Map<String, dynamic>;
    return ReviewModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<ReviewModel> updateReview(int reviewId, int rating, String comment) async {
    final res = await _client.put(
      '${ApiConstants.reviews}/$reviewId',
      body: {'rating': rating, 'comment': comment},
    ) as Map<String, dynamic>;
    return ReviewModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> deleteReview(int reviewId) => _client.delete('${ApiConstants.reviews}/$reviewId');
}
