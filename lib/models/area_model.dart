class AreaModel {
  final String id;
  final String name;
  final String province;
  final String city;
  final String district;
  final String postalCode;

  AreaModel({
    required this.id,
    required this.name,
    required this.province,
    required this.city,
    required this.district,
    required this.postalCode,
  });

  factory AreaModel.fromJson(Map<String, dynamic> json) {
    return AreaModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '-',
      province: json['administrative_division_level_1_name']?.toString() ?? '',
      city: json['administrative_division_level_2_name']?.toString() ?? '',
      district: json['administrative_division_level_3_name']?.toString() ?? '',
      postalCode: json['postal_code']?.toString() ?? '-',
    );
  }

  String get shortTitle =>
      district.isNotEmpty && city.isNotEmpty ? '$district, $city' : name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AreaModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}