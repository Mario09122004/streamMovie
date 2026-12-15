class CouponModel {
  CouponModel.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int,
        code = json['code'] as String,
        type = json['type'] as String,
        value = (json['value'] as num).toDouble(),
        minimumPurchase = ((json['minimumPurchase'] ?? 0) as num).toDouble(),
        startsAt = json['startsAt'] as String?,
        expiresAt = json['expiresAt'] as String?,
        maxUses = json['maxUses'] as int?,
        usedCount = (json['usedCount'] as num? ?? 0).toInt(),
        isActive = json['isActive'] == true;
  final int id;
  final String code;
  final String type;
  final double value;
  final double minimumPurchase;
  final String? startsAt;
  final String? expiresAt;
  final int? maxUses;
  final int usedCount;
  final bool isActive;
}
