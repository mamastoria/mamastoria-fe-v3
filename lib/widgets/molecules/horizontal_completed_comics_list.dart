import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/section_bar.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class HorizontalCompletedComicsList extends ConsumerWidget {
  const HorizontalCompletedComicsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Watch comicDraftsProvider to get all drafts, then filter for completed
    final asyncDrafts = ref.watch(comicDraftsProvider);

    return asyncDrafts.when(
      data: (state) {
        // FILTER ONLY COMPLETED (AND PUBLISHED)
        final completedList = state.list
            .where((d) => d.status == JobStatus.completed || d.status == JobStatus.published)
            .toList();

        if (completedList.isEmpty) {
          return Column(
            children: [
              const SectionBar(title: "Komik Mu"),
              const SizedBox(height: AppSpacing.friend),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "Belum ada komik yang selesai",
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            const SectionBar(title: "Komik Mu"),
            const SizedBox(height: AppSpacing.friend),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: completedList.length,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemBuilder: (context, index) {
                  final comic = completedList[index];
                  return _CompletedComicCard(comic: comic);
                },
                separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.family),
              ),
            ),
          ],
        );
      },
      loading: () => Column(
        children: [
          const SectionBar(title: "Komik Mu"),
          const SizedBox(height: AppSpacing.friend),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              itemBuilder: (context, index) {
                return const AppShimmer(child: Skeleton(height: 160, width: 110, radius: 12));
              },
              separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.family),
            ),
          ),
        ],
      ),
      error: (error, stack) => Column(
        children: [
          const SectionBar(title: "Komik Mu"),
          const SizedBox(height: AppSpacing.friend),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Error memuat komik",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.red),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedComicCard extends StatelessWidget {
  final dynamic comic;

  const _CompletedComicCard({required this.comic});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (comic.comicId != null) {
          ReviewDraftRoute(comicId: comic.comicId!).push(context);
        }
      },
      child: Container(
        width: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Comic cover image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: comic.coverUrl != null && comic.coverUrl!.isNotEmpty
                  ? LoadingImageNetwork(comic.coverUrl!, fit: BoxFit.cover)
                  : Container(
                      color: Colors.grey[300],
                      child: const Center(child: Icon(PhosphorIconsBold.books)),
                    ),
            ),
            // Title overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                child: Text(
                  comic.title ?? "Komik",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
