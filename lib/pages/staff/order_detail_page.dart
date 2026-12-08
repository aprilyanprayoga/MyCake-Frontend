import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../providers/order_provider.dart';

class OrderDetailPage extends StatefulWidget {
  final int orderId;

  const OrderDetailPage({
    super.key,
    required this.orderId,
  });

  static const primary = Color(0xFFB86F75);
  static const background = Color(0xFFF7F5F4);
  static const dark = Color(0xFF49332F);

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late Future<Order> _orderFuture;

  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  void _loadOrder() {
    _orderFuture = context
        .read<OrderProvider>()
        .fetchOrderById(widget.orderId);
  }

  void _retry() {
    setState(_loadOrder);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OrderDetailPage.background,
      appBar: AppBar(
        title: const Text(
          'Order Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.black87,
        ),
      ),
      body: FutureBuilder<Order>(
        future: _orderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: OrderDetailPage.primary,
              ),
            );
          }

          if (snapshot.hasError) {
            return _buildError();
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Order not found.'),
            );
          }

          return _buildContent(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 55,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              'Failed to load order details.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: OrderDetailPage.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(Order order) {
    return RefreshIndicator(
      color: OrderDetailPage.primary,
      onRefresh: () async {
        _retry();
        await _orderFuture;
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildOrderHeader(order),
          const SizedBox(height: 16),
          _buildCustomerInformation(order),
          const SizedBox(height: 16),
          _buildPickupInformation(order),
          const SizedBox(height: 16),
          _buildOrderItems(order),
          const SizedBox(height: 16),
          _buildPaymentSummary(order),
          const SizedBox(height: 16),
          _buildDeleteButton(order),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDeleteButton(Order order) {
    return Selector<OrderProvider, bool>(
      selector: (_, provider) => provider.processingOrderId == order.id,
      builder: (context, isProcessing, _) {
        return OutlinedButton.icon(
          onPressed: isProcessing ? null : () => _deleteOrder(order),
          icon: isProcessing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.delete_outline),
          label: const Text('Delete Order'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteOrder(Order order) async {
    // Pesanan yang masih berjalan akan dibatalkan dan stoknya dikembalikan
    // oleh backend sebelum masuk Trash.
    final isActive =
        order.status != 'completed' && order.status != 'cancelled';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Order'),
        content: Text(
          isActive
              ? 'Order #${order.id} is still active. Deleting it will '
                  'cancel the order, return the stock, and move it to trash.'
              : 'Move order #${order.id} to trash?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final provider = context.read<OrderProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final success = await provider.deleteOrder(order.id);

    if (!mounted) return;

    if (success) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Order moved to trash.')),
      );
      navigator.pop();
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Failed to delete order.',
          ),
        ),
      );
    }
  }

  Widget _buildOrderHeader(Order order) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Order Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: OrderDetailPage.dark,
                ),
              ),
              _statusBadge(order.status),
            ],
          ),
          const Divider(height: 24),
          _infoRow('Order ID', '#${order.id}'),
          const SizedBox(height: 12),
          _infoRow(
            'Created At',
            order.createdAt == null
                ? '-'
                : DateFormat(
                    'dd MMM yyyy, HH:mm',
                  ).format(order.createdAt!.toLocal()),
          ),
          const SizedBox(height: 12),
          _infoRow(
            'Last Updated',
            order.updatedAt == null
                ? '-'
                : DateFormat(
                    'dd MMM yyyy, HH:mm',
                  ).format(order.updatedAt!.toLocal()),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerInformation(Order order) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer Information',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: OrderDetailPage.dark,
            ),
          ),
          const Divider(height: 24),
          _infoRow('Customer ID', order.userId.toString()),
          const SizedBox(height: 12),
          _infoRow('Name', order.customerName),
          const SizedBox(height: 12),
          _infoRow('Phone Number', order.customerPhone),
        ],
      ),
    );
  }

  Widget _buildPickupInformation(Order order) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pickup Information',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: OrderDetailPage.dark,
            ),
          ),
          const Divider(height: 24),
          _infoRow(
            'Pickup Date',
            order.pickupDate ?? '-',
          ),
          const SizedBox(height: 12),
          const Text(
            'Customer Note',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            order.note?.isNotEmpty == true
                ? order.note!
                : 'No additional notes.',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: OrderDetailPage.dark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItems(Order order) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ordered Products',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: OrderDetailPage.dark,
                ),
              ),
              Text(
                '${order.items.length} item types',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          if (order.items.isEmpty)
            const Text(
              'No products found.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...order.items.map(_buildProductItem),
        ],
      ),
    );
  }

  Widget _buildProductItem(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: OrderDetailPage.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.cake_outlined,
              color: OrderDetailPage.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: OrderDetailPage.dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.qty} x ${currency.format(item.price)}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            currency.format(item.subtotal),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: OrderDetailPage.dark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary(Order order) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: OrderDetailPage.dark,
            ),
          ),
          const Divider(height: 24),
          _infoRow(
            'Total Items',
            order.items.fold<int>(
              0,
              (total, item) => total + item.qty,
            ).toString(),
          ),
          const SizedBox(height: 16),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Payment',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                currency.format(order.total),
                style: const TextStyle(
                  color: OrderDetailPage.primary,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 115,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: OrderDetailPage.dark,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status) {
    final colors = {
      'pending': Colors.orange,
      'waiting_confirmation': Colors.blue,
      'confirmed': Colors.green,
      'completed': Colors.teal,
      'cancelled': Colors.red,
    };

    final color = colors[status] ?? Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}