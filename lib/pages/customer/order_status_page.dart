import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../models/payment.dart';
import '../../providers/customer_order_provider.dart';
import 'customer_home_page.dart' show CakeColors;
import 'customer_helpers.dart';
import 'payment_page.dart';

// Detail satu pesanan milik customer: item, status, bukti bayar,
// upload ulang bukti (jika pending) dan batalkan pesanan.
class OrderStatusPage extends StatefulWidget {
  const OrderStatusPage({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderStatusPage> createState() => _OrderStatusPageState();
}

class _OrderStatusPageState extends State<OrderStatusPage> {
  Order? _order;
  Payment? _latestPayment;
  bool _isLoading = true;
  bool _isCancelling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final provider = context.read<CustomerOrderProvider>();

    try {
      final order = await provider.getOrder(widget.orderId);
      final payments = await provider.getPayments(widget.orderId);

      Payment? latest;
      for (final payment in payments) {
        if (latest == null || payment.id > latest.id) latest = payment;
      }

      if (!mounted) return;

      setState(() {
        _order = order;
        _latestPayment = latest;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = errorText(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _uploadProof() async {
    final order = _order;
    if (order == null) return;

    final payment = _latestPayment;
    final rejectReason = payment != null && payment.status == 'rejected'
        ? payment.rejectReason
        : null;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          order: order,
          rejectReason: rejectReason,
        ),
      ),
    );

    if (!mounted) return;
    _load();
  }

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel order?'),
        content: const Text('This order will be cancelled and cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep order'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Cancel order',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isCancelling = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await context.read<CustomerOrderProvider>().cancelOrder(widget.orderId);

      messenger.showSnackBar(
        const SnackBar(content: Text('Order cancelled.')),
      );
      navigator.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      messenger.showSnackBar(SnackBar(content: Text(errorText(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;

    return Scaffold(
      backgroundColor: CakeColors.background,
      appBar: AppBar(
        backgroundColor: CakeColors.background,
        elevation: 0,
        foregroundColor: CakeColors.dark,
        title: Text(order == null ? 'Order' : 'Order #${order.id}'),
      ),
      body: _buildBody(order),
    );
  }

  Widget _buildBody(Order? order) {
    if (_isLoading && order == null) {
      return const Center(
        child: CircularProgressIndicator(color: CakeColors.primary),
      );
    }

    if (order == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? 'Order not found.', textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }

    final payment = _latestPayment;
    final isPending = order.status == 'pending';
    final rejected =
        isPending && payment != null && payment.status == 'rejected';

    return RefreshIndicator(
      color: CakeColors.primary,
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Status',
                        style: TextStyle(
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
                  orderStatusHint(order.status),
                  style: const TextStyle(color: CakeColors.muted),
                ),
              ],
            ),
          ),
          if (rejected) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Your last payment proof was rejected'
                '${(payment.rejectReason ?? '').isEmpty ? '' : ': ${payment.rejectReason}'}'
                '. Please upload a new one.',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Items',
                  style: TextStyle(
                    color: CakeColors.dark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                for (final item in order.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.name} x${item.qty}',
                            style: const TextStyle(color: CakeColors.dark),
                          ),
                        ),
                        Text(
                          rupiahFormat.format(item.subtotal),
                          style: const TextStyle(color: CakeColors.muted),
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total',
                        style: TextStyle(
                          color: CakeColors.dark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      rupiahFormat.format(order.total),
                      style: const TextStyle(
                        color: CakeColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoRow('Pickup date', formatDateString(order.pickupDate)),
                if ((order.note ?? '').isNotEmpty)
                  _infoRow('Note', order.note!),
              ],
            ),
          ),
          if (payment != null && payment.proofUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Payment proof',
                    style: TextStyle(
                      color: CakeColors.dark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: payment.proofUrl,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const SizedBox(
                        height: 200,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: CakeColors.primary,
                          ),
                        ),
                      ),
                      errorWidget: (_, _, _) => const SizedBox(
                        height: 200,
                        child: Center(child: Icon(Icons.broken_image)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Proof status: ${payment.status}',
                    style: const TextStyle(
                      color: CakeColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: CakeColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _isCancelling ? null : _uploadProof,
                child: Text(rejected ? 'Upload New Proof' : 'Pay / Upload Proof'),
              ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _isCancelling ? null : _cancel,
                child: _isCancelling
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Cancel Order'),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: CakeColors.muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: CakeColors.dark),
            ),
          ),
        ],
      ),
    );
  }
}