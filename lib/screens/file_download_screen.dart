import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/core/service/file_download.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/providers/messages/notification_provider.dart';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/repositories/commission_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/repositories/payment_transaction_repository.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class FileDownloadScreen extends ConsumerStatefulWidget {
  const FileDownloadScreen({super.key, required this.fileUrl});

  final String fileUrl;

  @override
  ConsumerState<FileDownloadScreen> createState() => _FileDownloadScreenState();
}

class _FileDownloadScreenState extends ConsumerState<FileDownloadScreen> {
  final _progress = ValueNotifier(0.0);
  String? _filePath;
  bool get _isSuccess => _filePath != null;
  Map<String, dynamic>? _args;

  late FileDownload _downloader;

  @override
  void initState() {
    super.initState();
    String url = widget.fileUrl;
    try {
      if (url.trim().startsWith('{')) {
        final decoded = jsonDecode(url);
        if (decoded is Map<String, dynamic>) {
          _args = decoded;
          url = decoded['url'] as String;
        }
      }
    } catch (e) {
      // Not JSON, assume direct URL
    }

    _downloader = FileDownload(Dio(), url: url);
    _startDownload();
  }

  Future<void> _deductCredit() async {
    if (_args == null) return;
    final cost = (_args!['cost'] as num?)?.toDouble();
    final description = _args!['description'] as String?;
    final commissionUserId = _args!['authorId'] as int?;

    if (cost == null || cost <= 0) return;

    final authNotifier = ref.read(authProvider.notifier);
    final profileRepo = ref.read(profileRepositoryProvider);

    try {
      await authNotifier.updateCredit(
        amount: cost,
        description: description ?? 'download',
        repo: profileRepo,
      );

      if (commissionUserId != null) {
        try {
          final totalCommission = CreditService.getAuthorCommission(cost);
          await ref.read(commissionRepositoryProvider).create({
            "id_user": commissionUserId,
            "kredit": totalCommission,
            "keterangan": "Seseorang baru saja membaca/mendownload/cetak comic ceritamu 👀",
            "type": "download",
            "created_at": DateTime.now().toIso8601String(),
          });

          // create payment_transaction
          final paymentTransactionRepo = ref.read(paymentTransactionRepositoryProvider);
          await paymentTransactionRepo.create({
            "user_id": commissionUserId,
            "type_transaction": "commission",
            "amount": totalCommission,
            "status": "success",
          });

          // Create Notification
          await ref.read(notificationRepositoryProvider).create({
            "user_id": commissionUserId,
            "type": "commission",
            "title": "Komisi Masuk",
            "message": "Yeay! Kamu dapat ${CreditService.formatCredit(totalCommission)} token dari download komik.",
          });

        } catch (_) {}
      }
    } catch (_) {
      // Silent error or show snackbar?
      // User already got the file, so maybe just log it.
      // But business wise this is bad.
      // Ideally we should show a warning.
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Gagal memproses pembayaran Token.")));
      }
    }
  }

  Future<void> _showNotification(String filePath) async {
    final t = AppLocalizations.of(context)!;
    final notif = ref.read(notificationProvider.notifier);

    await notif.showNotification(
      id: 1,
      title: t.downloadCompleteTitle,
      body: t.notificationDownloadSubtext,
      payload: NotificationData(
        status: NotificationStatus.download,
        download: NotificationDownload(filePath: filePath),
      ),
    );
  }

  void _startDownload() async {
    _downloader.startDownload(
      onSuccess: (filePath) async {
        await _deductCredit();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.commonDownloadComplete)),
          );

          _showNotification(filePath);
          setState(() {
            _filePath = filePath;
          });
          _progress.value = 0;
        }
      },
      onError: (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.commonDownloadFailed(error))),
          );
        }
      },
      onProgress: (progress) {
        _progress.value = progress;

        if (progress >= 1) {}
      },
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    _downloader.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = TextTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          style: theme.filledButtonStyles.secondary,
          onPressed: () => context.pop(),
          icon: const PhosphorIcon(PhosphorIconsBold.caretLeft),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.stranger),
          child: SizedBox.expand(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                SvgPicture.asset('assets/icons/download-thumbnail.svg'),
                const SizedBox(height: AppSpacing.outsider * 2 - AppSpacing.family),
                Text(
                  _isSuccess ? t.downloadCompleteTitle : t.downloadingComicTitle,
                  style: textTheme.titleLarge?.copyWith(color: AppColors.secondary60),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.friend),
                Text(
                  _isSuccess ? t.downloadCompleteSubtext : t.downloadingComicSubtext,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
          child: _isSuccess ? _buildCtaButtons() : _buildProgress(),
        ),
      ),
    );
  }

  Widget _buildCtaButtons() {
    final t = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => const HomeRoute().go(context),
          icon: const Icon(PhosphorIconsRegular.house, size: 24),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: FilledButton(
              onPressed: () async {
                final result = await OpenFilex.open(_filePath!);
                if (result.type != ResultType.done && mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(result.message)));
                }
              },
              child: Text(t.downloadCompleteCtaText),
            ),
          ),
        ),
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(PhosphorIconsRegular.arrowRight, size: 24),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        ),
      ],
    );
  }

  Widget _buildProgress() {
    return SizedBox(
      height: 20,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(RadiusSize.full),
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(width: 2, color: AppColors.secondary50),
                borderRadius: BorderRadius.circular(RadiusSize.full),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _progress,
              builder: (context, value, listenableChild) {
                final progress = value.clamp(0.0, 1.0);

                return TweenAnimationBuilder(
                  tween: Tween(begin: 0.0, end: progress),
                  duration: const Duration(milliseconds: 100),
                  builder: (context, p, child) =>
                      FractionallySizedBox(widthFactor: p, child: listenableChild),
                );
              },

              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.secondary50,
                  borderRadius: BorderRadius.all(Radius.circular(RadiusSize.full)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
