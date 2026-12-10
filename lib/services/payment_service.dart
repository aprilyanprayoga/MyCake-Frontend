import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../core/image_upload.dart';
import '../models/payment.dart';

class PaymentService {
  final ApiClient apiClient;

  PaymentService(this.apiClient);

  // ===== Kasir / Admin =====

  Future<List<Payment>> getWaitingPayments() async {
    final response = await apiClient.dio.get(
      '/api/payments',
      queryParameters: {'status': 'waiting'},
    );

    return _parsePayments(response.data['data']);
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

  // ===== Customer =====

  // GET /api/store-info -> data.qrisImageUrl (bisa null)
  Future<String?> getQrisImageUrl() async {
    final response = await apiClient.dio.get('/api/store-info');

    final data = response.data['data'];

    if (data is Map) {
      final url = data['qrisImageUrl']?.toString();
      if (url != null && url.isNotEmpty) return url;
    }

    return null;
  }

  // POST /api/orders/:id/payment (form-data, field "proof", maks 2 MB)
  Future<void> uploadProof({
    required int orderId,
    required String imagePath,
  }) async {
    final formData = FormData.fromMap({
      'proof': await buildImagePart(imagePath),
    });

    await apiClient.dio.post(
      '/api/orders/$orderId/payment',
      data: formData,
    );
  }

  // GET /api/orders/:id/payment (terbaru di urutan pertama)
  Future<List<Payment>> getOrderPayments(int orderId) async {
    final response = await apiClient.dio.get(
      '/api/orders/$orderId/payment',
    );

    return _parsePayments(response.data['data']);
  }

  List<Payment> _parsePayments(dynamic data) {
    final list = data as List;

    return list
        .map(
          (item) => Payment.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}