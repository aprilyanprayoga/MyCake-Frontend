import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/order.dart';

class OrderService {
  final ApiClient apiClient;

  OrderService(this.apiClient);

  // Get all orders (Admin & Cashier)
  Future<List<Order>> getOrders({String? status}) async {
    try {
      final response = await apiClient.dio.get(
        '/api/orders',
        queryParameters: status == null || status.isEmpty
            ? null
            : {'status': status},
      );

      final data = response.data['data'] as List;

      return data
          .map(
            (item) => Order.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } on DioException {
      rethrow;
    }
  }

  // Get order detail
  Future<Order> getOrderById(int id) async {
    try {
      final response = await apiClient.dio.get(
        '/api/orders/$id',
      );

      return Order.fromJson(
        Map<String, dynamic>.from(response.data['data']),
      );
    } on DioException {
      rethrow;
    }
  }
}
