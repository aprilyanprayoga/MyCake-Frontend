import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constants.dart';
import '../models/user.dart';

class AuthService {
  final Dio dio;
  final FlutterSecureStorage storage;

  AuthService({
    required this.dio,
    required this.storage,
  });

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await dio.post(
      '/api/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    return _saveSession(response.data['data']);
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final response = await dio.post(
      '/api/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
      },
    );

    return _saveSession(response.data['data']);
  }

  Future<User> getCurrentUser() async {
    final response = await dio.get('/api/auth/me');

    final data = Map<String, dynamic>.from(
      response.data['data'],
    );

    return User.fromJson(data);
  }

  Future<User> _saveSession(dynamic data) async {
    final session = Map<String, dynamic>.from(data);

    final token = session['token'] as String;

    await storage.write(
      key: AppConstants.tokenKey,
      value: token,
    );

    final userData = Map<String, dynamic>.from(
      session['user'],
    );

    return User.fromJson(userData);
  }

  Future<bool> hasToken() async {
    final token = await storage.read(
      key: AppConstants.tokenKey,
    );

    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await storage.delete(
      key: AppConstants.tokenKey,
    );
  }
}
