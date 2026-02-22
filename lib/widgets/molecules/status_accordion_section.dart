import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_progress_card.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class StatusAccordionSection extends StatefulWidget {
  const StatusAccordionSection({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.count,
    required this.items,
    required this.emptyText,
    this.isLoading = false,
    this.onRefresh,
    this.onItemTap,
    this.onExpanded,
    this.loadingPlaceholderCount = 3,
    this.errorText,
    this.hasMore = false,
    this.onLoadMore,
    this.isLoadingMore = false,
    this.loadMoreLabel,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final int count;
  final List<ComicProgress> items;
  final String emptyText;
  final bool isLoading;
  final VoidCallback? onRefresh;
  final void Function(ComicProgress)? onItemTap;
  final VoidCallback? onExpanded;
  final int loadingPlaceholderCount;
  final String? errorText;
  final bool hasMore;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;
  final String? loadMoreLabel;

  @override
  State<StatusAccordionSection> createState() => _StatusAccordionSectionState();
}

class _StatusAccordionSectionState extends State<StatusAccordionSection>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded && widget.onExpanded != null) {
      widget.onExpanded!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border(left: BorderSide(color: widget.accentColor, width: 4)),
      ),
      child: Column(
        children: [
          Semantics(
            button: true,
            label: widget.title,
            value: widget.count.toString(),
            expanded: _expanded,
            child: InkWell(
              onTap: _toggle,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: AppSpacing.family),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: widget.accentColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(widget.icon, color: widget.accentColor, size: 22),
                    ),
                    const SizedBox(width: AppSpacing.family),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Text(
                            widget.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.neutral70,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: widget.accentColor.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${widget.count} ${AppLocalizations.of(context) != null && AppLocalizations.of(context)!.localeName == 'en' ? 'comics' : 'komik'}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: widget.accentColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.friend,
                      children: [
                        IconButton(
                          tooltip: 'Refresh',
                          onPressed: widget.onRefresh,
                          icon: const Icon(PhosphorIconsBold.arrowClockwise),
                        ),
                        Icon(
                          _expanded ? PhosphorIconsBold.caretUp : PhosphorIconsBold.caretDown,
                          color: AppColors.neutral50,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: ClipRect(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 220),
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.neighbor),
                  child: _buildBody(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (widget.errorText != null) {
      return Column(
        spacing: AppSpacing.family,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.errorText!, style: Theme.of(context).textTheme.bodyMedium),
          TextButton.icon(
            onPressed: widget.onRefresh,
            icon: const Icon(PhosphorIconsBold.arrowClockwise),
            label: Text(AppLocalizations.of(context)?.commonRetry ?? 'Coba lagi'),
          ),
        ],
      );
    }

    if (widget.isLoading) {
      return _buildSkeleton();
    }

    if (widget.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.friend),
        child: Text(widget.emptyText, style: Theme.of(context).textTheme.bodyMedium),
      );
    }

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width > 1080
                ? 4
                : width > 900
                ? 3
                : 2;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: AppSpacing.family,
                crossAxisSpacing: AppSpacing.family,
                childAspectRatio: width < 600 ? 0.64 : (width > 1200 ? 0.85 : 0.8),
              ),
              itemCount: widget.items.length,
              itemBuilder: (context, index) => ComicProgressCard(
                comic: widget.items[index],
                accentColor: widget.accentColor,
                onTap: widget.onItemTap != null
                    ? () => widget.onItemTap!(widget.items[index])
                    : widget.items[index].onTap,
              ),
            );
          },
        ),
        if (widget.hasMore) ...[
          const SizedBox(height: AppSpacing.friend),
          if (widget.isLoadingMore)
            const Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            Center(
              child: TextButton(
                onPressed: widget.onLoadMore,
                child: Text(
                  widget.loadMoreLabel ??
                      (AppLocalizations.of(context)?.commonLoadMore ?? 'Load More'),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildSkeleton() => Wrap(
    spacing: AppSpacing.friend,
    runSpacing: AppSpacing.friend,
    children: List.generate(widget.loadingPlaceholderCount, (_) => ComicProgressCard.skeleton()),
  );
}
