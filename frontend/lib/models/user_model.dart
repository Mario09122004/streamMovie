import 'json_parsers.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.fullName,
    this.phone,
    this.preferredGenres = const [],
  });

  final int id;
  final String email;
  final String role;
  final String? fullName;
  final String? phone;
  final List<int> preferredGenres;

  bool get isAdmin => role == 'admin';
  String get roleDisplayLabel => isAdmin ? 'Administrador CineHUB' : 'Usuario CineHUB';
  String get displayName =>
      (fullName != null && fullName!.trim().isNotEmpty) ? fullName! : email;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawPrefs = json['preferredGenres'] ?? json['preferred_genres'];
    final prefs = rawPrefs is List
        ? rawPrefs.map((e) => parseInt(e)).where((id) => id > 0).toList()
        : <int>[];

    return UserModel(
      id: parseInt(json['id']),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'user').toString(),
      fullName: (json['fullName'] ?? json['full_name'])?.toString(),
      phone: json['phone']?.toString(),
      preferredGenres: prefs,
    );
  }
}

