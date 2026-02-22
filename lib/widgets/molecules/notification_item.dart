import 'package:flutter/material.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/router/routes.dart';

import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/core/utils/notification_util.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/providers/messages/paginated_notification_provider.dart';
import 'package:mama_story_flutter/providers/messages/unread_notification_provider.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class NotificationItem extends ConsumerStatefulWidget {
  const NotificationItem({super.key, required this.notification});

  final Notif notification;

  @override
  ConsumerState<NotificationItem> createState() => _NotificationItemState();
}

class _NotificationItemState extends ConsumerState<NotificationItem> {
  late final ValueNotifier<bool> isActiveNotifier;

  bool get isActive => isActiveNotifier.value;
  Notif get notif => widget.notification;

  String _formatReadableDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return "${dt.day} ${months[dt.month - 1]} ${dt.year}, $hour:$minute";
  }

  @override
  void initState() {
    super.initState();
    isActiveNotifier = ValueNotifier(widget.notification.readAt == null);
  }

  @override
  void dispose() {
    super.dispose();

    isActiveNotifier.dispose();
  }

  Future<void> _readNotification(Notif notif) async {
    final isActive = notif.readAt == null;

    if (isActive) {
      isActiveNotifier.value = false;
      final repo = ref.read(notificationRepositoryProvider);
      await repo.read([notif.id.toString()]);

      // Refresh notification list and unread count
      ref.invalidate(paginatedNotificationProvider);
      ref.invalidate(unreadNotificationCountProvider);
    }

    final target = NotificationUtil(notif.data).getTarget();

    if (target != null && target.location != null && mounted) {
      context.go(const HomeRoute().location);
      context.push(target.location!);
    }
  }

  IconData _getNotificationIcon(String type, NotificationData data) {
    final t = type.toLowerCase();

    // 1. Check Type String (Exact & Contains)
    final title = (widget.notification.title ?? data.title ?? '').toLowerCase();

    if (t == 'request_comic') return PhosphorIconsBold.notepad;
    if (t == 'topup_success' || title.contains('topup')) return PhosphorIconsBold.coins;

    if (t.contains('comment')) return PhosphorIconsBold.chat;

    if (t == 'success' || t == 'create') return PhosphorIconsBold.notepad;
    if (t == 'referral_success') return PhosphorIconsBold.gift;
    if (t.contains('referral')) return PhosphorIconsBold.info;

    // Generic info handling
    if (t == 'info') {
      if (title.contains('topup')) return PhosphorIconsBold.coins;
      if (title.contains('komik')) return PhosphorIconsBold.chat;
      if (title.contains('register') || title.contains('gratis')) return PhosphorIconsBold.info;
      return PhosphorIconsBold.info;
    }

    if (t == 'register' || t == 'free_kredit') return PhosphorIconsBold.info;

    // 2. Check Notification Status from Data
    switch (data.status) {
      case NotificationStatus.success:
      case NotificationStatus.earning:
        return PhosphorIconsBold.coins;

      case NotificationStatus.newComment:
      case NotificationStatus.engagement:
      case NotificationStatus.recommendation:
      case NotificationStatus.milestoneLikes:
        return PhosphorIconsBold.chat;

      case NotificationStatus.info:
      case NotificationStatus.error:
      case NotificationStatus.quotaWarning:
      case NotificationStatus.welcome:
        return PhosphorIconsBold.info;

      default:
        // Final fallback
        return PhosphorIconsBold.chat;
    }
  }

  String _getLocalizedTitle(BuildContext context) {
    if (!context.mounted) return notif.title ?? notif.notificationData.title ?? '';
    final l10n = AppLocalizations.of(context)!;
    final type = notif.type.toLowerCase();
    final data = notif.notificationData;
    final title = notif.title ?? data.title ?? '';
    final rawTitle = title.toLowerCase();
    final message = (notif.message ?? data.message ?? '').toLowerCase();

    if (type == 'topup_success' || 
        rawTitle.contains('topup') || 
        rawTitle.contains('top up') ||
        message.contains('pembelian basic') ||
        rawTitle.contains('kariya') || 
        rawTitle.contains('berkarya')) {
      
      if (rawTitle.contains('kariya') || rawTitle.contains('berkarya')) {
        return l10n.notifTopupSuccessAltTitle;
      }
      return l10n.notifTopupSuccessTitle;
    }

    if (type == 'create' || type == 'success' || rawTitle.contains('komik selesai') || (message.contains('komik') && message.contains('selesai'))) {
      return l10n.notifComicFinishedTitle;
    }

    if (rawTitle.contains('request komik')) {
      final regExp = RegExp(r"komik '(.*?)'", caseSensitive: false);
      final match = regExp.firstMatch(title);
      return l10n.notifRequestComicTitle(match?.group(1) ?? data.comicTitle ?? '');
    }

    if (rawTitle.contains('yeay dapat') && rawTitle.contains('token')) {
      final regExp = RegExp(r'dapat ([\d.]+) token', caseSensitive: false);
      final match = regExp.firstMatch(title);
      return l10n.notifSouvenirTitle(match?.group(1) ?? '5');
    }

    if (rawTitle.contains('pengajuan pencairan token') || message.contains('pencairan token')) {
      return l10n.notifWithdrawalTitle;
    }

    if (rawTitle.contains('teman bergabung') || message.contains('kode referral')) {
      return l10n.notifFriendJoinedTitle;
    }

    if (rawTitle.contains('komisi masuk') ||
        data.status == NotificationStatus.earning ||
        message.contains('komisi')) {
      return l10n.notifCommissionTitle;
    }

    if (rawTitle.contains('pecah telor') || rawTitle.contains('menyukai comic')) {
      return l10n.notifLikeFirstTitle;
    }

    if (rawTitle.contains('keren') && rawTitle.contains('banyak penggemar')) {
      return l10n.notifLikeMilestoneTitle(
        data.comicTitle ?? '',
      );
    }

    if (rawTitle.contains('keren') && rawTitle.contains('membagikan comic')) {
      return l10n.notifShareTitle;
    }

    // Handle comment notifications which often have the pattern "{userName} mengomentari comic {comicTitle}"
    if (rawTitle.contains('mengomentari')) {
      final titleStr = notif.title ?? data.title ?? '';
      final regExp = RegExp(r'^(.*?) mengomentari comic (.*)$', caseSensitive: false);
      final match = regExp.firstMatch(titleStr);
      if (match != null) {
        return l10n.notifCommentTitle(
          match.group(2) ?? 'your comic',
          match.group(1) ?? 'Someone',
        );
      }
    }

    return notif.title ?? data.title ?? '';
  }

  String _getLocalizedMessage(BuildContext context) {
    if (!context.mounted) return notif.message ?? notif.notificationData.message ?? '';
    final l10n = AppLocalizations.of(context)!;
    final type = notif.type.toLowerCase();
    final data = notif.notificationData;
    final message = notif.message ?? data.message ?? '';
    final lowMessage = message.toLowerCase();
    final lowTitle = (notif.title ?? data.title ?? '').toLowerCase();

    if (type == 'topup_success' || 
        lowMessage.contains('topup') || 
        lowMessage.contains('top up') ||
        lowMessage.contains('pembelian basic') ||
        lowTitle.contains('kariya') ||
        lowTitle.contains('berkarya')) {
      
      final regExp = RegExp(r'(?:sebesar|Top Up) ([\d.]+)', caseSensitive: false);
      final match = regExp.firstMatch(message);
      final credits = match?.group(1) ?? '20';
      final formattedCredits = CreditService.formatCredit(double.tryParse(credits) ?? 20.0);

      if (lowMessage.contains('kariya') || lowMessage.contains('berkarya')) {
        return l10n.notifTopupSuccessAltMessage(formattedCredits);
      }
      return l10n.notifTopupSuccessMessage(formattedCredits);
    }

    if (type == 'create' || type == 'success' || (lowMessage.contains('komik') && lowMessage.contains('selesai'))) {
      final regExp = RegExp(r"Komik '(.*?)'", caseSensitive: false);
      final match = regExp.firstMatch(message);
      final comicTitle = match?.group(1) ?? data.comicTitle ?? '';
      return l10n.notifComicFinishedMessage(comicTitle);
    }

    if (lowMessage.contains('mendownload video') && lowMessage.contains('komisi')) {
      return l10n.notifCommissionDownloadMessage;
    }

    if (lowMessage.contains('mencetak komik hd')) {
      return l10n.notifCommissionPrintMessage;
    }

    if (lowMessage.contains('membaca/memutar komik')) {
      return l10n.notifCommissionReadMessage;
    }

    if (lowMessage.contains('mendownload pdf')) {
      return l10n.notifCommissionDownloadPdfMessage;
    }

    if (lowMessage.contains('request komik') || lowTitle.contains('request komik')) {
      final lines = message.split('\n');
      String judul = '', nama = '', tlp = '', alamat = '', catatan = '';
      for (var line in lines) {
        final l = line.trim();
        final lowL = l.toLowerCase();
        if (lowL.startsWith('judul:')) judul = l.substring(6).trim();
        else if (lowL.startsWith('nama:')) nama = l.substring(5).trim();
        else if (lowL.startsWith('no tlp:')) tlp = l.substring(7).trim();
        else if (lowL.startsWith('alamat:')) alamat = l.substring(7).trim();
        else if (lowL.startsWith('catatan:')) catatan = l.substring(8).trim();
      }
      return l10n.notifRequestComicMessage(alamat, judul, catatan, tlp, nama);
    }

    if (lowMessage.contains('memesan komik sovenir') || lowTitle.contains('komik sovenir')) {
      return l10n.notifSouvenirMessage;
    }

    if (lowMessage.contains('proses') && lowMessage.contains('24 jam')) {
      return l10n.notifWithdrawalProcessingMessage;
    }

    if (lowMessage.contains('pencairan token anda sebesar')) {
      final regExp = RegExp(r'sebesar ([\d.]+) token \((.*?)\) sedang diproses', caseSensitive: false);
      final match = regExp.firstMatch(message);
      return l10n.notifWithdrawalMessage(
        match?.group(2) ?? 'Rp 1.650.000',
        match?.group(1) ?? '100',
      );
    }

    if (lowMessage.contains('berhasil bergabung menggunakan kode referral')) {
      final regExp = RegExp(r'Teman Anda (.*?) berhasil bergabung', caseSensitive: false);
      final match = regExp.firstMatch(message);
      return l10n.notifFriendJoinedMessage(match?.group(1) ?? 'Someone');
    }

    if (lowMessage.contains('kamu dapat') && lowMessage.contains('dibaca/ditonton')) {
      final regExp = RegExp(r'dapat ([\d.]+) token karena komikmu (.*?) dibaca/ditonton', caseSensitive: false);
      final match = regExp.firstMatch(message);
      final rawAmount = match?.group(1) ?? '0.25';
      final formattedAmount = CreditService.formatCredit(double.tryParse(rawAmount) ?? 0.25);
      return l10n.notifReadCommissionMessage(
        match?.group(2) ?? 'your comic',
        formattedAmount,
      );
    }

    if (lowMessage.contains('hebat') && lowMessage.contains('disukai')) {
      final regExp = RegExp(r'disukai (\d+) orang', caseSensitive: false);
      final match = regExp.firstMatch(message);
      final count = int.tryParse(match?.group(1) ?? '1') ?? 1;

      final regExpTitle = RegExp(r'Hebat, (.*?) disukai', caseSensitive: false);
      final matchTitle = regExpTitle.firstMatch(message);
      final comicTitle = matchTitle?.group(1) ?? data.comicTitle ?? '';

      if (count > 1) {
        return l10n.notifLikeMilestoneMessage(comicTitle, count);
      } else {
        return l10n.notifLikeFirstMessage(comicTitle);
      }
    }

    if (lowMessage.contains('membagikan comic')) {
      final regExp = RegExp(r'^(.*?) membagikan comic (.*)$', caseSensitive: false);
      final match = regExp.firstMatch(message);
      return l10n.notifShareMessage(
        match?.group(2) ?? 'your comic',
        match?.group(1) ?? 'Someone',
      );
    }

    return message;
  }

  @override
  Widget build(BuildContext context) {
    final tx = TextTheme.of(context);
    final cs = ColorScheme.of(context);

    final data = notif.notificationData;
    final type = notif.type;

    // Debug print to help identify backend types
    // debugPrint("Notification - Type: $type, Status: ${data.status}");

    return Material(
      color: isActive ? AppColors.primary10.withValues(alpha: 0.4) : null,
      child: InkWell(
        onTap: () => _readNotification(notif),
        child: ListTile(
          leading: Builder(
            builder: (context) {
              if (type == 'create' && data.imgUrl != null && data.imgUrl!.isNotEmpty) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    data.imgUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: ColorScheme.of(context).primaryContainer,
                      ),
                      child: Icon(
                        PhosphorIconsBold.notepad,
                        color: ColorScheme.of(context).primary,
                      ),
                    ),
                  ),
                );
              }
              return Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: ColorScheme.of(context).primaryContainer,
                ),
                child: Icon(
                  _getNotificationIcon(type, data),
                  color: ColorScheme.of(context).primary,
                ),
              );
            },
          ),
          title: Text(
            _getLocalizedTitle(context),
            style: tx.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            softWrap: true,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getLocalizedMessage(context),
                style: tx.bodyMedium?.copyWith(height: 1.4),
                softWrap: true,
              ),
              const SizedBox(height: 4),
              Text(
                _formatReadableDate(notif.createdAt),
                style: tx.bodyMedium?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          trailing: isActive ? const PhosphorIcon(PhosphorIconsFill.dotOutline) : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          isThreeLine: true,
        ),
      ),
    );
  }
}
