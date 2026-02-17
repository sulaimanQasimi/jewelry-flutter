import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/store_product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get count => _items.fold(0, (sum, i) => sum + i.quantity);

  double get total => _items.fold(0.0, (sum, i) => sum + i.totalPrice);

  void add(StoreProduct product, [int quantity = 1]) {
    final i = _items.indexWhere((e) => e.product.id == product.id);
    if (i >= 0) {
      _items[i].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void setQuantity(int productId, int quantity) {
    if (quantity < 1) {
      remove(productId);
      return;
    }
    final i = _items.indexWhere((e) => e.product.id == productId);
    if (i >= 0) {
      _items[i].quantity = quantity;
      notifyListeners();
    }
  }

  void remove(int productId) {
    _items.removeWhere((e) => e.product.id == productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  int quantityByProductId(int productId) {
    final i = _items.indexWhere((e) => e.product.id == productId);
    return i >= 0 ? _items[i].quantity : 0;
  }
}
