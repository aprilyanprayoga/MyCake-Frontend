
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/trash_provider.dart';

class TrashPage extends StatefulWidget {
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage>
    with SingleTickerProviderStateMixin {
  static const Color primary = Color(0xFFB86F75);
  static const Color background = Color(0xFFF7F5F4);

  late TabController _tabController;

  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TrashProvider>().fetchTrash();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _restoreProduct(Map<String, dynamic> product) async {
    final confirmed = await _confirmRestore(
      'Restore Product',
      'Restore ${product['name']} to product management?',
    );

    if (!confirmed || !mounted) return;

    try {
      await context.read<TrashProvider>().restoreProduct(
        (product['id'] as num).toInt(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product restored successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to restore product: $e')),
      );
    }
  }

  Future<void> _restoreOrder(Map<String, dynamic> order) async {
    final confirmed = await _confirmRestore(
      'Restore Order',
      'Restore order #${order['id']}?',
    );

    if (!confirmed || !mounted) return;

    try {
      await context.read<TrashProvider>().restoreOrder(
        (order['id'] as num).toInt(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order restored successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to restore order: $e')),
      );
    }
  }

  Future<bool> _confirmRestore(
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    return result == true;
  }

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return dateFormat.format(date);
    } catch (_) {
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text(
          'Trash',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: primary,
          indicatorWeight: 3,
          tabs: const [
            Tab(
              icon: Icon(Icons.inventory_2_outlined),
              text: 'Products',
            ),
            Tab(
              icon: Icon(Icons.receipt_long_outlined),
              text: 'Orders',
            ),
          ],
        ),
      ),
      body: Consumer<TrashProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading &&
              provider.products.isEmpty &&
              provider.orders.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (provider.errorMessage != null &&
              provider.products.isEmpty &&
              provider.orders.isEmpty) {
            return _errorView(provider);
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _productList(provider),
              _orderList(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _errorView(TrashProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              provider.errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: provider.fetchTrash,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _productList(TrashProvider provider) {
    if (provider.products.isEmpty) {
      return _emptyView(
        Icons.inventory_2_outlined,
        'No Deleted Products',
        'Deleted products will appear here.',
      );
    }

    return RefreshIndicator(
      color: primary,
      onRefresh: provider.fetchTrash,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.products.length,
        itemBuilder: (context, index) {
          final product = provider.products[index];

          return _productCard(product);
        },
      ),
    );
  }

  Widget _orderList(TrashProvider provider) {
    if (provider.orders.isEmpty) {
      return _emptyView(
        Icons.receipt_long_outlined,
        'No Deleted Orders',
        'Deleted orders will appear here.',
      );
    }

    return RefreshIndicator(
      color: primary,
      onRefresh: provider.fetchTrash,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.orders.length,
        itemBuilder: (context, index) {
          final order = provider.orders[index];

          return _orderCard(order);
        },
      ),
    );
  }

  Widget _productCard(Map<String, dynamic> product) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 75,
                height: 75,
                child: product['imageUrl'] != null &&
                        product['imageUrl'].toString().isNotEmpty
                    ? Image.network(
                        product['imageUrl'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _placeholder(),
                      )
                    : _placeholder(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? 'Unknown Product',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    currency.format(product['price'] ?? 0),
                    style: const TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Stock: ${product['stock'] ?? 0}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Deleted: ${_formatDate(product['deletedAt'])}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Restore Product',
              onPressed: () => _restoreProduct(product),
              icon: const Icon(
                Icons.restore,
                color: primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orderCard(Map<String, dynamic> order) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFF7E4E2),
                  child: Icon(
                    Icons.receipt_long,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order['id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order['customerName'] ?? 'Unknown Customer',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Restore Order',
                  onPressed: () => _restoreOrder(order),
                  icon: const Icon(
                    Icons.restore,
                    color: primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _detailRow(
              'Total',
              currency.format(order['total'] ?? 0),
            ),
            _detailRow(
              'Status',
              (order['status'] ?? '-').toString().toUpperCase(),
            ),
            _detailRow(
              'Pickup Date',
              order['pickupDate']?.toString() ?? '-',
            ),
            _detailRow(
              'Deleted At',
              _formatDate(order['deletedAt']),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFF7E4E2),
      child: const Icon(
        Icons.cake_outlined,
        size: 32,
        color: primary,
      ),
    );
  }

  Widget _emptyView(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 65,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}