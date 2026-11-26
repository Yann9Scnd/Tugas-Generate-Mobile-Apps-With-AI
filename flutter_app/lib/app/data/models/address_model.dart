class AddressModel {
  final String id;
  final String userId;
  final String label;
  final String recipientName;
  final String phone;
  final String province;
  final String city;
  final String district;
  final String postalCode;
  final String street;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.province,
    required this.city,
    required this.district,
    required this.postalCode,
    required this.street,
    this.isDefault = false,
  });

  String get fullAddress => '$street, $district, $city, $province $postalCode';

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      label: json['label'] ?? '',
      recipientName: json['recipient_name'] ?? '',
      phone: json['phone'] ?? '',
      province: json['province'] ?? '',
      city: json['city'] ?? '',
      district: json['district'] ?? '',
      postalCode: json['postal_code'] ?? '',
      street: json['street'] ?? '',
      isDefault: json['is_default'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'label': label,
      'recipient_name': recipientName,
      'phone': phone,
      'province': province,
      'city': city,
      'district': district,
      'postal_code': postalCode,
      'street': street,
      'is_default': isDefault,
    };
  }

  AddressModel copyWith({
    String? label,
    String? recipientName,
    String? phone,
    String? province,
    String? city,
    String? district,
    String? postalCode,
    String? street,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id,
      userId: userId,
      label: label ?? this.label,
      recipientName: recipientName ?? this.recipientName,
      phone: phone ?? this.phone,
      province: province ?? this.province,
      city: city ?? this.city,
      district: district ?? this.district,
      postalCode: postalCode ?? this.postalCode,
      street: street ?? this.street,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
