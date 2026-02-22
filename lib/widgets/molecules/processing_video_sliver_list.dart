import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/comics/processing_video_provider.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/single_comic_draft.dart';
import 'package:mama_story_flutter/widgets/atoms/single_comic_draft_skeleton.dart';

class ProcessingVideoSliverList extends StatelessWidget {
  const ProcessingVideoSliverList({super.key});

  static final provider = processingVideoDraftsProvider;
  static Future<void> refresh(WidgetRef ref) async => ref.refresh(provider.future);

  Future<void> _handleDelete(BuildContext context, WidgetRef ref, int id) async {
    try {
      await ref.read(comicRepositoryProvider).deleteDraft(id);
      if (context.mounted) {
        refresh(ref);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to delete draft: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Consumer(
      builder: (context, ref, child) {
        final asyncProcessing = ref.watch(provider);

        return asyncProcessing.when(
          data: (drafts) {
            if (drafts.isEmpty) {
              final theme = Theme.of(context);
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.friend),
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
                    child: const Center(
                      child: Text(
                        "Tidak ada video dalam proses saat ini",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              );
            }

            return SliverList.separated(
              itemCount: drafts.length,
              itemBuilder: (context, index) {
                final draft = drafts[index];
                final comicId = draft.comicId;
                if (comicId == null) {
                  return const SizedBox.shrink();
                }

                return SingleComicDraft(
                  draft: draft.copyWith(status: JobStatus.processing),
                  onPressed: () => ReviewDraftRoute(comicId: comicId).push(context),
                  onDelete: () => _handleDelete(context, ref, comicId),
                );
              },
              separatorBuilder: _buildSeparator,
            );
          },
          error: (e, st) => SliverToBoxAdapter(
            child: TextButton(onPressed: () => refresh(ref), child: Text(t.errorGeneral)),
          ),
          loading: _buildSkeleton,
          skipLoadingOnRefresh: false,
        );
      },
    );
  }

  SliverList _buildSkeleton() => SliverList.separated(
    itemCount: 4,
    itemBuilder: (context, index) => const AppShimmer(child: SingleComicDraftSkeleton()),
    separatorBuilder: _buildSeparator,
  );

  Widget? _buildSeparator(BuildContext context, int index) =>
      const SizedBox(height: AppSpacing.friend * .75);
}
