enum CouponType {
  percent,
  fixed,
}

class CouponModel {
  final String id;
  final String code;
  final CouponType type;
  final int value;
  final int? maxDiscount;
  final int? minPurchase;
  final DateTime? validFrom;
  final DateTime? validUntil;

  CouponModel({
    required this.id,
    required this.code,
    required this.type,
    required this.value,
    this.maxDiscount,
    this.minPurchase,
    this.validFrom,
    this.validUntil,
  });

  int calculateDiscount(int subtotal) {
    if (minPurchase != null && subtotal < minPurchase!) {
      return 0;
    }
    if (type == CouponType.fixed) {
      return value > subtotal ? subtotal : value;
    } else {
      int disc = ((subtotal * value) / 100).round();
      if (maxDiscount != null && disc > maxDiscount!) {
        return maxDiscount!;
      }
      return disc;
    }
  }

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: json['id'] ?? '',
      code: json['code'] ?? '',
      type: json['type'] == 'fixed' ? CouponType.fixed : CouponType.percent,
      value: json['value'] ?? 0,
      maxDiscount: json['max_discount'],
      minPurchase: json['min_purchase'],
      validFrom: json['valid_from'] != null ? DateTime.tryParse(json['valid_from']) : null,
      validUntil: json['valid_until'] != null ? DateTime.tryParse(json['valid_until']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'type': type == CouponType.fixed ? 'fixed' : 'percent',
      'value': value,
      'max_discount': maxDiscount,
      'min_purchase': minPurchase,
      'valid_from': validFrom?.toIso8601String(),
      'valid_until': validUntil?.toIso8601String(),
    };
  }
}

class ShippingOptionModel {
  final String code;
  final String name;
  final int cost;
  final String etaDays;

  ShippingOptionModel({
    required this.code,
    required this.name,
    required this.cost,
    required this.etaDays,
  });

  factory ShippingOptionModel.fromJson(Map<String, dynamic> json) {
    return ShippingOptionModel(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      cost: json['cost'] ?? 0,
      etaDays: json['eta_days'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'cost': cost,
      'eta_days': etaDays,
    };
  }
}
