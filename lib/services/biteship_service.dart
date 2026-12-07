import 'dart:async';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/area_model.dart';
import '../models/order_model.dart';
import '../models/rate_model.dart';

class BiteshipService {
  static String get _apiKey => dotenv.env['BITESHIP_API_KEY'] ?? '';
  static const String _baseUrl = 'https://api.biteship.com/v1';
  static const Duration _timeout = Duration(seconds: 12);

  Map<String, String> get _headers => {
        'Authorization': _apiKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // 1. GET: Mencari wilayah / kecamatan / kode pos di Indonesia
  Future<List<AreaModel>> searchAreas(String keyword) async {
    if (keyword.trim().length < 3) return [];

    try {
      final uri = Uri.parse('$_baseUrl/maps/areas').replace(
        queryParameters: {
          'countries': 'ID',
          'input': keyword.trim(),
          'type': 'single',
        },
      );

      final response = await http.get(uri, headers: _headers).timeout(_timeout);
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final List<dynamic> areasJson = decoded['areas'] ?? [];
        return areasJson
            .map((e) => AreaModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
          decoded['error'] ?? 'Gagal mencari wilayah (${response.statusCode})',
        );
      }
    } on TimeoutException {
      throw Exception('Koneksi habis waktu saat mencari wilayah.');
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // 2. POST: Menghitung tarif pengiriman berbagai kurir lokal
  Future<List<CourierRateModel>> calculateRates({
    required String originAreaId,
    required String destinationAreaId,
    required int weightGram,
    String couriers = 'jne,jnt,sicepat,anteraja,pos,tiki,lion',
  }) async {
    try {
      final bodyPayload = jsonEncode({
        'origin_area_id': originAreaId,
        'destination_area_id': destinationAreaId,
        'couriers': couriers,
        'items': [
          {
            'name': 'Paket Pengiriman',
            'description': 'Barang reguler',
            'value': 100000,
            'length': 10,
            'width': 10,
            'height': 10,
            'weight': weightGram,
          }
        ],
      });

      final response = await http
          .post(
            Uri.parse('$_baseUrl/rates/couriers'),
            headers: _headers,
            body: bodyPayload,
          )
          .timeout(_timeout);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> pricingJson = decoded['pricing'] ?? [];
        final rates = pricingJson
            .map((e) => CourierRateModel.fromJson(e as Map<String, dynamic>))
            .toList();
        rates.sort((a, b) => a.price.compareTo(b.price));
        return rates;
      } else {
        throw Exception(
          decoded['error'] ?? 'Gagal mengecek tarif (${response.statusCode})',
        );
      }
    } on TimeoutException {
      throw Exception('Koneksi habis waktu saat menghitung tarif kurir.');
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // 3. POST: Membuat order pengiriman & mendapatkan nomor resi (waybill)
  Future<OrderResponseModel> createOrder({
    required AreaModel origin,
    required AreaModel destination,
    required CourierRateModel rate,
    required String senderName,
    required String senderPhone,
    required String senderAddress,
    required String receiverName,
    required String receiverPhone,
    required String receiverAddress,
    required String itemName,
    required int weightGram,
  }) async {
    try {
      final bodyPayload = jsonEncode({
        'origin_contact_name': senderName,
        'origin_contact_phone': senderPhone,
        'origin_address': senderAddress,
        'origin_area_id': origin.id,
        'destination_contact_name': receiverName,
        'destination_contact_phone': receiverPhone,
        'destination_address': receiverAddress,
        'destination_area_id': destination.id,
        'courier_company': rate.courierCode,
        'courier_type': rate.serviceCode,
        'delivery_type': 'now',
        'items': [
          {
            'name': itemName,
            'description': 'Paket logistik',
            'value': 100000,
            'quantity': 1,
            'weight': weightGram,
          }
        ],
      });

      final response = await http
          .post(
            Uri.parse('$_baseUrl/orders'),
            headers: _headers,
            body: bodyPayload,
          )
          .timeout(_timeout);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        return OrderResponseModel.fromJson(decoded);
      } else {
        throw Exception(
          decoded['error'] ?? 'Gagal membuat order (${response.statusCode})',
        );
      }
    } on TimeoutException {
      throw Exception('Koneksi habis waktu saat membuat order.');
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}