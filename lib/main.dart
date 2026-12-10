
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/api_client.dart';

import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'services/order_service.dart';
import 'services/payment_service.dart';
import 'services/trash_service.dart';
import 'services/recap_service.dart';

import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/trash_provider.dart';
import 'providers/customer_order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/recap_provider.dart';

import 'pages/auth/login_page.dart';
import 'pages/shared/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Indonesian locale for Intl.
  await initializeDateFormatting('id_ID', null);

  runApp(const MyCakeApp());
}

class MyCakeApp extends StatelessWidget {
  const MyCakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Secure Storage
        Provider<FlutterSecureStorage>(
          create: (_) => const FlutterSecureStorage(),
        ),

        // Cart Provider
        ChangeNotifierProvider(
          create: (_) => CartProvider(),
        ),

        // API Client
        ProxyProvider<FlutterSecureStorage, ApiClient>(
          update: (_, storage, previous) =>
              previous ?? ApiClient(storage),
        ),

        // Auth Service
        ProxyProvider2<ApiClient, FlutterSecureStorage, AuthService>(
          update: (_, apiClient, storage, previous) =>
              previous ??
              AuthService(
                dio: apiClient.dio,
                storage: storage,
              ),
        ),

        // Product Service
        ProxyProvider<ApiClient, ProductService>(
          update: (_, apiClient, previous) =>
              previous ??
              ProductService(dio: apiClient.dio),
        ),

        // Product Provider
        ChangeNotifierProvider(
          create: (context) => ProductProvider(
            productService: context.read<ProductService>(),
          ),
        ),

        // Trash Service
        Provider<TrashService>(
          create: (context) => TrashService(
            dio: context.read<ProductService>().dio,
          ),
        ),

        // Trash Provider
        ChangeNotifierProvider(
          create: (context) => TrashProvider(
            trashService: context.read<TrashService>(),
          ),
        ),

        // Order Service
        ProxyProvider<ApiClient, OrderService>(
          update: (_, apiClient, previous) =>
              previous ?? OrderService(apiClient),
        ),

        // Payment Service
        ProxyProvider<ApiClient, PaymentService>(
          update: (_, apiClient, previous) =>
              previous ?? PaymentService(apiClient),
        ),

        // Recap Service
        ProxyProvider<ApiClient, RecapService>(
          update: (_, apiClient, previous) =>
              previous ??
              RecapService(dio: apiClient.dio),
        ),

        // Recap Provider
        ChangeNotifierProvider(
          create: (context) => RecapProvider(
            recapService: context.read<RecapService>(),
          ),
        ),

        // Order Provider
        ChangeNotifierProxyProvider<OrderService, OrderProvider>(
          create: (context) =>
              OrderProvider(context.read<OrderService>()),
          update: (_, service, previous) =>
              previous ?? OrderProvider(service),
        ),

        // Payment Provider
        ChangeNotifierProxyProvider<PaymentService, PaymentProvider>(
          create: (context) =>
              PaymentProvider(context.read<PaymentService>()),
          update: (_, service, previous) =>
              previous ?? PaymentProvider(service),
        ),

        ChangeNotifierProvider(
          create: (context) => CustomerOrderProvider(
            orderService: context.read<OrderService>(),
            paymentService: context.read<PaymentService>(),
          ),
        ),

        // Auth Provider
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