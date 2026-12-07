import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../models/order.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService orderService;

  OrderProvider(this.orderService);

  List<Order> _orders = [];
  String? _selectedStatus;
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => _orders;
  String? get selectedStatus => _selectedStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<Order> fetchOrderById(int id) async {
    return await orderService.getOrderById(id);
  }

  Future<void> fetchOrders({String? status}) async {
    _selectedStatus = status;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await orderService.getOrders(
        status: status,
      );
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
    await fetchOrders(status: _selectedStatus);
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