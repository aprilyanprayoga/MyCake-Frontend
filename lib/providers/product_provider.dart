
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService productService;

  ProductProvider({required this.productService});

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchProducts({String? search}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await productService.getProducts(search: search);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createProduct({
    required String name,
    required String description,
    required int price,
    required int stock,
    String? imagePath,
  }) async {
    try {
      await productService.createProduct(
        name: name,
        description: description,
        price: price,
        stock: stock,
        imagePath: imagePath,
      );

      await fetchProducts();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProduct(
    int id, {
    String? name,
    String? description,
    int? price,
    int? stock,
    String? imagePath,
  }) async {
    await productService.updateProduct(
      id,
      name: name,
      description: description,
      price: price,
      stock: stock,
      imagePath: imagePath,
    );

    await fetchProducts();
  }

  Future<void> addStock(int id, int amount) async {
    await productService.addStock(id, amount);
    await fetchProducts();
  }

  Future<void> deleteProduct(int id) async {
    await productService.deleteProduct(id);
    await fetchProducts();
  }
}