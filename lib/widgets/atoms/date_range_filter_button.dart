import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/models/services/date_filter_state.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class DateRangeFilterButton extends StatelessWidget {
  const DateRangeFilterButton({
    super.key,
    required this.selectedDateRange,
    required this.onDateRangeSelected,
    this.onClear,
  });

  final DateFilterState selectedDateRange;
  final Function(DateTimeRange) onDateRangeSelected;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasFilter = selectedDateRange.startDate != null || selectedDateRange.endDate != null;

    return InkWell(
      onTap: () async {
        final initialRange =
            (selectedDateRange.startDate != null && selectedDateRange.endDate != null)
            ? DateTimeRange(start: selectedDateRange.startDate!, end: selectedDateRange.endDate!)
            : null;

        final newRange = await showDateRangePicker(
          context: context,
          initialDateRange: initialRange,
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (context, child) {
            return Theme(
              data: theme.copyWith(
                colorScheme: theme.colorScheme.copyWith(
                  primary: AppColors.primary,
                  onPrimary: Colors.white,
                  surface: Colors.white,
                  onSurface: AppColors.neutral70,
                ),
              ),
              child: child!,
            );
          },
        );

        if (newRange != null) {
          onDateRangeSelected(newRange);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: hasFilter ? AppColors.primary.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: hasFilter ? AppColors.primary : AppColors.neutral30, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              PhosphorIconsRegular.calendar,
              size: 18,
              color: hasFilter ? AppColors.primary : AppColors.neutral50,
            ),
            const SizedBox(width: 8),
            Text(
              _getDisplayText(context),
              style: theme.textTheme.bodySmall?.copyWith(
                color: hasFilter ? AppColors.primary : AppColors.neutral70,
                fontWeight: hasFilter ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (hasFilter && onClear != null) ...[
              const SizedBox(width: 8),
              InkWell(
                onTap: onClear,
                radius: 12,
                child: Icon(PhosphorIconsRegular.xCircle, size: 16, color: AppColors.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getDisplayText(BuildContext context) {
    if (selectedDateRange.startDate == null || selectedDateRange.endDate == null) {
      return AppLocalizations.of(context)!.dateFilterLabel;
    }

    final df = DateFormat('dd MMM yyyy');
    return "${df.format(selectedDateRange.startDate!)} - ${df.format(selectedDateRange.endDate!)}";
  }
}
