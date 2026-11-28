import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'constants.dart';

class ApiClient {
  final FlutterSecureStorage storage;

  late final Dio dio;

  Future<void> Function()? onUnauthorized;

  bool _handlingUnauthorized = false;

  ApiClient(this.storage) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.connectionTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isAuthRequest =
              options.path.endsWith('/api/auth/login') ||
              options.path.endsWith('/api/auth/register');

          if (!isAuthRequest) {
            final token = await storage.read(
              key: AppConstants.tokenKey,
            );

            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          handler.next(options);
        },

        onError: (error, handler) async {
          final isAuthRequest =
              error.requestOptions.path.endsWith('/api/auth/login') ||
              error.requestOptions.path.endsWith('/api/auth/register');

          if (error.response?.statusCode == 401 &&
              !isAuthRequest &&
              !_handlingUnauthorized) {
            _handlingUnauthorized = true;

            try {
              await storage.delete(
                key: AppConstants.tokenKey,
              );

              await onUnauthorized?.call();
            } catch (_) {
              // Prevent interceptor errors from hiding the API error.
            } finally {
              _handlingUnauthorized = false;
            }
          }

          handler.next(error);
        },
      ),
    );
  }
}