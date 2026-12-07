import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../staff/order_list_page.dart';
import '../staff/payment_verification_page.dart';
import '../staff/completed_order_page.dart';

class CashierDashboard extends StatelessWidget {
  const CashierDashboard({super.key});

  static const Color primary = Color(0xFFB86F75);
  static const Color background = Color(0xFFF7F5F4);

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<AuthProvider>().logout();
  }

  void _openOrderList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrderListPage()),
    );
  }

  void _openPaymentVerification(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaymentVerificationPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = context.select<AuthProvider, String>(
      (auth) => auth.user?.name ?? 'Cashier',
    );

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'MyCake Cashier',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout, color: Colors.black87),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Hello, $name!',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Welcome to your cashier workspace.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.storefront, color: Colors.white, size: 38),
                SizedBox(height: 15),
                Text(
                  'Order Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Manage customer orders, verify payments, '
                  'and complete orders.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            "Today's Overview",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  icon: Icons.receipt_long,
                  title: 'Orders Today',
                  value: '-',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  icon: Icons.payments_outlined,
                  title: 'Pending Payments',
                  value: '-',
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            'Cashier Menu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),

          _menu(
            context,
            Icons.check_circle_outline,
            'Mark as Completed',
            'Manage orders ready for completion.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CompletedOrderPage()),
              );
            },
          ),

          _menu(
            context,
            Icons.receipt_long,
            'Order List',
            'View and manage customer orders.',
            onTap: () => _openOrderList(context),
          ),

          _menu(
            context,
            Icons.verified_outlined,
            'Payment Verification',
            'Review customer payment proofs.',
            onTap: () => _openPaymentVerification(context),
          ),

          _menu(
            context,
            Icons.check_circle_outline,
            'Mark as Completed',
            'Manage orders ready for completion.',
          ),

          _menu(
            context,
            Icons.inventory_2_outlined,
            'Manage Products',
            'View and manage product availability.',
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primary, size: 28),
          const SizedBox(height: 15),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _menu(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFF7E4E2),
          child: Icon(icon, color: primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap:
            onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$title is not implemented yet.')),
              );
            },
      ),
    );
  }
}
