import '../core/api_client.dart';
import '../models/payment.dart';

class PaymentService {
  final ApiClient apiClient;

  PaymentService(this.apiClient);

  Future<List<Payment>> getWaitingPayments() async {
    final response = await apiClient.dio.get(
      '/api/payments',
      queryParameters: {'status': 'waiting'},
    );

    final data = response.data['data'] as List;

    return data
        .map(
          (item) => Payment.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<void> confirmPayment(int orderId) async {
    await apiClient.dio.patch(
      '/api/orders/$orderId/payment/confirm',
    );
  }

  Future<void> rejectPayment({
    required int orderId,
    required String reason,
  }) async {
    await apiClient.dio.patch(
      '/api/orders/$orderId/payment/reject',
      data: {'reason': reason},
    );
  }
}