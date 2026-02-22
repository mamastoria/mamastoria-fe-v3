import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class SingleComicDraft extends StatelessWidget {
  const SingleComicDraft({
    super.key,
    required this.draft,
    this.onPressed,
    this.onDetail,
    this.onDelete,
  });

  static const double coverSize = 70;

  final ComicDraftCompact draft;
  final Function()? onPressed;
  final Function()? onDetail;
  final Function()? onDelete;

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd-MM-yy HH:mm:ss').format(date.toLocal());
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Trigger rebuild
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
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
        children: [
          Expanded(
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ).merge(theme.textButtonStyles.neutral),
              onPressed: onPressed,
              child: Row(
                spacing: AppSpacing.friend,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Container(
                    height: coverSize,
                    width: coverSize,
                    decoration: BoxDecoration(
                      color: AppColors.neutral10,
                      borderRadius: BorderRadius.circular(8),
                      image: (draft.coverUrl != null && draft.coverUrl!.isNotEmpty)
                          ? DecorationImage(image: NetworkImage(draft.coverUrl!), fit: BoxFit.cover)
                          : null,
                    ),
                    child: (draft.coverUrl == null || draft.coverUrl!.isEmpty)
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(PhosphorIconsBold.image, size: 28, color: AppColors.neutral40),
                                const SizedBox(height: 4),
                                Text(
                                  draft.status == JobStatus.completed ||
                                          draft.status == JobStatus.published
                                      ? 'Gambar siap'
                                      : 'Sedang diproses',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.neutral40,
                                    fontSize: 10,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          )
                        : null,
                  ),

                  Expanded(
                    child: Column(
                      spacing: AppSpacing.family / 4,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          draft.title ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _formatDate(draft.createdAt),
                          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.neutral40),
                        ),
                        Row(
                          children: [
                            Text(
                              "${draft.pageCount ?? 'Belum ada'} Halaman",
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.neutral40,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Badges
                            if (draft.status != JobStatus.completed &&
                                draft.status != JobStatus.published) ...[
                              _StatusBadge(text: "Diproses", color: Colors.orange),
                              const SizedBox(width: 4),
                              _StatusBadge(text: "Private", color: Colors.grey),
                            ] else ...[
                              if (draft.statusPublish == true ||
                                  draft.status == JobStatus.published) ...[
                                _StatusBadge(text: "Public", color: Colors.blue),
                              ] else ...[
                                _StatusBadge(text: "Selesai", color: Colors.green),
                                const SizedBox(width: 4),
                                _StatusBadge(text: "Private", color: Colors.grey),
                              ],
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              // Detail button
              if (![
                JobStatus.failed,
                JobStatus.cancelled,
                JobStatus.partiallyFailed,
                JobStatus.scriptFailed,
                JobStatus.renderFailed,
                JobStatus.processing,
                JobStatus.queued,
                JobStatus.storyGenerated,
                JobStatus.generatingScript,
                JobStatus.rendering,
                JobStatus.processingIdea,
              ].contains(draft.status))
                SizedBox(
                  width: 75,
                  height: 32,
                  child: OutlinedButton(
                    onPressed: onDetail,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Detail', style: TextStyle(fontSize: 12)),
                  ),
                ),

              // Delete button
              SizedBox(
                width: 75,
                height: 32,
                child: OutlinedButton(
                  onPressed: onDelete,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(color: theme.colorScheme.error.withOpacity(0.5)),
                  ),
                  child: const Text('Delete', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}
