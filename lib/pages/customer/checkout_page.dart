import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../providers/customer_order_provider.dart';
import 'customer_home_page.dart' show CakeColors;
import 'customer_helpers.dart';
import 'payment_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final TextEditingController _noteController = TextEditingController();

  late DateTime _pickupDate;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _pickupDate = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _pickupDate.isBefore(today) ? today : _pickupDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );

    if (picked == null || !mounted) return;

    setState(() => _pickupDate = picked);
  }

  Future<void> _submit() async {
    final cart = context.read<CartProvider>();

    if (cart.items.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final order = await context.read<CustomerOrderProvider>().createOrder(
            items: cart.items,
            pickupDate: DateFormat('yyyy-MM-dd').format(_pickupDate),
            note: _noteController.text,
          );

      cart.clearCart();

      if (!mounted) return;

      // Kembali ke beranda, lalu buka halaman pembayaran.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => PaymentPage(order: order)),
        (route) => route.isFirst,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorText(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: CakeColors.background,
      appBar: AppBar(
        backgroundColor: CakeColors.background,
        elevation: 0,
        foregroundColor: CakeColors.dark,
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: cart.items.isEmpty
          ? const Center(child: Text('Your cart is empty.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _sectionTitle('Order Summary'),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      for (final item in cart.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.product.name}  x${item.quantity}',
                                  style: const TextStyle(
                                    color: CakeColors.dark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                rupiahFormat.format(item.subtotal),
                                style: const TextStyle(
                                  color: CakeColors.dark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: CakeColors.dark,
                              ),
                            ),
                          ),
                          Text(
                            rupiahFormat.format(cart.totalPrice),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              color: CakeColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _sectionTitle('Pickup Date'),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _isSubmitting ? null : _pickDate,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: _cardDecoration(),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.event_rounded,
                          color: CakeColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            DateFormat('EEEE, dd MMM yyyy').format(_pickupDate),
                            style: const TextStyle(
                              color: CakeColors.dark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: CakeColors.muted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _sectionTitle('Note (optional)'),
                TextField(
                  controller: _noteController,
                  enabled: !_isSubmitting,
                  maxLength: 500,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'e.g. Write "Happy Birthday Sari" on the cake',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CakeColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Place Order',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: CakeColors.dark,
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    );
  }
}