import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/models/analytics/transaction_history_item.dart';
import 'package:mama_story_flutter/providers/analytics/credit_transaction_history_provider.dart';
import 'package:mama_story_flutter/providers/service/date_filter_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/date_range_filter_button.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface.withOpacity(0.5)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.transactionTitle),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
              child: Column(
                children: [
                  Consumer(
                    builder: (context, ref, child) {
                      final filter = ref.watch(paymentDateFilterProvider);
                      return DateRangeFilterButton(
                        selectedDateRange: filter,
                        onDateRangeSelected: (range) {
                          ref
                              .read(paymentDateFilterProvider.notifier)
                              .setFilter(range.start, range.end);
                        },
                        onClear: () {
                          ref.read(paymentDateFilterProvider.notifier).clear();
                        },
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.neighbor),
                  const _PaymentSummary(),
                ],
              ),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                child: _PaymentHistoryList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentSummary extends ConsumerWidget {
  const _PaymentSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final transactionsState = ref.watch(creditTransactionHistoryProvider);
    final transactions = transactionsState.value?.list ?? <TransactionHistoryItem>[];

    final totalCount = transactions.length;
    final totalCredit = transactions
        .where((item) => item.type.toLowerCase() == 'credit')
        .fold<double>(0, (sum, item) => sum + item.amount);
    final totalDebit = transactions
        .where((item) => item.type.toLowerCase() != 'credit')
        .fold<double>(0, (sum, item) => sum + item.amount);

    String formatNumber(double? value) {
      if (value == null) return '-';
      return CreditService.formatCredit(value);
    }

    String formatCount(int value) => NumberFormat.decimalPattern('id_ID').format(value);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.padding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SummaryItem(
            label: t.transactionTotalHistory,
            value: formatCount(totalCount),
            backgroundColor: Colors.blue.shade50,
            textColor: Colors.blue.shade700,
          ),
          _SummaryItem(
            label: t.transactionTokenIn,
            value: formatNumber(totalCredit),
            backgroundColor: Colors.green.shade50,
            textColor: Colors.green.shade700,
          ),
          _SummaryItem(
            label: t.transactionTokenOut,
            value: formatNumber(totalDebit),
            backgroundColor: Colors.red.shade50,
            textColor: Colors.red.shade700,
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    this.backgroundColor,
    this.textColor,
  });

  final String label;
  final String value;
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: backgroundColor != null
          ? BoxDecoration(color: backgroundColor, borderRadius: BorderRadius.circular(8))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: textColor ?? theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentHistoryList extends ConsumerWidget {
  const _PaymentHistoryList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncHistory = ref.watch(creditTransactionHistoryProvider);

    return asyncHistory.when(
      data: (data) {
        final history = data.list;
        final hasMore = data.hasMore;
        final itemCount = history.length + (hasMore ? 1 : 0);

        if (history.isEmpty && !hasMore) {
          return Center(child: Text(AppLocalizations.of(context)!.transactionEmpty));
        }

        return ListView.separated(
          padding: const EdgeInsets.only(top: AppSpacing.padding),
          itemCount: itemCount,
          separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.neighbor),
          itemBuilder: (context, index) {
            if (index == history.length) {
              Future(() => ref.read(creditTransactionHistoryProvider.notifier).loadNextPage());
              return const AppShimmer(child: SizedBox(height: 100, width: double.infinity));
            }

            final item = history[index];
            return _PaymentHistoryCard(item: item);
          },
        );
      },
      error: (error, stackTrace) {
        debugPrint('Transaction History Error: $error');
        debugPrint('Stack Trace: $stackTrace');

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_rounded, size: 64, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.transactionLoadError,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.transactionErrorSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.invalidate(creditTransactionHistoryProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.of(context)!.commonTryAgain),
                ),
                const SizedBox(height: 16),
                Text(
                  'Error: $error',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
      loading: () => ListView.separated(
        itemCount: 5,
        separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.neighbor),
        itemBuilder: (context, index) =>
            const AppShimmer(child: SizedBox(height: 100, width: double.infinity)),
      ),
    );
  }
}

class _PaymentHistoryCard extends StatelessWidget {
  const _PaymentHistoryCard({required this.item});

  final TransactionHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = item.amount;
    final amountText = CreditService.formatCredit(amount);
    final isCredit = item.type.toLowerCase() == 'credit';
    final statusColor = isCredit ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.padding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.description ?? 'Transaksi',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${isCredit ? "+" : "-"}$amountText',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.neighbor),
          _ResultItem(
            label: AppLocalizations.of(context)!.transactionDate,
            value: item.createdAt != null
                ? DateFormat('dd MMM yyyy, HH:mm').format(item.createdAt!.toLocal())
                : '-',
          ),
          const SizedBox(height: 4),
          _ResultItem(
            label: AppLocalizations.of(context)!.transactionType,
            value: isCredit
                ? AppLocalizations.of(context)!.transactionTokenIn
                : AppLocalizations.of(context)!.transactionTokenOut,
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _ResultItem extends StatelessWidget {
  const _ResultItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
