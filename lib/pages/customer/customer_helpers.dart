import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Helper tampilan bersama untuk halaman customer.

final NumberFormat rupiahFormat = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

// Mengambil pesan dari Exception('...') yang dilempar provider.
String errorText(Object error) {
  return error.toString().replaceFirst('Exception: ', '');
}

// '2026-12-10' -> '10 Dec 2026'
String formatDateString(String? value) {
  if (value == null || value.isEmpty) return '-';

  final date = DateTime.tryParse(value);
  if (date == null) return value;

  return DateFormat('dd MMM yyyy').format(date);
}

String orderStatusLabel(String status) {
  switch (status) {
    case 'pending':
      return 'Awaiting payment';
    case 'waiting_confirmation':
      return 'Verifying payment';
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

Color orderStatusColor(String status) {
  switch (status) {
    case 'pending':
      return Colors.orange;
    case 'waiting_confirmation':
      return Colors.blue;
    case 'confirmed':
      return Colors.green;
    case 'completed':
      return Colors.teal;
    case 'cancelled':
      return Colors.red;
    default:
      return Colors.grey;
  }
}

String orderStatusHint(String status) {
  switch (status) {
    case 'pending':
      return 'Please pay via QRIS and upload your payment proof.';
    case 'waiting_confirmation':
      return 'Your payment proof is being verified by the cashier.';
    case 'confirmed':
      return 'Payment confirmed. Pick up your order on the pickup date.';
    case 'completed':
      return 'Order completed. Thank you!';
    case 'cancelled':
      return 'This order was cancelled.';
    default:
      return '';
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = orderStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        orderStatusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
