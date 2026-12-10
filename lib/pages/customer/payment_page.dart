import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../providers/customer_order_provider.dart';
import 'customer_home_page.dart' show CakeColors;
import 'customer_helpers.dart';

// Halaman bayar: tampilkan QRIS dan total, lalu upload bukti transfer.
// QRIS statis, jadi nominal harus diketik customer sendiri sesuai total.
class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key, required this.order, this.rejectReason});

  final Order order;

  // Alasan penolakan dari kasir (jika bukti sebelumnya ditolak).
  final String? rejectReason;

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const int _maxBytes = 2 * 1024 * 1024; // batas backend: 2 MB

  final ImagePicker _picker = ImagePicker();

  XFile? _picked;
  Uint8List? _previewBytes;

  String? _qrisUrl;
  bool _isLoadingQris = true;
  String? _qrisError;

  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadQris();
  }

  Future<void> _loadQris() async {
    setState(() {
      _isLoadingQris = true;
      _qrisError = null;
    });

    try {
      final url = await context.read<CustomerOrderProvider>().loadQrisImageUrl(
        force: true,
      );

      if (!mounted) return;

      setState(() {
        _qrisUrl = url;
        _isLoadingQris = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _qrisError = errorText(error);
        _isLoadingQris = false;
      });
    }
  }

  Future<void> _pickProof() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();

      if (!mounted) return;

      if (bytes.length > _maxBytes) {
        _showMessage('Image is larger than 2 MB. Please choose a smaller one.');
        return;
      }

      setState(() {
        _picked = picked;
        _previewBytes = bytes;
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage('Failed to select image: $error');
    }
  }

  Future<void> _upload() async {
    final picked = _picked;

    if (picked == null || _isUploading) return;

    setState(() => _isUploading = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await context.read<CustomerOrderProvider>().uploadProof(
        orderId: widget.order.id,
        imagePath: picked.path,
      );

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Payment proof sent. Please wait for confirmation.'),
        ),
      );

      // Kembali ke beranda; status bisa dicek di tab Orders.
      navigator.popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isUploading = false);
      _showMessage(errorText(error));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final canUpload = order.status == 'pending';

    return Scaffold(
      backgroundColor: CakeColors.background,
      appBar: AppBar(
        backgroundColor: CakeColors.background,
        elevation: 0,
        foregroundColor: CakeColors.dark,
        title: Text(
          'Payment  #${order.id}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.rejectReason != null &&
              widget.rejectReason!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Your previous proof was rejected: ${widget.rejectReason}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Total yang harus dibayar (QRIS statis: nominal diketik manual)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  'Total to pay',
                  style: TextStyle(color: CakeColors.muted),
                ),
                const SizedBox(height: 6),
                Text(
                  rupiahFormat.format(order.total),
                  style: const TextStyle(
                    color: CakeColors.primary,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Enter this exact amount when paying.',
                  style: TextStyle(color: CakeColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // QRIS
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  'Scan QRIS',
                  style: TextStyle(
                    color: CakeColors.dark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildQris(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (canUpload) ...[
            const Text(
              'Payment proof',
              style: TextStyle(
                color: CakeColors.dark,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _isUploading ? null : _pickProof,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CakeColors.pink, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _previewBytes == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.upload_file_rounded,
                              size: 40,
                              color: CakeColors.primary,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Tap to choose your transfer receipt',
                              style: TextStyle(color: CakeColors.muted),
                            ),
                            Text(
                              'JPG, PNG or WEBP, max 2 MB',
                              style: TextStyle(
                                color: CakeColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        )
                      : Image.memory(
                          _previewBytes!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: (_picked == null || _isUploading) ? null : _upload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: CakeColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isUploading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Send Payment Proof',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _isUploading
                  ? null
                  : () => Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst),
              child: const Text('Pay later'),
            ),
          ] else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(orderStatusHint(order.status)),
            ),
        ],
      ),
    );
  }

  Future<void> _saveQris() async {
    final url = _qrisUrl;
    if (url == null) return;

    final messenger = ScaffoldMessenger.of(context);

    try {
      final response = await Dio().get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );

      await Gal.putImageBytes(
        Uint8List.fromList(response.data!),
        name: 'mycake_qris',
      );

      messenger.showSnackBar(
        const SnackBar(content: Text('QRIS saved to your gallery.')),
      );
    } catch (e) {
      debugPrint('Save QRIS error: $e');
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Widget _buildQris() {
    if (_isLoadingQris) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: CircularProgressIndicator(color: CakeColors.primary),
        ),
      );
    }

    if (_qrisError != null) {
      return Column(
        children: [
          Text(_qrisError!, textAlign: TextAlign.center),
          TextButton(onPressed: _loadQris, child: const Text('Retry')),
        ],
      );
    }

    final url = _qrisUrl;

    if (url == null) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'QRIS is not available yet. Please contact the shop.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      children: [
        Image.network(
          url,
          height: 260,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;

            return const SizedBox(
              height: 260,
              child: Center(
                child: CircularProgressIndicator(color: CakeColors.primary),
              ),
            );
          },
          errorBuilder: (_, _, _) => const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Unable to load the QRIS image.'),
          ),
        ),
        TextButton.icon(
          onPressed: _saveQris,
          icon: const Icon(Icons.download),
          label: const Text('Save QRIS'),
        ),
      ],
    );
  }
}
