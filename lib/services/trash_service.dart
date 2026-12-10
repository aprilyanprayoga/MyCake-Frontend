import 'package:dio/dio.dart';

class TrashService {
  final Dio dio;

  TrashService({required this.dio});

  Future<Map<String, dynamic>> getTrash() async {
    final response = await dio.get('/api/trash');

    final data = Map<String, dynamic>.from(response.data['data']);

    return {
      'products': List<Map<String, dynamic>>.from(
        (data['products'] as List).map(
          (item) => Map<String, dynamic>.from(item),
        ),
      ),
      'orders': List<Map<String, dynamic>>.from(
        (data['orders'] as List).map(
          (item) => Map<String, dynamic>.from(item),
        ),
      ),
    };
  }

  Future<void> restoreProduct(int id) async {
    await dio.patch('/api/trash/products/$id/restore');
  }

  Future<void> restoreOrder(int id) async {
    await dio.patch('/api/trash/orders/$id/restore');
  }
}