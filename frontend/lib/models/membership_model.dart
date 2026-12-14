import 'dart:convert';

import 'json_parsers.dart';

class MembershipModel {
  const MembershipModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMonths,
    required this.discountPercentage,
    required this.benefits,
    required this.isActive,
  });

  final int id;
  final String name;
  final String description;
  final double price;
  final int durationMonths;
  final double discountPercentage;
  final List<String> benefits;
  final bool isActive;

  String get priceLabel => '\$${price.toStringAsFixed(2)} MXN';
  String get discountLabel => '${discountPercentage.toStringAsFixed(0)} % de descuento';
  String get durationLabel => durationMonths == 1 ? '1 mes' : '$durationMonths meses';

  factory MembershipModel.fromJson(Map<String, dynamic> json) {
    final rawBenefits = json['benefits'];
    final benefits = <String>[];
    if (rawBenefits is List) {
      benefits.addAll(rawBenefits.whereType<String>());
    } else if (rawBenefits is String && rawBenefits.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBenefits);
        if (decoded is List) {
          benefits.addAll(decoded.whereType<String>());
        }
      } catch (_) {}
    }

    return MembershipModel(
      id: parseInt(json['id']),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: parseDouble(json['price']),
      durationMonths: parseInt(json['durationMonths']),
      discountPercentage: parseDouble(json['discountPercentage']),
      benefits: benefits,
      isActive: parseBool(json['isActive'] ?? true),
    );
  }
}

class UserMembershipModel {
  const UserMembershipModel({
    required this.id,
    required this.userId,
    required this.membershipId,
    required this.membership,
    required this.startsAt,
    required this.expiresAt,
    required this.status,
    required this.autoRenew,
  });

  final int id;
  final int userId;
  final int membershipId;
  final MembershipModel membership;
  final String startsAt;
  final String expiresAt;
  final String status;
  final bool autoRenew;

  bool get isActive => status == 'active';

  String get statusLabel {
    if (status == 'active') return 'ACTIVA';
    if (status == 'cancelled') return 'CANCELADA';
    return 'EXPIRADA';
  }

  String get expiresLabel {
    final dt = DateTime.tryParse(expiresAt);
    if (dt == null) return 'Sin fecha';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  factory UserMembershipModel.fromJson(Map<String, dynamic> json) {
    return UserMembershipModel(
      id: parseInt(json['id']),
      userId: parseInt(json['userId']),
      membershipId: parseInt(json['membershipId']),
      membership: MembershipModel.fromJson(json['membership'] ?? {}),
      startsAt: (json['startsAt'] ?? '').toString(),
      expiresAt: (json['expiresAt'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      autoRenew: parseBool(json['autoRenew']),
    );
  }
}
