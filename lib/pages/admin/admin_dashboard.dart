
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

import '../staff/order_list_page.dart';
import '../staff/payment_verification_page.dart';
import '../staff/completed_order_page.dart';
import '../staff/recap_screen.dart';

import 'product_management_page.dart';
import 'trash_page.dart';


class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  static const Color primary = Color(0xFFB86F75);
  static const Color background = Color(0xFFF7F5F4);

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();
  }

  void _navigate(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = context.select<AuthProvider, String>(
      (auth) => auth.user?.name ?? 'Admin',
    );

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'MyCake Admin',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(
              Icons.logout,
              color: Colors.black87,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Welcome, $name!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Manage your MyCake application.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 25),

          _sectionTitle('Order Management'),

          _menu(
            context,
            Icons.receipt_long,
            'Order List',
            'View and manage customer orders',
            () => _navigate(
              context,
              const OrderListPage(),
            ),
          ),

          _menu(
            context,
            Icons.payments_outlined,
            'Payment Verification',
            'Verify customer payment proofs',
            () => _navigate(
              context,
              const PaymentVerificationPage(),
            ),
          ),

          _menu(
            context,
            Icons.check_circle_outline,
            'Mark as Completed',
            'Complete confirmed customer orders',
            () => _navigate(
              context,
              const CompletedOrderPage(),
            ),
          ),

          const SizedBox(height: 15),

          _sectionTitle('Administration'),

          _menu(
            context,
            Icons.inventory_2_outlined,
            'Product Management',
            'Manage products and stock',
            () => _navigate(
              context,
              const ProductManagementPage(),
            ),
          ),

          _menu(
            context,
            Icons.bar_chart_outlined,
            'Recap',
            'View revenue, products and orders across dates',
            () => _navigate(
              context,
              const RecapScreen(isAdmin: true,),
            ),
          ),

          _menu(
            context,
            Icons.delete_outline,
            'Trash',
            'Restore deleted orders and products',
            () => _navigate(
              context,
              const TrashPage(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _menu(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFF7E4E2),
          child: Icon(icon, color: primary),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}