import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/single_comic_draft.dart';
import 'package:mama_story_flutter/widgets/atoms/single_comic_draft_skeleton.dart';

import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:mama_story_flutter/core/utils/dialog_utils.dart';
import 'package:dio/dio.dart';
import 'package:mama_story_flutter/repositories/draft_repository.dart';

class ComicDraftSliverList extends StatelessWidget {
  const ComicDraftSliverList({super.key, this.showCompleted = false});

  final bool showCompleted;

  static const provider = comicDraftsProvider;
  static Future refresh(WidgetRef ref) => ref.refresh(provider.future);

  Future<void> _onDraftItemClicked(
    BuildContext context,
    WidgetRef ref,
    ComicDraftCompact draft,
  ) async {
    if (draft.comicId == null) return;

    final comicId = draft.comicId!;
    debugPrint("DEBUG: _onDraftItemClicked $comicId");

    // For completed/published/idle, we might trust the list status to be faster,
    // but user requested to check panels specifically.
    // However, explicitly for "Diproses" (Processing), we definitely want to check.
    // Let's just check for all to be safe and consistent as requested.

    DialogUtils.loading(context);

    try {
      // Use repository directly to avoid provider lifecycle issues (premature cancellation)
      final repo = ref.read(draftRepositoryProvider);
      final response = await repo.panels(comicId, cancelToken: CancelToken());
      final data = response.data;

      if (!context.mounted) return;
      DialogUtils.close(context);

      // Use status from response, or infer 'processing' as fallback
      JobStatus status = data?.status ?? JobStatus.processing;

      // Explicitly check for images as requested: "If panels are ready... comic should be displayed"
      // This overrides status if images are already present
      final panels = data?.panels ?? [];
      if (panels.isNotEmpty) {
        final hasImages = panels.any((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty);
        if (hasImages) {
          status = JobStatus.completed;
        }
        // Removed heuristic: DO NOT promote processing to scriptReady just because panels exist.
        // User wants "Rendering" (which might start as processing) to show loading, not edit script.
        // "script_ready" must be explicit.
        /* else if (status == JobStatus.processing && panels.isNotEmpty) {
          status = JobStatus.scriptReady;
        } */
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

  Future<void> _handleDelete(BuildContext context, WidgetRef ref, int id) async {
    try {
      await ref.read(comicRepositoryProvider).deleteDraft(id);
      if (context.mounted) refresh(ref);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to delete draft: $e')));
      }
    }
  }

  Future<void> _handleDetail(BuildContext context, WidgetRef ref, int id) async {
    ComicDetailRoute(comicId: id).push(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Consumer(
      builder: (context, ref, child) {
        final asyncDrafts = ref.watch(provider);

        return asyncDrafts.when(
          data: (drafts) {
            // Filter drafts based on the `showCompleted` flag.
            final activeDrafts = drafts.list.where((d) {
              // Always exclude published
              if (d.status == JobStatus.published) return false;

              if (showCompleted) {
                // If showing completed, ONLY show completed
                return d.status == JobStatus.completed;
              } else {
                // If NOT showing completed (regular drafts), exclude completed
                return d.status != JobStatus.completed;
              }
            }).toList();

            final hasMore = drafts.hasMore;
            // Only show loader if we are in regular draft mode (not completed mode)
            // or if needed. For now simpler to just treat filtering client side.
            // Note: Pagination logic fetches all drafts, so this is fine.
            final itemCount = activeDrafts.length + (hasMore && !showCompleted ? 1 : 0);

            if (activeDrafts.isEmpty && !hasMore) {
              final theme = Theme.of(context);
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.friend, horizontal: 0),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.neighbor),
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
                    child: Center(
                      child: Text(
                        showCompleted
                            ? "Belum ada komik selesai"
                            : "Tidak ada draft dalam proses saat ini",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              );
            }

            return SliverList.separated(
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index == activeDrafts.length) {
                  if (drafts.nextPageError != null) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.friend,
                        horizontal: AppSpacing.padding,
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Text(t.errorGeneral, textAlign: TextAlign.center),
                            TextButton(
                              onPressed: () {
                                ref.read(provider.notifier).retryLoadNextPage();
                              },
                              child: Text(t.commonRetry),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Trigger load next page
                  Future(() => ref.read(provider.notifier).loadNextPage());

                  return const AppShimmer(child: SingleComicDraftSkeleton());
                }

                final draft = activeDrafts[index];

                return SingleComicDraft(
                  onPressed: () => _onDraftItemClicked(context, ref, draft),
                  draft: draft,
                  onDelete: draft.comicId != null
                      ? () => _handleDelete(context, ref, draft.comicId!)
                      : null,
                  onDetail: draft.comicId != null
                      ? () => _handleDetail(context, ref, draft.comicId!)
                      : null,
                );
              },
              separatorBuilder: _buildSeparator,
            );
          },
          error: (e, st) => SliverToBoxAdapter(
            child: TextButton(onPressed: () => refresh(ref), child: Text(t.errorGeneral)),
          ),
          loading: _buildDraftSliverListSkeleton,
          skipLoadingOnRefresh: false,
        );
      },
    );
  }

  SliverList _buildDraftSliverListSkeleton() => SliverList.separated(
    itemCount: 8,
    itemBuilder: (context, index) => const AppShimmer(child: SingleComicDraftSkeleton()),
    separatorBuilder: _buildSeparator,
  );

  Widget? _buildSeparator(BuildContext context, int index) =>
      const SizedBox(height: AppSpacing.friend * .75);
}
