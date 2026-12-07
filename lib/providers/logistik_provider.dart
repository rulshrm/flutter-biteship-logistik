import 'package:flutter/material.dart';
import '../models/area_model.dart';
import '../models/order_model.dart';
import '../models/rate_model.dart';
import '../services/biteship_service.dart';

class LogistikProvider with ChangeNotifier {
  final BiteshipService _service = BiteshipService();

  AreaModel? _originArea;
  AreaModel? _destinationArea;
  int _weightGram = 1000;
  String _selectedCourierFilter = 'Semua';

  List<CourierRateModel> _rates = [];
  bool _isLoadingRates = false;
  bool _isCreatingOrder = false;

  AreaModel? get originArea => _originArea;
  AreaModel? get destinationArea => _destinationArea;
  int get weightGram => _weightGram;
  String get selectedCourierFilter => _selectedCourierFilter;
  bool get isLoadingRates => _isLoadingRates;
  bool get isCreatingOrder => _isCreatingOrder;

  List<CourierRateModel> get rates {
    if (_selectedCourierFilter == 'Semua') return _rates;
    return _rates
        .where((r) => r.courierName.toUpperCase() == _selectedCourierFilter)
        .toList();
  }

  List<String> get availableCourierNames {
    final names = _rates.map((r) => r.courierName.toUpperCase()).toSet().toList();
    return ['Semua', ...names];
  }

  Future<List<AreaModel>> searchAreas(String query) {
    return _service.searchAreas(query);
  }

  void setOriginArea(AreaModel area) {
    _originArea = area;
    _rates = [];
    notifyListeners();
  }

  void setDestinationArea(AreaModel area) {
    _destinationArea = area;
    _rates = [];
    notifyListeners();
  }

  void setWeight(int weight) {
    _weightGram = weight <= 0 ? 1 : weight;
    notifyListeners();
  }

  void setCourierFilter(String filter) {
    _selectedCourierFilter = filter;
    notifyListeners();
  }

  Future<String?> checkShippingRates() async {
    if (_originArea == null || _destinationArea == null) {
      return 'Silakan pilih kecamatan/kota asal dan tujuan terlebih dahulu.';
    }

    _isLoadingRates = true;
    _rates = [];
    _selectedCourierFilter = 'Semua';
    notifyListeners();

    try {
      _rates = await _service.calculateRates(
        originAreaId: _originArea!.id,
        destinationAreaId: _destinationArea!.id,
        weightGram: _weightGram,
      );

      if (_rates.isEmpty) {
        return 'Layanan kurir tidak tersedia untuk rute ini.';
      }
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingRates = false;
      notifyListeners();
    }
  }

  Future<OrderResponseModel> submitOrder({
    required CourierRateModel rate,
    required String senderName,
    required String senderPhone,
    required String senderAddress,
    required String receiverName,
    required String receiverPhone,
    required String receiverAddress,
    required String itemName,
  }) async {
    _isCreatingOrder = true;
    notifyListeners();

    try {
      return await _service.createOrder(
        origin: _originArea!,
        destination: _destinationArea!,
        rate: rate,
        senderName: senderName,
        senderPhone: senderPhone,
        senderAddress: senderAddress,
        receiverName: receiverName,
        receiverPhone: receiverPhone,
        receiverAddress: receiverAddress,
        itemName: itemName,
        weightGram: _weightGram,
      );
    } finally {
      _isCreatingOrder = false;
      notifyListeners();
    }
  }

  void resetAll() {
    _originArea = null;
    _destinationArea = null;
    _weightGram = 1000;
    _selectedCourierFilter = 'Semua';
    _rates = [];
    notifyListeners();
  }
}