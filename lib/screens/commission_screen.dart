import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';

import 'package:mama_story_flutter/models/commission/commission.dart';
import 'package:mama_story_flutter/providers/commission/commission_provider.dart';

import 'package:mama_story_flutter/services/credit_service.dart';

import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/providers/service/date_filter_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/date_range_filter_button.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class CommissionScreen extends ConsumerWidget {
  const CommissionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableCommissionAsync = ref.watch(availableCommissionProvider);
    final availableCommission = availableCommissionAsync.asData?.value ?? 0;

    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(color: theme.colorScheme.surface.withOpacity(0.5)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(PhosphorIconsRegular.arrowLeft, color: AppColors.neutral70, size: 24),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            t.commissionTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.neutral70,
            ),
          ),
          centerTitle: false,
          actions: [
            IconButton(
              icon: Icon(PhosphorIconsBold.arrowClockwise, color: AppColors.primary, size: 24),
              onPressed: () {
                ref.invalidate(availableCommissionProvider);
                ref.invalidate(commissionListProvider);
              },
              tooltip: "Refresh",
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            const SizedBox(height: 16),
            // Header Balance Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.commissionAvailable,
                          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.neutral50),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(PhosphorIconsBold.coins, color: AppColors.primary, size: 28),
                            const SizedBox(width: 8),
                            Text(
                              CreditService.formatCredit(availableCommission.toDouble()),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                                fontSize: 28,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "token",
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.neutral50,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.commissionFormula,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.neutral40,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                    FilledButton(
                      onPressed: () {
                        const WithdrawalRoute().go(context);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.neutral30,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Row(
                        children: [
                          Text(
                            t.commissionWithdraw,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(width: 4),
                          Icon(PhosphorIconsRegular.caretRight, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // List Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.commissionHistory,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.neutral70,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Consumer(
                      builder: (context, ref, child) {
                        final filter = ref.watch(commissionDateFilterProvider);
                        return DateRangeFilterButton(
                          selectedDateRange: filter,
                          onDateRangeSelected: (range) {
                            ref
                                .read(commissionDateFilterProvider.notifier)
                                .setFilter(range.start, range.end);
                          },
                          onClear: () {
                            ref.read(commissionDateFilterProvider.notifier).clear();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: const _CommissionList(),
              ),
            ),
          ],
        ), // Close body Column
      ), // Close Scaffold
    ); // Close Container
  }
}

class _CommissionList extends ConsumerWidget {
  const _CommissionList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final asyncCommissions = ref.watch(commissionListProvider);
    final theme = Theme.of(context);

    return asyncCommissions.when(
      data: (response) {
        final commissions = response.data;
        if (commissions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(PhosphorIconsRegular.receipt, size: 64, color: AppColors.neutral30),
                const SizedBox(height: 12),
                Text(
                  t.commissionEmpty,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.neutral40),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: commissions.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = commissions[index];
            return _CommissionCard(item: item);
          },
        );
      },
      error: (error, stackTrace) {
        // Log error for debugging
        debugPrint('Commission List Error: $error');
        debugPrint('Stack Trace: $stackTrace');

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(PhosphorIconsRegular.warningCircle, size: 64, color: AppColors.secondary),
                const SizedBox(height: 16),
                Text(
                  t.commissionLoadError,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  t.commissionErrorSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.neutral50),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.invalidate(commissionListProvider);
                  },
                  icon: Icon(PhosphorIconsRegular.arrowClockwise),
                  label: Text(t.commonRetry),
                ),
                if (error.toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      "Debug: ${error.toString()}",
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.neutral40, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
      loading: () => ListView.separated(
        itemCount: 5,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            const AppShimmer(child: SizedBox(height: 120, width: double.infinity)),
      ),
    );
  }
}

class _CommissionCard extends StatelessWidget {
  const _CommissionCard({required this.item});

  final Commission item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    IconData getCommissionIcon(String? type) {
      switch (type) {
        case 'request_comic':
          return PhosphorIconsBold.notepad;
        case 'read':
        case 'like':
          return PhosphorIconsBold.eye;
        case 'topup_success':
          return PhosphorIconsBold.coins;
        default:
          return PhosphorIconsBold.coins;
      }
    }

    String getLocalizedTitle(BuildContext context) {
      final t = AppLocalizations.of(context)!;
      final rawTitle = (item.title ?? '').toLowerCase();
      final title = item.title ?? '';

      if (rawTitle.contains('mendownload video') || rawTitle.contains('download video')) {
        return t.notifCommissionDownloadMessage;
      }
      if (rawTitle.contains('mendownload pdf') || rawTitle.contains('download pdf')) {
        return t.notifCommissionDownloadPdfMessage;
      }
      if (rawTitle.contains('mencetak komik hd') || rawTitle.contains('print hd')) {
        return t.notifCommissionPrintMessage;
      }
      if (rawTitle.contains('membaca/memutar komik') || rawTitle.contains('read/play')) {
        return t.notifCommissionReadMessage;
      }
      if (rawTitle.contains('komisi dari pembacaan komik') || rawTitle.contains('commission from comic reading')) {
        final regExp = RegExp(r'komik: (.*)', caseSensitive: false);
        final match = regExp.firstMatch(title);
        return t.commissionFromReadingTitle(match?.group(1) ?? '');
      }
      if (rawTitle.contains('komik mu:') && (rawTitle.contains('dibaca/ditonton') || rawTitle.contains('read/watched'))) {
        final regExp = RegExp(r'komik mu: (.*) dibaca/ditonton', caseSensitive: false);
        final match = regExp.firstMatch(title);
        final amountRegExp = RegExp(r'dapat ([\d.]+) token', caseSensitive: false);
        final amountMatch = amountRegExp.firstMatch(title);
        final rawAmount = amountMatch?.group(1) ?? (item.amount != null ? item.amount!.toString() : '0.25');
        return t.commissionComicReadDetail(
          match?.group(1) ?? '',
          CreditService.formatCredit(double.tryParse(rawAmount) ?? 0.25),
        );
      }
      if (rawTitle.contains('ada yang menonton/membaca komik mu') || rawTitle.contains('someone watched/read your comic')) {
        final amountRegExp = RegExp(r'komisi ([\d.]+) token', caseSensitive: false);
        final amountMatch = amountRegExp.firstMatch(title);
        final rawAmount = amountMatch?.group(1) ?? (item.amount != null ? item.amount!.toString() : '0.25');
        return t.commissionGeneralReadDetail(
          CreditService.formatCredit(double.tryParse(rawAmount) ?? 0.25),
        );
      }
      if (rawTitle.contains('memesan komik sovenir') || rawTitle.contains('ordered a souvenir')) {
        return t.notifSouvenirMessage;
      }
      if (rawTitle.contains('titipan souvenir') || rawTitle.contains('souvenir comic')) {
        return t.notifSouvenirMessage;
      }

      return item.title ?? 'Commission';
    }

    final t = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral10, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary10,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(getCommissionIcon(item.type), color: AppColors.primary, size: 32),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getLocalizedTitle(context),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutral70,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t.commissionTotalLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.primary70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(PhosphorIconsBold.coins, color: AppColors.primary, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          item.amount != null ? CreditService.formatCredit(item.amount!) : '-',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.neutral70,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          t.commissionTokenLabel,
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral50),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (item.createdAt != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        t.commissionDateLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.primary70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        DateFormat('dd MMM yyyy • HH:mm').format(item.createdAt!),
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral50),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
