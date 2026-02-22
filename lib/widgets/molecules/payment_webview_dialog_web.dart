import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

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
  final String _iframeId = 'payment-iframe-${DateTime.now().millisecondsSinceEpoch}';
  bool _isLoading = true;
  html.IFrameElement? _iframeElement;

  @override
  void initState() {
    super.initState();
    _setupIframe();
    _setupMessageListener();
  }

  void _setupIframe() {
    // ignore: undefined_prefixed_name
    ui_web.platformViewRegistry.registerViewFactory(_iframeId, (int viewId) {
      final iframe = html.IFrameElement()
        ..src = widget.paymentUrl
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allow = 'payment';

      _iframeElement = iframe;

      iframe.onLoad.listen((event) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      });
      return iframe;
    });

    // Start API Polling
    _startApiPolling();
  }

  void _startApiPolling() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return false;

      // 1. Check Backend API Status
      if (widget.onCheckStatus != null) {
        try {
          final isSuccess = await widget.onCheckStatus!();
          if (isSuccess && mounted) {
            widget.onPaymentComplete?.call();
            Navigator.of(context).pop(true);
            return false;
          }
        } catch (_) {}
      }

      // 2. Check Iframe URL (Best Effort)
      if (_iframeElement != null) {
        try {
          final currentUrl = _iframeElement!.contentWindow?.location.toString() ?? '';
          if (currentUrl.contains('checkout.doku.com') &&
              (currentUrl.contains('/success') || currentUrl.contains('/complete'))) {
            widget.onPaymentComplete?.call();
            Navigator.of(context).pop(true);
            return false;
          }
        } catch (_) {}
      }

      return mounted;
    });
  }

  void _setupMessageListener() {
    html.window.onMessage.listen((event) {
      final data = event.data;
      if (data is Map) {
        final status = data['status'] as String?;
        if (status == 'success' || status == 'completed') {
          widget.onPaymentComplete?.call();
          if (mounted) Navigator.of(context).pop(true);
        } else if (status == 'failed' || status == 'cancelled') {
          widget.onPaymentFailed?.call();
          if (mounted) Navigator.of(context).pop(false);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(
        horizontal: size.width > 800 ? size.width * 0.15 : 16,
        vertical: 24,
      ),
      child: Container(
        constraints: BoxConstraints(maxWidth: 900, maxHeight: size.height * 0.9),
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
                    onPressed: () async {
                      // Final status check before closing
                      bool isSuccess = false;
                      // 1. Check API
                      if (widget.onCheckStatus != null) {
                        try {
                          isSuccess = await widget.onCheckStatus!();
                        } catch (_) {}
                      }

                      // 2. Check Iframe URL
                      if (!isSuccess && _iframeElement != null) {
                        try {
                          final url = _iframeElement!.contentWindow?.location.toString() ?? '';
                          if (url.contains('/success') || url.contains('/complete')) {
                            isSuccess = true;
                          }
                        } catch (_) {}
                      }

                      if (isSuccess && mounted) {
                        widget.onPaymentComplete?.call();
                        Navigator.of(context).pop(true);
                      } else {
                        // User closed manually. Return null (indeterminate/dismissed).
                        // Parent will decide whether to poll or show a neutral message.
                        Navigator.of(context).pop(null);
                      }
                    },
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: Stack(
                children: [
                  HtmlElementView(viewType: _iframeId),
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
