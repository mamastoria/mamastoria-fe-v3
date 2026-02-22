import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ComicDraftGridItem extends StatelessWidget {
  const ComicDraftGridItem({super.key, required this.draft, this.onPressed, this.onDelete});

  final ComicDraftCompact draft;
  final VoidCallback? onPressed;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Determine badges
    List<Widget> badges = [];

    if (draft.status != JobStatus.completed && draft.status != JobStatus.published) {
      // Case 1: Processing / Not Finished
      badges.add(_StatusBadge(text: "Diproses", color: Colors.orange));
      badges.add(const SizedBox(height: 4));
      badges.add(_StatusBadge(text: "Private", color: Colors.grey));
    } else {
      // Case 2: Completed or Published
      if (draft.statusPublish == true || draft.status == JobStatus.published) {
        // Public
        badges.add(_StatusBadge(text: "Public", color: Colors.blue));
      } else {
        // Private
        badges.add(_StatusBadge(text: "Selesai", color: Colors.green));
        badges.add(const SizedBox(height: 4));
        badges.add(_StatusBadge(text: "Private", color: Colors.grey));
      }
    }

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.neutral10,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      image: draft.coverUrl != null
                          ? DecorationImage(image: NetworkImage(draft.coverUrl!), fit: BoxFit.cover)
                          : null,
                    ),
                    child: draft.coverUrl != null
                        ? null
                        : const Center(
                            child: Icon(
                              PhosphorIconsBold.image,
                              size: 32,
                              color: AppColors.neutral40,
                            ),
                          ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: badges),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    draft.title ?? 'Tanpa Judul',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${draft.pageCount ?? 0} Halaman",
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral40),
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
