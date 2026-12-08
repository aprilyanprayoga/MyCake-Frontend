import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/recap.dart';
import '../../providers/recap_provider.dart';

class RecapScreen extends StatefulWidget {
  final bool isAdmin;

  const RecapScreen({
    super.key,
    required this.isAdmin,
  });

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> {
  static const Color primary = Color(0xFFB86F75);
  static const Color background = Color(0xFFF7F5F4);

  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<RecapProvider>();

      provider.clear();

      if (widget.isAdmin) {
        provider.fetchAdminRecap();
      } else {
        provider.fetchToday();
      }
    });
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'waiting_confirmation':
        return 'Waiting Confirmation';
      case 'confirmed':
        return 'Confirmed';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  String _formatDate(String value) {
    try {
      return dateFormat.format(DateTime.parse(value));
    } catch (_) {
      return value;
    }
  }

  Future<void> _selectDateRange() async {
    final provider = context.read<RecapProvider>();

    final now = DateTime.now();

    final initialStart = provider.from != null
        ? DateTime.parse(provider.from!)
        : DateTime(now.year, now.month, 1);

    final initialEnd = provider.to != null
        ? DateTime.parse(provider.to!)
        : now;

    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: initialStart,
        end: initialEnd,
      ),
      helpText: 'Select recap date range',
      cancelText: 'Cancel',
      confirmText: 'Apply',
    );

    if (range == null || !mounted) return;

    await provider.fetchAdminRecap(
      from: DateFormat('yyyy-MM-dd').format(range.start),
      to: DateFormat('yyyy-MM-dd').format(range.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Business Recap',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Consumer<RecapProvider>(
        builder: (context, provider, child) {
          final recap = widget.isAdmin
              ? provider.recap
              : provider.todayRecap;

          final today = provider.todayRecap;

          if (provider.isLoading && recap == null) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (provider.errorMessage != null && recap == null) {
            return _errorView(provider);
          }

          if (recap == null) {
            return _errorView(provider);
          }

          return RefreshIndicator(
            color: primary,
            onRefresh: () => provider.refresh(
              isAdmin: widget.isAdmin,
            ),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                if (widget.isAdmin) ...[
                  _dateFilter(provider),
                  const SizedBox(height: 18),
                ],

                _summaryCards(recap),

                const SizedBox(height: 25),

                _sectionTitle('Orders by Status'),

                _statusList(recap.byStatus),

                const SizedBox(height: 25),

                _sectionTitle('Best Selling Products'),

                _productList(recap.products),

                if (widget.isAdmin) ...[
                  const SizedBox(height: 25),
                  _sectionTitle('Daily Recap'),
                  _dailyList(recap.daily),
                ],

                const SizedBox(height: 25),

                _sectionTitle("Today's Orders"),

                if (today == null)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No order data available.'),
                    ),
                  )
                else
                  _orderList(today.orders),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _dateFilter(RecapProvider provider) {
    final hasFilter = provider.from != null || provider.to != null;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Recap',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: provider.isLoading
                        ? null
                        : _selectDateRange,
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('Select Date Range'),
                  ),
                ),
                if (hasFilter) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Reset to all dates',
                    onPressed: provider.isLoading
                        ? null
                        : provider.resetDateFilter,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ],
            ),
            Text(
              hasFilter
                  ? '${provider.from ?? 'All'} — ${provider.to ?? 'All'}'
                  : 'Showing all available dates',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCards(Recap recap) {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            icon: Icons.receipt_long,
            title: 'Total Orders',
            value: recap.totalOrders.toString(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryCard(
            icon: Icons.payments_outlined,
            title: 'Revenue',
            value: currency.format(recap.revenue),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primary, size: 27),
          const SizedBox(height: 15),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _statusList(List<RecapStatus> statuses) {
    if (statuses.isEmpty) {
      return _empty();
    }

    return Column(
      children: statuses.map((item) {
        return _listCard(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _statusLabel(item.status),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text('${item.count} orders'),
              const SizedBox(width: 10),
              Text(
                currency.format(item.total),
                style: const TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _productList(List<RecapProduct> products) {
    if (products.isEmpty) return _empty();

    return Column(
      children: products.map((product) {
        return _listCard(
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFF7E4E2),
                child: Icon(Icons.cake_outlined, color: primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${product.qty} sold',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                currency.format(product.subtotal),
                style: const TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _dailyList(List<RecapDaily> daily) {
    if (daily.isEmpty) return _empty();

    return Column(
      children: daily.map((item) {
        return _listCard(
          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDate(item.date),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${item.orders} orders',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                currency.format(item.revenue),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _orderList(List<RecapOrder> orders) {
    if (orders.isEmpty) return _empty();

    return Column(
      children: orders.map((order) {
        return _listCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.customerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '#${order.id}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (order.customerPhone != null)
                Text(
                  order.customerPhone!,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              const SizedBox(height: 6),
              Text('Pickup: ${_formatDate(order.pickupDate)}'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _statusLabel(order.status),
                      style: const TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    currency.format(order.total),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _listCard({required Widget child}) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: child,
      ),
    );
  }

  Widget _empty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      child: const Text(
        'No data available.',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }

  Widget _errorView(RecapProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 45,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            Text(
              provider.errorMessage ?? 'Failed to load recap.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () => provider.refresh(
                isAdmin: widget.isAdmin,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}