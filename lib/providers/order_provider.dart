import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService orderService;

  OrderProvider(this.orderService);

  List<Order> _orders = [];
  Order? _selectedOrder;

  String? _selectedStatus;
  bool _isLoading = false;
  String? _errorMessage;
  int? _processingOrderId;

  List<Order> get orders => _orders;
  Order? get selectedOrder => _selectedOrder;
  String? get selectedStatus => _selectedStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get processingOrderId => _processingOrderId;

  Future<void> fetchOrders({String? status}) async {
    _selectedStatus = status;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await orderService.getOrders(status: status);
    } on DioException catch (error) {
      _errorMessage = _extractError(error);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // FETCH ORDER BY ID
  Future<Order> fetchOrderById(int orderId) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedOrder = null;
    notifyListeners();

    try {
      final result = await orderService.getOrders();

      final order = result.firstWhere(
        (order) => order.id == orderId,
      );

      _selectedOrder = order;

      return order;
    } on DioException catch (error) {
      _errorMessage = _extractError(error);
      rethrow;
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await fetchOrders(status: _selectedStatus);
  }

  Future<bool> completeOrder(int orderId) async {
    if (_processingOrderId != null) return false;

    _processingOrderId = orderId;
    _errorMessage = null;
    notifyListeners();

    try {
      await orderService.completeOrder(orderId);

      _orders.removeWhere(
        (order) => order.id == orderId,
      );

      if (_selectedOrder?.id == orderId) {
        _selectedOrder = null;
      }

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

  Future<bool> deleteOrder(int orderId) async {
    if (_processingOrderId != null) return false;

    _processingOrderId = orderId;
    _errorMessage = null;
    notifyListeners();

    try {
      await orderService.deleteOrder(orderId);

      _orders.removeWhere(
        (order) => order.id == orderId,
      );

      if (_selectedOrder?.id == orderId) {
        _selectedOrder = null;
      }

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

  void clearSelectedOrder() {
    _selectedOrder = null;
    _errorMessage = null;
    notifyListeners();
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