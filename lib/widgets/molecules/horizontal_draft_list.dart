import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/section_bar.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';

import 'package:mama_story_flutter/core/utils/dialog_utils.dart';
import 'package:dio/dio.dart';
import 'package:mama_story_flutter/repositories/draft_repository.dart';


class HorizontalDraftList extends ConsumerWidget {
  const HorizontalDraftList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch comicDraftsProvider directly
    final asyncDrafts = ref.watch(comicDraftsProvider);

    debugPrint('=== HorizontalDraftList ===');
    debugPrint('asyncDrafts state: $asyncDrafts');

    return asyncDrafts.when(
      data: (state) {
        debugPrint('Draft data received: ${state.list.length} items');
        state.list.forEach((draft) {
          debugPrint('  - ${draft.title} (id: ${draft.comicId}, status: ${draft.status})');
        });

        final drafts = state.list;
        if (drafts.isEmpty) {
          debugPrint('Drafts list is empty');
          return Column(
            children: [
              const SectionBar(title: "Komik Buatan Sendiri"),
              const SizedBox(height: AppSpacing.friend),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "Belum ada komik yang dibuat",
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            const SectionBar(title: "Komik Buatan Sendiri"),
            const SizedBox(height: AppSpacing.friend),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: drafts.length,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemBuilder: (context, index) {
                  final draft = drafts[index];
                  return _DraftCard(draft: draft);
                },
                separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.family),
              ),
            ),
          ],
        );
      },
      error: (e, st) {
        debugPrint('Comic Drafts Error: $e\n$st');
        return Column(
          children: [
            const SectionBar(title: "Komik Buatan Sendiri"),
            const SizedBox(height: AppSpacing.friend),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Error loading drafts",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.red[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.red[600]),
                  ),
                ],
              ),
            ),
          ],
        );
      },
      loading: () => Column(
        children: [
          const SectionBar(title: "Komik Buatan Sendiri"),
          const SizedBox(height: AppSpacing.friend),
          SizedBox(
            height: 160,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (context, index) =>
                  const AppShimmer(child: Skeleton(radius: 12, width: 100, height: 160)),
              separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.family),
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftCard extends ConsumerWidget {
  const _DraftCard({required this.draft});

  final ComicDraftCompact draft;

  Future<void> _onDraftItemClicked(BuildContext context, WidgetRef ref) async {
    if (draft.comicId == null) return;
    final comicId = draft.comicId!;

    DialogUtils.loading(context);

    try {
      final repo = ref.read(draftRepositoryProvider);
      final response = await repo.panels(comicId, cancelToken: CancelToken());
      final data = response.data;

      if (!context.mounted) return;
      DialogUtils.close(context);

      JobStatus status = data?.status ?? JobStatus.processing;

      final panels = data?.panels ?? [];
      if (panels.isNotEmpty) {
        final hasImages = panels.any((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty);
        if (hasImages) {
          status = JobStatus.completed;
        } else if (status == JobStatus.processing && panels.isNotEmpty) {
          status = JobStatus.scriptReady;
        }
      }

      switch (status) {
        case JobStatus.idle:
          IdleDraftRoute(comicId: comicId).push(context);
          break;
        case JobStatus.pending:
        case JobStatus.processing:
        case JobStatus.queued:
        case JobStatus.rendering:
        case JobStatus.generatingScript:
          ProcessingDraftRoute(comicId: comicId).push(context);
          break;
        case JobStatus.scriptReady:
          EditDraftTextRoute(comicId: comicId).push(context);
          break;
        case JobStatus.completed:
        case JobStatus.published:
          ReviewDraftRoute(comicId: comicId).push(context);
          break;
        default:
          ProcessingDraftRoute(comicId: comicId).push(context);
          break;
      }
    } catch (e) {
      if (context.mounted) {
        DialogUtils.close(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat status komik: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      onTap: () => _onDraftItemClicked(context, ref),
      child: SizedBox(
        width: 100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  LoadingImageNetwork(
                    draft.coverUrl ?? '',
                    height: double.infinity,
                    width: double.infinity,
                    radius: 12,
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: badges),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              draft.title ?? "Tanpa Judul",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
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
