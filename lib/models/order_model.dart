class OrderResponseModel {
  final String orderId;
  final String status;
  final String courierCompany;
  final String courierType;
  final String waybillId;
  final int price;

  OrderResponseModel({
    required this.orderId,
    required this.status,
    required this.courierCompany,
    required this.courierType,
    required this.waybillId,
    required this.price,
  });

  factory OrderResponseModel.fromJson(Map<String, dynamic> json) {
    final courier = json['courier'] as Map<String, dynamic>? ?? {};
    return OrderResponseModel(
      orderId: json['id']?.toString() ?? '-',
      status: json['status']?.toString() ?? 'confirmed',
      courierCompany: (courier['company']?.toString() ?? '-').toUpperCase(),
      courierType: (courier['type']?.toString() ?? '-').toUpperCase(),
      waybillId: courier['waybill_id']?.toString() ?? 'Menunggu Penjemputan',
      price: (json['price'] ?? 0) is int
          ? json['price'] as int
          : int.tryParse(json['price'].toString()) ?? 0,
    );
  }
}