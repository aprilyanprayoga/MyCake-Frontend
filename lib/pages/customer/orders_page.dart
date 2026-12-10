import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../providers/customer_order_provider.dart';
import 'customer_home_page.dart' show CakeColors;
import 'customer_helpers.dart';
import 'order_status_page.dart';

// Tab "Orders" milik customer (dipakai di dalam IndexedStack beranda).
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<CustomerOrderProvider>();
      provider.clear(); // buang data akun sebelumnya
      provider.fetchMyOrders();
    });
  }

  Future<void> _openDetail(Order order) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderStatusPage(orderId: order.id),
      ),
    );

    if (!mounted) return;

    context.read<CustomerOrderProvider>().fetchMyOrders();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerOrderProvider>();
    final orders = provider.orders;

    Widget body;

    if (provider.isLoading && orders.isEmpty) {
      body = const Center(
        child: CircularProgressIndicator(color: CakeColors.primary),
      );
    } else if (provider.errorMessage != null && orders.isEmpty) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(provider.errorMessage!, textAlign: TextAlign.center),
            TextButton(
              onPressed: provider.fetchMyOrders,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else if (orders.isEmpty) {
      body = ListView(
        children: const [
          SizedBox(height: 120),
          Icon(
            Icons.receipt_long_outlined,
            size: 56,
            color: CakeColors.muted,
          ),
          SizedBox(height: 12),
          Center(
            child: Text(
              'You have no orders yet.',
              style: TextStyle(color: CakeColors.muted),
            ),
          ),
        ],
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _orderCard(orders[index]),
      );
    }

    return Container(
      color: CakeColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              'My Orders',
              style: TextStyle(
                color: CakeColors.dark,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: CakeColors.primary,
              onRefresh: provider.fetchMyOrders,
              child: body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderCard(Order order) {
    final firstItem = order.items.isEmpty ? null : order.items.first;
    final extra = order.items.length - 1;

    final summary = firstItem == null
        ? '-'
        : extra > 0
            ? '${firstItem.name} x${firstItem.qty} and $extra more'
            : '${firstItem.name} x${firstItem.qty}';

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openDetail(order),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${order.id}',
                    style: const TextStyle(
                      color: CakeColors.dark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                StatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: CakeColors.muted),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pickup: ${formatDateString(order.pickupDate)}',
                    style: const TextStyle(
                      color: CakeColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  rupiahFormat.format(order.total),
                  style: const TextStyle(
                    color: CakeColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}