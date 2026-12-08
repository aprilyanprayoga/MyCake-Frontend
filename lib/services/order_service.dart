import '../core/api_client.dart';
import '../models/order.dart';

class OrderService {
  final ApiClient apiClient;

  OrderService(this.apiClient);

  Future<List<Order>> getOrders({String? status}) async {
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
  }

  Future<void> completeOrder(int orderId) async {
    await apiClient.dio.patch(
      '/api/orders/$orderId/complete',
    );
  }

  // Soft delete: pesanan masuk Trash dan bisa di-restore admin.
  Future<void> deleteOrder(int orderId) async {
    await apiClient.dio.delete(
      '/api/orders/$orderId',
    );
  }
}