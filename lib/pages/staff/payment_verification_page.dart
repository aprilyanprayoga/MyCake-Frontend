import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/payment.dart';
import '../../providers/payment_provider.dart';

class PaymentVerificationPage extends StatefulWidget {
  const PaymentVerificationPage({super.key});

  static const Color primary = Color(0xFFB86F75);

  @override
  State<PaymentVerificationPage> createState() =>
      _PaymentVerificationPageState();
}

class _PaymentVerificationPageState
    extends State<PaymentVerificationPage> {
  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PaymentProvider>().fetchPayments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F4),
      appBar: AppBar(
        title: const Text(
          'Payment Verification',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.payments.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: PaymentVerificationPage.primary,
              ),
            );
          }

          if (provider.errorMessage != null &&
              provider.payments.isEmpty) {
            return _buildError(provider);
          }

          if (provider.payments.isEmpty) {
            return RefreshIndicator(
              onRefresh: provider.refresh,
              color: PaymentVerificationPage.primary,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 150),
                  Icon(
                    Icons.payments_outlined,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'No payments waiting for verification.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.refresh,
            color: PaymentVerificationPage.primary,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: provider.payments.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _paymentCard(
                  context,
                  provider,
                  provider.payments[index],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildError(PaymentProvider provider) {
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
            Text(
              provider.errorMessage!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: provider.refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentCard(
    BuildContext context,
    PaymentProvider provider,
    Payment payment,
  ) {
    final isProcessing =
        provider.processingOrderId == payment.orderId;

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${payment.orderId}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _statusBadge(payment.status),
              ],
            ),
            const Divider(height: 24),
            _infoRow(
              Icons.person_outline,
              payment.customerName,
            ),
            const SizedBox(height: 8),
            _infoRow(
              Icons.phone_outlined,
              payment.customerPhone,
            ),
            const SizedBox(height: 8),
            _infoRow(
              Icons.calendar_today_outlined,
              'Pickup: ${payment.pickupDate ?? '-'}',
            ),
            const SizedBox(height: 8),
            _infoRow(
              Icons.payments_outlined,
              'Total: ${currency.format(payment.orderTotal)}',
            ),
            const SizedBox(height: 16),
            const Text(
              'Payment Proof',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: payment.proofUrl.isEmpty
                  ? null
                  : () => _showProof(payment.proofUrl),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: payment.proofUrl.isEmpty
                    ? _proofPlaceholder()
                    : Image.network(
                        payment.proofUrl,
                        height: 190,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            _proofPlaceholder(),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () => _rejectPayment(
                              context,
                              provider,
                              payment,
                            ),
                    icon: const Icon(Icons.close),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () => _confirmPayment(
                              context,
                              provider,
                              payment,
                            ),
                    icon: const Icon(Icons.check),
                    label: const Text('Confirm'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PaymentVerificationPage.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            if (isProcessing) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(
                color: PaymentVerificationPage.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _proofPlaceholder() {
    return Container(
      height: 190,
      width: double.infinity,
      color: Colors.grey.shade200,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 40,
            color: Colors.grey,
          ),
          SizedBox(height: 8),
          Text('Payment proof unavailable.'),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 19),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }

  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: const TextStyle(
          color: Colors.orange,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _showProof(String url) async {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: InteractiveViewer(
          child: Image.network(
            url,
            errorBuilder: (_, _, _) => const Padding(
              padding: EdgeInsets.all(30),
              child: Text('Unable to load payment proof.'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmPayment(
    BuildContext context,
    PaymentProvider provider,
    Payment payment,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Payment'),
        content: Text(
          'Confirm payment for Order #${payment.orderId}?',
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
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final success = await provider.confirmPayment(payment.orderId);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Payment confirmed successfully.'
              : provider.errorMessage ??
                  'Failed to confirm payment.',
        ),
      ),
    );
  }

  Future<void> _rejectPayment(
    BuildContext context,
    PaymentProvider provider,
    Payment payment,
  ) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectPaymentDialog(),
    );

    if (reason == null || !context.mounted) return;

    final success = await provider.rejectPayment(
      orderId: payment.orderId,
      reason: reason,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Payment rejected successfully.'
              : provider.errorMessage ??
                  'Failed to reject payment.',
        ),
      ),
    );
  }
}

class _RejectPaymentDialog extends StatefulWidget {
  const _RejectPaymentDialog();

  @override
  State<_RejectPaymentDialog> createState() =>
      _RejectPaymentDialogState();
}

class _RejectPaymentDialogState
    extends State<_RejectPaymentDialog> {
  final TextEditingController controller =
      TextEditingController();

  String? errorMessage;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = controller.text.trim();

    if (reason.length < 3 || reason.length > 255) {
      setState(() {
        errorMessage = 'Reason must be 3–255 characters.';
      });
      return;
    }

    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject Payment'),
      content: TextField(
        controller: controller,
        maxLines: 3,
        maxLength: 255,
        decoration: InputDecoration(
          labelText: 'Rejection reason',
          hintText: 'Enter rejection reason',
          border: const OutlineInputBorder(),
          errorText: errorMessage,
        ),
        onChanged: (_) {
          if (errorMessage != null) {
            setState(() {
              errorMessage = null;
            });
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Reject'),
        ),
      ],
    );
  }
}