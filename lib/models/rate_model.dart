class CourierRateModel {
  final String courierName;
  final String courierCode;
  final String serviceName;
  final String serviceCode;
  final String description;
  final String duration;
  final int price;

  CourierRateModel({
    required this.courierName,
    required this.courierCode,
    required this.serviceName,
    required this.serviceCode,
    required this.description,
    required this.duration,
    required this.price,
  });

  factory CourierRateModel.fromJson(Map<String, dynamic> json) {
    return CourierRateModel(
      courierName: json['courier_name']?.toString() ?? '',
      courierCode: json['courier_code']?.toString() ?? '',
      serviceName: json['courier_service_name']?.toString() ?? '',
      serviceCode: json['courier_service_code']?.toString() ?? '',
      description: json['description']?.toString() ?? '-',
      duration: json['duration']?.toString() ?? '-',
      price: (json['price'] ?? 0) is int
          ? json['price'] as int
          : int.tryParse(json['price'].toString()) ?? 0,
    );
  }

  String get formattedPrice {
    final formatted = price.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }
}