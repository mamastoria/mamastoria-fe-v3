import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:async';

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
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PaymentWebViewDialog(
        paymentUrl: paymentUrl,
        onPaymentComplete: onPaymentComplete,
        onPaymentFailed: onPaymentFailed,
        onCheckStatus: onCheckStatus,
      ),
    );
  }

  @override
  State<PaymentWebViewDialog> createState() => _PaymentWebViewDialogState();
}

class _PaymentWebViewDialogState extends State<PaymentWebViewDialog> {
  late final WebViewController _controller;
  bool _isLoading = true;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _setupWebView();
    _startApiPolling();
  }

  void _setupWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
              });
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }

            // Check if URL indicates success
            if (url.contains('checkout.doku.com') &&
                (url.contains('/success') || url.contains('/complete'))) {
              widget.onPaymentComplete?.call();
              if (mounted) Navigator.of(context).pop(true);
            } else if (url.contains('/failed') || url.contains('/cancel')) {
              widget.onPaymentFailed?.call();
              if (mounted) Navigator.of(context).pop(false);
            }
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _startApiPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }

      // Check Backend API Status
      if (widget.onCheckStatus != null) {
        try {
          final isSuccess = await widget.onCheckStatus!();
          if (isSuccess && mounted) {
            timer.cancel();
            widget.onPaymentComplete?.call();
            Navigator.of(context).pop(true);
          }
        } catch (e) {
          debugPrint('Status check error: $e');
        }
      }
    });
  }

  Future<void> _handleClose() async {
    bool isSuccess = false;

    // Final status check before closing
    if (widget.onCheckStatus != null) {
      try {
        isSuccess = await widget.onCheckStatus!();
      } catch (e) {
        debugPrint('Final status check error: $e');
      }
    }

    if (!mounted) return;

    if (isSuccess) {
      widget.onPaymentComplete?.call();
      Navigator.of(context).pop(true);
    } else {
      // User closed manually - return null (indeterminate)
      Navigator.of(context).pop(null);
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: BoxConstraints(maxWidth: 600, maxHeight: size.height * 0.9),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary5,
                border: Border(bottom: BorderSide(color: AppColors.neutral10)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pembayaran',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.neutral,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const PhosphorIcon(PhosphorIconsBold.x, color: AppColors.neutral50),
                    onPressed: _handleClose,
                  ),
                ],
              ),
            ),

            // WebView Content
            Expanded(
              child: Stack(
                children: [
                  WebViewWidget(controller: _controller),
                  if (_isLoading)
                    Container(
                      color: Colors.white,
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Memuat halaman pembayaran...'),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Footer info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary5,
                border: Border(top: BorderSide(color: AppColors.neutral10)),
              ),
              child: Row(
                children: [
                  const PhosphorIcon(
                    PhosphorIconsFill.shieldCheck,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pembayaran aman melalui Doku',
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral50),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
