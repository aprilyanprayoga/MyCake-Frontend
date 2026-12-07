import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models/payment.dart';
import '../services/payment_service.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService paymentService;

  PaymentProvider(this.paymentService);

  List<Payment> _payments = [];
  bool _isLoading = false;
  int? _processingOrderId;
  String? _errorMessage;

  List<Payment> get payments => _payments;
  bool get isLoading => _isLoading;
  int? get processingOrderId => _processingOrderId;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPayments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _payments = await paymentService.getWaitingPayments();
    } on DioException catch (error) {
      _errorMessage = _extractError(error);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await fetchPayments();
  }

  Future<bool> confirmPayment(int orderId) async {
    return _processPayment(
      orderId: orderId,
      action: () => paymentService.confirmPayment(orderId),
    );
  }

  Future<bool> rejectPayment({
    required int orderId,
    required String reason,
  }) async {
    return _processPayment(
      orderId: orderId,
      action: () => paymentService.rejectPayment(
        orderId: orderId,
        reason: reason,
      ),
    );
  }

  Future<bool> _processPayment({
    required int orderId,
    required Future<void> Function() action,
  }) async {
    _processingOrderId = orderId;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();

      _payments.removeWhere(
        (payment) => payment.orderId == orderId,
      );

      return true;
    } on DioException catch (error) {
      _errorMessage = _extractError(error);
      return false;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _processingOrderId = null;
      notifyListeners();
    }
  }

  String _extractError(DioException error) {
    final data = error.response?.data;

    if (data is Map) {
      final message = data['message'] ?? data['error'];

      if (message != null) {
        return message.toString();
      }
    }

    return error.message ?? 'Something went wrong.';
  }
}