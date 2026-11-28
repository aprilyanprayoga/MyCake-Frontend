import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService service;

  AuthProvider(this.service);

  User? user;

  bool isLoading = false;
  bool isInitialized = false;

  bool get isAuthenticated => user != null;

  // Check existing session when the app starts.
  Future<void> initialize() async {
    try {
      final hasToken = await service.hasToken();

      if (hasToken) {
        user = await service.getCurrentUser();
      }
    } catch (_) {
      // Keep the stored token if the server is unavailable.
      // HTTP 401 is handled by ApiClient.
    } finally {
      isInitialized = true;
      notifyListeners();
    }
  }

  // Login
  Future<void> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      user = await service.login(
        email: email,
        password: password,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Register
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      user = await service.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Handle expired session
  void handleUnauthorized() {
    user = null;
    isInitialized = true;

    notifyListeners();
  }

  // Logout
  Future<void> logout() async {
    await service.logout();

    user = null;

    notifyListeners();
  }
}