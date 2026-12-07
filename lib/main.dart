import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/api_client.dart';

import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'services/order_service.dart';

import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';

import 'pages/auth/login_page.dart';
import 'pages/shared/home_screen.dart';

void main() {
  runApp(const MyCakeApp());
}

class MyCakeApp extends StatelessWidget {
  const MyCakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FlutterSecureStorage>(
          create: (_) => const FlutterSecureStorage(),
        ),

        ChangeNotifierProvider(
          create: (_) => CartProvider(),
        ),

        ProxyProvider<FlutterSecureStorage, ApiClient>(
          update: (_, storage, previous) =>
              previous ?? ApiClient(storage),
        ),

        ProxyProvider2<ApiClient, FlutterSecureStorage, AuthService>(
          update: (_, apiClient, storage, previous) =>
              previous ??
              AuthService(
                dio: apiClient.dio,
                storage: storage,
              ),
        ),

        ProxyProvider<ApiClient, ProductService>(
          update: (_, apiClient, previous) =>
              previous ??
              ProductService(
                dio: apiClient.dio,
              ),
        ),

        // Order Service
        ProxyProvider<ApiClient, OrderService>(
          update: (_, apiClient, previous) =>
              previous ?? OrderService(apiClient),
        ),

        // Order Provider
        ChangeNotifierProxyProvider<OrderService, OrderProvider>(
          create: (context) => OrderProvider(
            context.read<OrderService>(),
          ),
          update: (_, service, previous) =>
              previous ?? OrderProvider(service),
        ),

        ChangeNotifierProxyProvider<AuthService, AuthProvider>(
          create: (context) {
            return AuthProvider(
              context.read<AuthService>(),
            )..initialize();
          },
          update: (_, service, previous) =>
              previous ?? AuthProvider(service),
        ),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MyCake',
        home: AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final apiClient = context.read<ApiClient>();

        apiClient.onUnauthorized = () async {
          auth.handleUnauthorized();
        };

        if (!auth.isInitialized) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (auth.isAuthenticated) {
          return const HomeScreen();
        }

        return const LoginPage();
      },
    );
  }
}