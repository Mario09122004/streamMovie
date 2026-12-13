import 'json_parsers.dart';

class SnackModel {
  const SnackModel({required this.id, required this.name, required this.description, required this.price});

  final int id;
  final String name;
  final String description;
  final double price;

  factory SnackModel.fromJson(Map<String, dynamic> json) => SnackModel(
        id: parseInt(json['id']),
        name: (json['name'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        price: parseDouble(json['price']),
      );
}
