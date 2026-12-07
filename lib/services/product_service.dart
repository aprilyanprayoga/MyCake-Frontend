import 'package:dio/dio.dart';

import '../models/product.dart';

class ProductService {
  final Dio dio;

  ProductService({required this.dio});

  Future<List<Product>> getProducts({String? search}) async {
    final response = await dio.get(
      '/api/products',
      queryParameters: search == null || search.trim().isEmpty
          ? null
          : {'search': search.trim()},
    );

    final data = response.data['data'] as List;

    return data.map((item) {
      return Product.fromJsonSafe(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  Future<Product> getProductById(int id) async {
    final response = await dio.get('/api/products/$id');

    return Product.fromJsonSafe(
      Map<String, dynamic>.from(response.data['data']),
    );
  }
}
