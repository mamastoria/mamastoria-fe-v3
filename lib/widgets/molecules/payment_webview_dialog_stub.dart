import 'package:flutter/material.dart';

class PaymentWebViewDialog extends StatefulWidget {
  final String paymentUrl;
  final VoidCallback? onPaymentComplete;
  final VoidCallback? onPaymentFailed;
  final Future<bool> Function()? onCheckStatus;

  const PaymentWebViewDialog({
    super.key,
    required this.paymentUrl,
    this.onPaymentComplete,
    this.onPaymentFailed,
    this.onCheckStatus,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String paymentUrl,
    VoidCallback? onPaymentComplete,
    VoidCallback? onPaymentFailed,
    Future<bool> Function()? onCheckStatus,
  }) async {
    // Open in external browser or show error

    // Optionally launch URL here if using url_launcher

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pembayaran'),
        content: const Text(
          'Fitur pembayaran ini hanya tersedia di versi Web. '
          'Silakan akses versi Web untuk melanjutkan pembayaran.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  State<PaymentWebViewDialog> createState() => _PaymentWebViewDialogState();
}

class _PaymentWebViewDialogState extends State<PaymentWebViewDialog> {
  @override
  Widget build(BuildContext context) {
    return const SizedBox();
  }
}
