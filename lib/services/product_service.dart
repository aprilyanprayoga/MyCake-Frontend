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

    return data
        .map(
          (item) => Product.fromJsonSafe(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<Product> getProductById(int id) async {
    final response = await dio.get('/api/products/$id');

    return Product.fromJsonSafe(
      Map<String, dynamic>.from(response.data['data']),
    );
  }

  Future<Product> createProduct({
    required String name,
    required String description,
    required int price,
    required int stock,
    String? imagePath,
  }) async {
    final formData = FormData.fromMap({
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      if (imagePath != null)
        'image': await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split(RegExp(r'[\\/]')).last,
        ),
    });

    final response = await dio.post(
      '/api/products',
      data: formData,
    );

    return Product.fromJsonSafe(
      Map<String, dynamic>.from(response.data['data']),
    );
  }

  Future<Product> updateProduct(
    int id, {
    String? name,
    String? description,
    int? price,
    int? stock,
    String? imagePath,
  }) async {
    final formData = FormData.fromMap({
      'name': ?name,
      'description': ?description,
      'price': ?price,
      'stock': ?stock,
      if (imagePath != null)
        'image': await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split(RegExp(r'[\\/]')).last,
        ),
    });

    final response = await dio.put(
      '/api/products/$id',
      data: formData,
    );

    return Product.fromJsonSafe(
      Map<String, dynamic>.from(response.data['data']),
    );
  }

  Future<void> addStock(int id, int amount) async {
    await dio.patch(
      '/api/products/$id/stock',
      data: {'add': amount},
    );
  }

  Future<void> deleteProduct(int id) async {
    await dio.delete('/api/products/$id');
  }
}