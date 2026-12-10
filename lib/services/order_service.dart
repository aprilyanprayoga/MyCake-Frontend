import '../core/api_client.dart';
import '../models/order.dart';

class OrderService {
  final ApiClient apiClient;

  OrderService(this.apiClient);

  // ===== Kasir / Admin =====

  Future<List<Order>> getOrders({String? status}) async {
    final response = await apiClient.dio.get(
      '/api/orders',
      queryParameters: status == null || status.isEmpty
          ? null
          : {'status': status},
    );

    return _parseOrders(response.data['data']);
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

  // ===== Customer =====

  // POST /api/orders
  // items: [{ 'productId': 1, 'qty': 2 }], pickupDate: 'YYYY-MM-DD'
  Future<Order> createOrder({
    required List<Map<String, int>> items,
    required String pickupDate,
    String? note,
  }) async {
    final trimmedNote = note?.trim() ?? '';

    final response = await apiClient.dio.post(
      '/api/orders',
      data: {
        'items': items,
        'pickupDate': pickupDate,
        if (trimmedNote.isNotEmpty) 'note': trimmedNote,
      },
    );

    return Order.fromJson(
      Map<String, dynamic>.from(response.data['data']),
    );
  }

  // GET /api/orders/my
  Future<List<Order>> getMyOrders() async {
    final response = await apiClient.dio.get('/api/orders/my');

    return _parseOrders(response.data['data']);
  }

  // GET /api/orders/:id (pemilik, kasir, admin)
  Future<Order> getOrderById(int orderId) async {
    final response = await apiClient.dio.get('/api/orders/$orderId');

    return Order.fromJson(
      Map<String, dynamic>.from(response.data['data']),
    );
  }

  // PATCH /api/orders/:id/cancel (hanya status pending)
  Future<void> cancelOrder(int orderId) async {
    await apiClient.dio.patch('/api/orders/$orderId/cancel');
  }

  List<Order> _parseOrders(dynamic data) {
    final list = data as List;

    return list
        .map(
          (item) => Order.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}