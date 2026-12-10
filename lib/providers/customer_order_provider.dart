import 'package:flutter/foundation.dart';

import '../core/error_handler.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../services/order_service.dart';
import '../services/payment_service.dart';

// State pesanan sisi customer: checkout, daftar pesanan saya, batal,
// dan upload bukti bayar. Error dilempar sebagai Exception berisi pesan
// yang sudah siap ditampilkan.
class CustomerOrderProvider extends ChangeNotifier {
  CustomerOrderProvider({
    required this.orderService,
    required this.paymentService,
  });

  final OrderService orderService;
  final PaymentService paymentService;

  List<Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _qrisImageUrl;

  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Dipanggil saat halaman My Orders dibuka (mis. setelah ganti akun).
  void clear() {
    _orders = [];
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchMyOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await orderService.getMyOrders();
    } catch (error) {
      _errorMessage = ApiErrorHandler.getMessage(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Order> createOrder({
    required List<CartItem> items,
    required String pickupDate,
    String? note,
  }) async {
    try {
      final order = await orderService.createOrder(
        items: items
            .map((item) => {
                  'productId': item.product.id,
                  'qty': item.quantity,
                })
            .toList(),
        pickupDate: pickupDate,
        note: note,
      );

      _orders = [order, ..._orders];
      notifyListeners();

      return order;
    } catch (error) {
      throw Exception(ApiErrorHandler.getMessage(error));
    }
  }

  Future<Order> getOrder(int orderId) async {
    try {
      return await orderService.getOrderById(orderId);
    } catch (error) {
      throw Exception(ApiErrorHandler.getMessage(error));
    }
  }

  Future<List<Payment>> getPayments(int orderId) async {
    try {
      return await paymentService.getOrderPayments(orderId);
    } catch (error) {
      throw Exception(ApiErrorHandler.getMessage(error));
    }
  }

  Future<void> cancelOrder(int orderId) async {
    try {
      await orderService.cancelOrder(orderId);
    } catch (error) {
      throw Exception(ApiErrorHandler.getMessage(error));
    }

    await fetchMyOrders();
  }

  Future<String?> loadQrisImageUrl({bool force = false}) async {
    if (!force && _qrisImageUrl != null) return _qrisImageUrl;

    try {
      _qrisImageUrl = await paymentService.getQrisImageUrl();
      return _qrisImageUrl;
    } catch (error) {
      throw Exception(ApiErrorHandler.getMessage(error));
    }
  }

  Future<void> uploadProof({
    required int orderId,
    required String imagePath,
  }) async {
    try {
      await paymentService.uploadProof(
        orderId: orderId,
        imagePath: imagePath,
      );
    } catch (error) {
      throw Exception(ApiErrorHandler.getMessage(error));
    }

    await fetchMyOrders();
  }
}