import 'json_parsers.dart';

class GenreModel {
  const GenreModel({required this.id, required this.name, this.tmdbId});

  final int id;
  final String name;
  final int? tmdbId;

  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(
      id: parseInt(json['id']),
      name: (json['name'] ?? '').toString(),
      tmdbId: json['tmdbId'] != null ? parseInt(json['tmdbId']) : null,
    );
  }
}

