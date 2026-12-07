
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../admin/admin_dashboard.dart';
import '../cashier/cashier_dashboard.dart';
import '../customer/customer_home_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final user = auth.user;

        if (user == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        switch (user.role.trim().toLowerCase()) {
          case 'admin':
            return const AdminDashboard();

          case 'kasir':
            return const CashierDashboard();

          case 'customer':
            return const CustomerHomePage();

          default:
            return Scaffold(
              body: Center(
                child: Text(
                  'Unknown role: ${user.role}',
                ),
              ),
            );
        }
      },
    );
  }
}
