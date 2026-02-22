import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/dialog_utils.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';

import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/providers/service/scroll_controller_provider.dart';
import 'package:mama_story_flutter/repositories/draft_repository.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_progress_card.dart';
import 'package:mama_story_flutter/widgets/molecules/profile_header.dart';
import 'package:mama_story_flutter/widgets/molecules/status_accordion_section.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class CreateComicScreen extends StatelessWidget {
  const CreateComicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;

    return Consumer(
      builder: (context, ref, child) {
        final scrollController = ref.watch(scrollControllerProvider("1"));
        final asyncDrafts = ref.watch(comicDraftsProvider);
        // final asyncVideos = ref.watch(processingVideoDraftsProvider);
        // Mocking asyncVideos to avoid 405 error from video-queue/status API
        final asyncVideos = const AsyncValue<List<ComicDraftCompact>>.data([]);
        final authState = ref.watch(authProvider);
        final userId = authState.value?.user?.idUsers;
        final asyncPublished = userId != null
            ? ref.watch(comicsProvider(route: 'comics/my-published'))
            : const AsyncValue.data(InfiniteQueryState<Comic>(list: [], previousPagination: null));
        final asyncPrivate = userId != null
            ? ref.watch(comicsProvider(route: 'comics/my-private'))
            : const AsyncValue.data(InfiniteQueryState<Comic>(list: [], previousPagination: null));

        final drafts = asyncDrafts.value?.list ?? <ComicDraftCompact>[];

        // 1. Video Progress (video_started_at != null)
        final videosInProgress = <ComicDraftCompact>[];
        // Add from extra video provider first
        final extraVideos = asyncVideos.value ?? <ComicDraftCompact>[];
        videosInProgress.addAll(extraVideos);
        // Add from main drafts if not already present
        for (final draft in drafts) {
          if (draft.videoStartedAt != null &&
              !videosInProgress.any((v) => v.comicId == draft.comicId)) {
            videosInProgress.add(draft);
          }
        }
        final videoIds = videosInProgress.map((v) => v.comicId).toSet();

        // 2. Image Progress (RENDERING or FAILED with clipping)
        final imagesInProgress = drafts.where((draft) {
          if (videoIds.contains(draft.comicId)) return false;
          if (draft.status == JobStatus.published) return false;

          final s = draft.draftJobStatus ?? draft.status;
          final isRendering = s == JobStatus.rendering || s == JobStatus.queued;
          final isFailedWithClipping = s == JobStatus.failed && draft.clippingStartedAt != null;

          return isRendering || isFailedWithClipping;
        }).toList();
        final imageIds = imagesInProgress.map((i) => i.comicId).toSet();

        // 3. Draft Progress (SCRIPT_READY or FAILED without clipping)
        final draftsInProgress = drafts.where((draft) {
          if (videoIds.contains(draft.comicId)) return false;
          if (imageIds.contains(draft.comicId)) return false;
          if (draft.status == JobStatus.published) return false;

          final s = draft.draftJobStatus ?? draft.status;
          // Drafts are anything before rendering or explicit script ready/failed state
          final isInitial =
              s == JobStatus.scriptReady ||
              s == JobStatus.generatingScript ||
              s == JobStatus.processingIdea ||
              s == JobStatus.pending ||
              s == JobStatus.processing ||
              s == JobStatus.idle ||
              s == JobStatus.storyGenerated;

          final isFailedNoClipping = s == JobStatus.failed && draft.clippingStartedAt == null;

          return isInitial || isFailedNoClipping;
        }).toList();

        final publishedRaw = asyncPublished.value?.list ?? <Comic>[];
        final privateRaw = asyncPrivate.value?.list ?? <Comic>[];

        // Defensive split:
        // 1) Keep published card clean - filter out ANY private comics
        // 2) Fallback private card from my-published when my-private endpoint is not ready
        // 3) Double safety: ensure privacy filter works even if backend returns mixed data
        final publicComics = publishedRaw.where((comic) => !(comic.isPrivate ?? false)).toList();

        final privateFromPublished = publishedRaw
            .where((comic) => comic.isPrivate ?? false)
            .toList();

        // Combine private comics from both sources, using id as key if available
        final privateMap = <String, Comic>{};
        for (final comic in privateRaw) {
          // Use id if available, otherwise use comicId or a unique key
          final key =
              comic.id?.toString() ??
              comic.comicId?.toString() ??
              '${comic.title}_${comic.createdAt}';
          // Only add if privacy is true (safety check)
          if (comic.isPrivate ?? false) {
            privateMap[key] = comic;
          }
        }
        for (final comic in privateFromPublished) {
          final key =
              comic.id?.toString() ??
              comic.comicId?.toString() ??
              '${comic.title}_${comic.createdAt}';
          // Only add if privacy is true (safety check)
          if (comic.isPrivate ?? false) {
            privateMap.putIfAbsent(key, () => comic);
          }
        }
        final privateComics = privateMap.values.toList();

        final isDraftLoading = asyncDrafts.isLoading || asyncDrafts.isRefreshing;
        final isVideoLoading = asyncVideos.isLoading || asyncVideos.isRefreshing;
        final isPublishedLoading =
            userId != null && (asyncPublished.isLoading || asyncPublished.isRefreshing);
        // Fallback: if we have private data from published, don't show loading
        final isPrivateLoading =
            userId != null &&
            (asyncPrivate.isLoading || asyncPrivate.isRefreshing) &&
            privateComics.isEmpty;

        final draftError = asyncDrafts.hasError ? t.draftLoadError : null;
        final videoError = asyncVideos.hasError ? t.videoLoadError : null;
        final publishedError = asyncPublished.hasError ? t.publishedLoadError : null;
        final privateError = asyncPrivate.hasError && privateComics.isEmpty
            ? t.publishedLoadError
            : null;
        return Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/n_bg_clean.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            top: false,
            child: RefreshIndicator(
              onRefresh: () => CreateComicScreen.refreshAll(ref),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                controller: scrollController,
                slivers: [
                  const SliverToBoxAdapter(
                    child: SafeArea(
                      left: false,
                      bottom: false,
                      right: false,
                      child: SizedBox(height: AppSpacing.padding),
                    ),
                  ),

                  const SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                    sliver: SliverToBoxAdapter(child: ProfileHeader()),
                  ),

                  _buildSpacing(),

                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    sliver: SliverToBoxAdapter(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            final authState = ref.read(authProvider);
                            final currentCredit = authState.value?.user?.kredit ?? 0.0;

                            final cost = CreditService.getCreditRequirement('create_comic');
                            if (currentCredit < cost) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    t.insufficientCoinMessage(CreditService.formatCredit(cost)),
                                  ),
                                ),
                              );

                              // Redirect to top-up page after showing message
                              await Future.delayed(const Duration(milliseconds: 500));
                              if (context.mounted) {
                                const TopUpRoute().push(context);
                              }
                              return;
                            }

                            if (context.mounted) {
                              await const GenerateComicRoute().push(context);
                              if (context.mounted) {
                                CreateComicScreen.refreshAll(ref);
                                // Refresh profile as credit was used
                                ref.invalidate(profileProvider);
                              }
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.primary.withOpacity(0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Stack(
                                children: [
                                  // Background decoration
                                  Positioned(
                                    right: -20,
                                    top: -20,
                                    child: Icon(
                                      PhosphorIconsBold.magicWand,
                                      size: 140,
                                      color: Colors.white.withOpacity(0.15),
                                    ),
                                  ),
                                  Positioned(
                                    left: -30,
                                    bottom: -30,
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white.withOpacity(0.1),
                                      ),
                                    ),
                                  ),

                                  // Content
                                  Container(
                                    constraints: const BoxConstraints(maxHeight: 130),
                                    padding: const EdgeInsets.all(AppSpacing.neighbor),
                                    width: double.infinity,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                t.buttonNewComic,
                                                style: theme.textTheme.headlineSmall?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                  fontFamily: "Quicksand",
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                t.buttonNewComicDesc,
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  color: Colors.white.withOpacity(0.9),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            PhosphorIconsBold.plus,
                                            color: Colors.grey,
                                            size: 24,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  _buildSpacing(),

                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        spacing: AppSpacing.friend,
                        children: [
                          StatusAccordionSection(
                            title: t.sectionDraftProcessing,
                            icon: PhosphorIconsBold.notePencil,
                            accentColor: _draftAccent,
                            count: draftsInProgress.length, // Filtered - use local length
                            items: draftsInProgress
                                .map(
                                  (draft) => _toDraftProgress(
                                    context,
                                    draft,
                                    onTap: () => _handleDraftTap(context, ref, draft),
                                    onDelete: () => _handleDeleteDraft(context, ref, draft.comicId),
                                  ),
                                )
                                .toList(),
                            emptyText: t.draftEmpty,
                            isLoading: isDraftLoading,
                            errorText: draftError,
                            onRefresh: () => _refreshDrafts(ref),
                            hasMore: asyncDrafts.value?.hasMore ?? false,
                            isLoadingMore: asyncDrafts.value?.isFetchingNextPage ?? false,
                            onLoadMore: () => ref.read(comicDraftsProvider.notifier).loadNextPage(),
                          ),

                          StatusAccordionSection(
                            title: t.sectionImageProcessing,
                            icon: PhosphorIconsBold.paintBrushBroad,
                            accentColor: _imageAccent,
                            count: imagesInProgress.length, // Filtered - use local length
                            items: imagesInProgress
                                .map(
                                  (draft) => _toImageProgress(
                                    context,
                                    draft,
                                    onTap: () => _handleDraftTap(context, ref, draft),
                                    onDelete: () => _handleDeleteDraft(context, ref, draft.comicId),
                                  ),
                                )
                                .toList(),
                            emptyText: t.imageEmpty,
                            isLoading: isDraftLoading,
                            errorText: draftError,
                            onRefresh: () => _refreshDrafts(ref),
                            hasMore: asyncDrafts.value?.hasMore ?? false,
                            isLoadingMore: asyncDrafts.value?.isFetchingNextPage ?? false,
                            onLoadMore: () => ref.read(comicDraftsProvider.notifier).loadNextPage(),
                          ),

                          StatusAccordionSection(
                            title: t.sectionVideoProcessing,
                            icon: PhosphorIconsBold.videoCamera,
                            accentColor: _videoAccent,
                            count: videosInProgress.length, // Filtered - use local length
                            items: videosInProgress
                                .map(
                                  (draft) => _toVideoProgress(
                                    context,
                                    draft,
                                    onTap: () => _handleVideoTap(context, draft),
                                    onDelete: () => _handleDeleteDraft(context, ref, draft.comicId),
                                  ),
                                )
                                .toList(),
                            emptyText: t.videoEmpty,
                            isLoading: isVideoLoading,
                            errorText: videoError,
                            onRefresh: () => _refreshVideos(ref),
                            hasMore: asyncDrafts.value?.hasMore ?? false,
                            isLoadingMore: asyncDrafts.value?.isFetchingNextPage ?? false,
                            onLoadMore: () => ref.read(comicDraftsProvider.notifier).loadNextPage(),
                          ),

                          StatusAccordionSection(
                            title: t.sectionPublishedComics,
                            icon: PhosphorIconsBold.sparkle,
                            accentColor: _publishAccent,
                            count: asyncPublished.value?.total ?? publicComics.length,
                            items: publicComics
                                .map(
                                  (comic) => _toPublishedProgress(
                                    context,
                                    comic,
                                    onTap: () => _handlePublishedTap(context, ref, comic),
                                    onDelete: () => _handleDeletePublished(context, ref, comic.id),
                                    onPrivacyToggle: () => _handleTogglePrivacy(
                                      context,
                                      ref,
                                      comic.id,
                                      comic.isPrivate ?? false,
                                    ),
                                  ),
                                )
                                .toList(),
                            emptyText: t.publishedEmpty,
                            isLoading: isPublishedLoading,
                            errorText: publishedError,
                            onRefresh: () => _refreshPublished(ref),
                            loadMoreLabel: t.commonLoadMore,
                            hasMore: asyncPublished.value?.hasMore ?? false,
                            isLoadingMore: asyncPublished.value?.isFetchingNextPage ?? false,
                            onLoadMore: () => ref
                                .read(comicsProvider(route: 'comics/my-published').notifier)
                                .loadNextPage(),
                          ),

                          StatusAccordionSection(
                            title: t.sectionPrivateComics,
                            icon: PhosphorIconsBold.lock,
                            accentColor: const Color(0xFF7048E8),
                            count: asyncPrivate.value?.total ?? privateComics.length,
                            items: privateComics
                                .map(
                                  (comic) => _toPublishedProgress(
                                    context,
                                    comic,
                                    onTap: () => _handlePublishedTap(context, ref, comic),
                                    onDelete: () => _handleDeletePublished(context, ref, comic.id),
                                    onPrivacyToggle: () => _handleTogglePrivacy(
                                      context,
                                      ref,
                                      comic.id,
                                      comic.isPrivate ?? false,
                                    ),
                                  ),
                                )
                                .toList(),
                            emptyText: t.privateComicsEmpty,
                            isLoading: isPrivateLoading,
                            errorText: privateError,
                            onRefresh: () => _refreshPrivate(ref),
                            loadMoreLabel: t.commonLoadMore,
                            hasMore: asyncPrivate.value?.hasMore ?? false,
                            isLoadingMore: asyncPrivate.value?.isFetchingNextPage ?? false,
                            onLoadMore: () => ref
                                .read(comicsProvider(route: 'comics/my-private').notifier)
                                .loadNextPage(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.friend)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpacing() => const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.friend));

  static const Color _draftAccent = Color(0xFF4DA6FF);
  static const Color _imageAccent = Color(0xFF6C5CE7);
  static const Color _videoAccent = Color(0xFFFF922B);
  static const Color _publishAccent = Color(0xFF0CA678);

  static Future<void> _refreshDrafts(WidgetRef ref) => ref.refresh(comicDraftsProvider.future);

  static Future<void> _refreshVideos(WidgetRef ref) => Future.value();
  // ref.refresh(processingVideoDraftsProvider.future);

  static Future<void> _refreshPublished(WidgetRef ref) async {
    final userId = ref.read(authProvider).value?.user?.idUsers;
    if (userId == null) return;
    // Fix: Match the provider used in build
    await ref.refresh(comicsProvider(route: 'comics/my-published').future);
  }

  static Future<void> _refreshPrivate(WidgetRef ref) async {
    final userId = ref.read(authProvider).value?.user?.idUsers;
    if (userId == null) return;
    await ref.refresh(comicsProvider(route: 'comics/my-private').future);
  }

  static Future<void> refreshAll(WidgetRef ref) async {
    await Future.wait([
      _refreshDrafts(ref),
      _refreshVideos(ref),
      _refreshPublished(ref),
      _refreshPrivate(ref),
    ]);
  }

  ComicProgress _toDraftProgress(
    BuildContext context,
    ComicDraftCompact draft, {
    required VoidCallback onTap,
    required VoidCallback onDelete,
  }) {
    final t = AppLocalizations.of(context)!;
    final stage = _stageForDraft(context, draft.status);
    final subtitle = draft.pageCount != null
        ? t.statusPagesCount(draft.pageCount.toString())
        : t.statusComposingPanelLabel;
    return ComicProgress(
      id: draft.comicId,
      title: draft.title ?? t.commonUntitled,
      statusLabel: stage.label,
      subtitle: stage.subtitle ?? subtitle,
      progress: stage.progress,
      coverUrl: draft.coverUrl,
      onTap: onTap,
      onDelete: onDelete,
    );
  }

  ComicProgress _toImageProgress(
    BuildContext context,
    ComicDraftCompact draft, {
    required VoidCallback onTap,
    required VoidCallback onDelete,
  }) {
    final t = AppLocalizations.of(context)!;
    final stage = _stageForImage(context, draft.status);
    final hasPages = draft.pageCount != null && draft.pageCount! > 0;
    final subtitle = hasPages
        ? t.statusPagesCountCheck(draft.pageCount.toString())
        : t.statusRenderingLabel;
    return ComicProgress(
      id: draft.comicId,
      title: draft.title ?? t.commonUntitled,
      statusLabel: stage.label,
      subtitle: stage.subtitle,
      progress: stage.progress,
      coverUrl: draft.coverUrl,
      onTap: onTap,
      onDelete: onDelete,
    );
  }

  ComicProgress _toVideoProgress(
    BuildContext context,
    ComicDraftCompact draft, {
    required VoidCallback onTap,
    required VoidCallback onDelete,
  }) {
    final t = AppLocalizations.of(context)!;
    final stage = _stageForVideo(context, draft.status);
    return ComicProgress(
      id: draft.comicId,
      title: draft.title ?? t.commonUntitled,
      statusLabel: stage.label,
      subtitle: stage.subtitle,
      progress: stage.progress,
      coverUrl: draft.coverUrl,
      onTap: onTap,
    );
  }

  ComicProgress _toPublishedProgress(
    BuildContext context,
    Comic comic, {
    required VoidCallback onTap,
    VoidCallback? onDelete,
    VoidCallback? onPrivacyToggle,
  }) {
    final t = AppLocalizations.of(context)!;
    return ComicProgress(
      id: comic.id,
      title: comic.title ?? t.commonUntitled,
      statusLabel: t.statusComicReleased,
      subtitle: comic.publisher ?? t.statusReadyToRead,
      progress: 1,
      coverUrl: comic.coverUrl,
      totalViews: comic.totalViews,
      totalLikes: comic.totalLikes,
      showProgress: false,
      onTap: onTap,
      onDelete: onDelete,
      onPrivacyToggle: onPrivacyToggle,
      isPrivate: comic.isPrivate ?? false,
    );
  }

  Future<void> _handleDeletePublished(BuildContext context, WidgetRef ref, int? comicId) async {
    final t = AppLocalizations.of(context)!;
    if (comicId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.dialogDeleteDraftTitle),
        content: Text(t.dialogDeleteDraftContent),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(t.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      DialogUtils.loading(context);
      try {
        await ref.read(comicRepositoryProvider).deleteComic(comicId);
        if (context.mounted) {
          DialogUtils.close(context); // Close loading
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.draftDeleteSuccess)));
          CreateComicScreen.refreshAll(ref);
        }
      } catch (e) {
        if (context.mounted) {
          DialogUtils.close(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.draftDeleteError(e)), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _handleTogglePrivacy(
    BuildContext context,
    WidgetRef ref,
    int? comicId,
    bool currentlyPrivate,
  ) async {
    final t = AppLocalizations.of(context)!;
    if (comicId == null) return;

    DialogUtils.loading(context);
    try {
      await ref.read(comicRepositoryProvider).togglePrivate(comicId, !currentlyPrivate);
      if (context.mounted) {
        DialogUtils.close(context);
        // Invalidate both providers to refresh the lists
        ref.invalidate(comicsProvider(route: 'comics/my-published'));
        ref.invalidate(comicsProvider(route: 'comics/my-private'));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(!currentlyPrivate ? t.comicPrivated : t.comicPublished)),
        );
        CreateComicScreen.refreshAll(ref);
      }
    } catch (e) {
      if (context.mounted) {
        DialogUtils.close(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.draftDeleteError(e)), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _handleDeleteDraft(BuildContext context, WidgetRef ref, int? comicId) async {
    final t = AppLocalizations.of(context)!;
    if (comicId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.dialogDeleteDraftTitle),
        content: Text(t.dialogDeleteDraftContent),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(t.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      DialogUtils.loading(context);
      try {
        await ref.read(comicRepositoryProvider).deleteDraft(comicId);
        if (context.mounted) {
          DialogUtils.close(context); // Close loading
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.draftDeleteSuccess)));
          CreateComicScreen.refreshAll(ref);
        }
      } catch (e) {
        if (context.mounted) {
          DialogUtils.close(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.draftDeleteError(e)), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _handleDraftTap(BuildContext context, WidgetRef ref, ComicDraftCompact draft) async {
    final t = AppLocalizations.of(context)!;
    if (draft.comicId == null) return;

    DialogUtils.loading(context);

    try {
      final repo = ref.read(draftRepositoryProvider);
      final response = await repo.panels(draft.comicId!, cancelToken: CancelToken());
      final data = response.data;

      if (!context.mounted) return;
      DialogUtils.close(context);

      JobStatus status = data?.status ?? draft.status ?? JobStatus.processing;
      final panels = data?.panels ?? [];
      if (panels.isNotEmpty) {
        final hasImages = panels.any((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty);
        if (hasImages) {
          status = JobStatus.completed;
        }
      }

      switch (status) {
        case JobStatus.idle:
          IdleDraftRoute(comicId: draft.comicId!).push(context);
          break;
        case JobStatus.pending:
        case JobStatus.processing:
        case JobStatus.queued:
        case JobStatus.rendering:
        case JobStatus.generatingScript:
          ProcessingDraftRoute(comicId: draft.comicId!).push(context);
          break;
        case JobStatus.scriptReady:
          EditDraftTextRoute(comicId: draft.comicId!).push(context);
          break;
        case JobStatus.completed:
        case JobStatus.published:
          ReviewDraftRoute(comicId: draft.comicId!).push(context);
          break;
        default:
          ProcessingDraftRoute(comicId: draft.comicId!).push(context);
          break;
      }
    } catch (e) {
      if (context.mounted) {
        DialogUtils.close(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.comicStatusLoadError(e))));
      }
    }
  }

  void _handleVideoTap(BuildContext context, ComicDraftCompact draft) {
    if (draft.comicId == null) return;
    ReviewDraftRoute(comicId: draft.comicId!).push(context);
  }

  void _handlePublishedTap(BuildContext context, WidgetRef ref, Comic comic) {
    if (comic.id == null) return;
    ComicDetailRoute(comicId: comic.id!).push(context);
  }

  Future<void> _handleDeletePublishedComic(BuildContext context, WidgetRef ref, int comicId) async {
    final t = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.dialogDeleteDraftTitle),
        content: Text(t.commonDeleteConfirmContent),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.commonCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(t.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      DialogUtils.loading(context);
      try {
        await ref.read(comicRepositoryProvider).deleteDraft(comicId);
        if (context.mounted) {
          DialogUtils.close(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.draftDeleteSuccess)));
          CreateComicScreen.refreshAll(ref);
        }
      } catch (e) {
        if (context.mounted) {
          DialogUtils.close(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.draftDeleteError(e)), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  _StatusStage _stageForDraft(BuildContext context, JobStatus? status) {
    final t = AppLocalizations.of(context)!;
    switch (status) {
      case JobStatus.generatingScript:
      case JobStatus.processingIdea:
        return _StatusStage(
          label: t.statusPreparingScriptLabel,
          subtitle: t.statusPreparingScriptSubtitle,
          progress: 0.3,
        );
      case JobStatus.pending:
        return _StatusStage(
          label: t.statusWaitingQueueLabel,
          subtitle: t.statusWaitingQueueSubtitle,
          progress: 0.2,
        );
      case JobStatus.scriptReady:
        return _StatusStage(
          label: t.statusScriptReadyLabel,
          subtitle: t.statusScriptReadySubtitle,
          progress: 0.5,
        );
      case JobStatus.processing:
      case JobStatus.storyGenerated:
        return _StatusStage(
          label: t.statusComposingPanelLabel,
          subtitle: t.statusComposingPanelSubtitle,
          progress: 0.65,
        );
      case JobStatus.failed:
      case JobStatus.scriptFailed:
      case JobStatus.partiallyFailed:
        return _StatusStage(
          label: t.statusProcessFailedLabel,
          subtitle: t.statusProcessFailedSubtitle,
          progress: 0.0,
        );
      default:
        return _StatusStage(
          label: t.statusDraftProcessingLabel,
          subtitle: t.statusDraftProcessingSubtitle,
          progress: 0.4,
        );
    }
  }

  _StatusStage _stageForImage(BuildContext context, JobStatus? status) {
    final t = AppLocalizations.of(context)!;
    switch (status) {
      case JobStatus.rendering:
      case JobStatus.queued:
        return _StatusStage(
          label: t.statusIllustrationLabel,
          subtitle: t.statusIllustrationSubtitle,
          progress: 0.75,
        );
      default:
        return _StatusStage(
          label: t.statusRenderingLabel,
          subtitle: t.statusRenderingSubtitle,
          progress: 0.7,
        );
    }
  }

  _StatusStage _stageForVideo(BuildContext context, JobStatus? status) {
    final t = AppLocalizations.of(context)!;
    switch (status) {
      case JobStatus.pending:
        return _StatusStage(
          label: t.statusWaitingVideoLabel,
          subtitle: t.statusWaitingVideoSubtitle,
          progress: 0.2,
        );
      case JobStatus.processing:
      case JobStatus.queued:
        return _StatusStage(
          label: t.statusVideoEditingLabel,
          subtitle: t.statusVideoEditingSubtitle,
          progress: 0.5,
        );
      case JobStatus.rendering:
        return _StatusStage(
          label: t.statusVideoEditingLabel,
          subtitle: t.statusVideoEditingSubtitle,
          progress: 0.8,
        );
      case JobStatus.completed:
        return _StatusStage(
          label: t.statusVideoEditingLabel,
          subtitle: t.statusVideoEditingSubtitle,
          progress: 1.0,
        );
      default:
        return _StatusStage(
          label: t.statusVideoEditingLabel,
          subtitle: t.statusVideoEditingSubtitle,
          progress: 0.65,
        );
    }
  }
}

class _StatusStage {
  const _StatusStage({required this.label, required this.subtitle, required this.progress});

  final String label;
  final String subtitle;
  final double progress;
}
