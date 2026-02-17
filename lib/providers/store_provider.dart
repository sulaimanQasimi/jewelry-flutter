import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/store_product.dart';
import '../services/api/product_api.dart';
import '../services/api_client.dart';

class StoreProvider extends ChangeNotifier {
  StoreProvider(this._apiClient) {
    _productApi = ProductApi(_apiClient);
  }

  final ApiClient _apiClient;
  late final ProductApi _productApi;

  List<StoreProduct> _products = [];
  bool _loading = false;
  String? _error;

  List<StoreProduct> get products => List.unmodifiable(_products);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadProducts({String? search, int page = 1, int limit = 50}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _productApi.getList(
        page: page,
        limit: limit,
        search: search,
        isSold: false,
      );
      _products = res.data.map((p) => StoreProduct.fromProduct(p)).toList();
      _error = null;
    } catch (e) {
      _error = e.toString().replaceFirst(RegExp(r'^Exception: '), '');
      _products = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<StoreProduct?> getProductById(int id) async {
    try {
      final p = await _productApi.getById(id);
      return p != null ? StoreProduct.fromProduct(p) : null;
    } catch (_) {
      return null;
    }
  }
}
