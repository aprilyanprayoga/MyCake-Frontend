import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItems =>
      _items.fold(0, (total, item) => total + item.quantity);

  int get totalPrice =>
      _items.fold(0, (total, item) => total + item.subtotal);

  void addToCart(Product product, {int quantity = 1}) {
    if (quantity < 1 || product.stock < 1) return;

    final index = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index != -1) {
      final newQuantity = _items[index].quantity + quantity;

      if (newQuantity > product.stock) return;

      _items[index].quantity = newQuantity;
    } else {
      if (quantity > product.stock) return;

      _items.add(
        CartItem(product: product, quantity: quantity),
      );
    }

    notifyListeners();
  }

  void increaseQuantity(int productId) {
    final index = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index == -1) return;

    final item = _items[index];

    if (item.quantity >= item.product.stock) return;

    item.quantity++;
    notifyListeners();
  }

  void decreaseQuantity(int productId) {
    final index = _items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index == -1) return;

    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }

    notifyListeners();
  }

  void removeItem(int productId) {
    _items.removeWhere(
      (item) => item.product.id == productId,
    );

    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
