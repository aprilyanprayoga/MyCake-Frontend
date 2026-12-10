import 'package:flutter/material.dart';
import '../services/trash_service.dart';

class TrashProvider extends ChangeNotifier {
  final TrashService trashService;

  TrashProvider({required this.trashService});

  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _orders = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get products => _products;
  List<Map<String, dynamic>> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTrash() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await trashService.getTrash();
      _products = result['products']!;
      _orders = result['orders']!;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> restoreProduct(int id) async {
    await trashService.restoreProduct(id);
    await fetchTrash();
  }

  Future<void> restoreOrder(int id) async {
    await trashService.restoreOrder(id);
    await fetchTrash();
  }
}