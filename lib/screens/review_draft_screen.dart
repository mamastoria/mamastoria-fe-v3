import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/core/extensions/router_context_extension.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/dialog_utils.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/providers/comics/comic_export_provider.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/providers/comics/review_comic_draft_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';
import 'package:mama_story_flutter/repositories/draft_repository.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/widgets/molecules/credit_usage_modal.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';

import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ReviewDraftScreen extends ConsumerStatefulWidget {
  const ReviewDraftScreen({super.key, required this.comicId});

  final int comicId;

  @override
  ConsumerState<ReviewDraftScreen> createState() => _ReviewDraftScreenState();
}

class _ReviewDraftScreenState extends ConsumerState<ReviewDraftScreen> {
  final _isScrolledNotifer = ValueNotifier(false);
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_scrollListener)
      ..dispose();

    _isScrolledNotifer.dispose();

    super.dispose();
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;

    const height = kToolbarHeight;

    if (_scrollController.offset > height && !_isScrolledNotifer.value) {
      _isScrolledNotifer.value = true;
    } else if (_scrollController.offset <= height && _isScrolledNotifer.value) {
      _isScrolledNotifer.value = false;
    }
  }

  void _handleBack() {
    // Invalidate comic drafts provider to refresh data when returning to list
    ref.invalidate(comicDraftsProvider);
    context.safePop();
  }

  Future _navigateToPreview() async {
    final t = AppLocalizations.of(context)!;
    // Check credit first
    final authState = ref.read(authProvider);
    final currentCredit = authState.value?.user?.kredit ?? 0.0;
    final watchCost = CreditService.getCreditRequirement('watch');

    if (currentCredit < watchCost) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.commonInsufficientToken), backgroundColor: AppColors.secondary),
      );

      // Redirect to top-up page after showing message
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      const TopUpRoute().push(context);
      return;
    }

    DialogUtils.loading(context);

    try {
      // Deduct credit first
      final authNotifier = ref.read(authProvider.notifier);
      final profileRepo = ref.read(profileRepositoryProvider);
      await authNotifier.updateCredit(
        amount: watchCost,
        description: 'tonton video komik',
        repo: profileRepo,
      );

      await draftPanelsMutation.run(ref, (tsx) async {
        await tsx.get(comicExportProvider(widget.comicId).future);

        if (!mounted) return;
        PreviewAnimationRoute(comicId: widget.comicId).push(context);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.commonProcessFailed(e)), backgroundColor: AppColors.secondary),
        );
      }
    } finally {
      if (mounted) DialogUtils.close(context);
    }
  }

  Future<void> _togglePublish(bool newValue) async {
    final t = AppLocalizations.of(context)!;

    // Show loading spinner
    DialogUtils.loading(context);

    try {
      await draftPanelsMutation.run(ref, (tsx) async {
        await tsx.get(draftRepositoryProvider).updateStatus(widget.comicId, {
          'status': newValue,
          'is_private': false, // When publishing, set is_private to false
        });

        // Invalidate providers to refresh data
        ref.invalidate(comicDraftsProvider);
        ref.invalidate(comicsProvider(route: 'comics/my-published'));
        ref.invalidate(comicsProvider(route: 'comics/my-private'));
        ref.invalidate(draftPanelsProvider(widget.comicId));

        if (mounted) {
          // Hide loading spinner
          DialogUtils.close(context);

          // Redirect to My Comics page (CreateComicRoute)
          const CreateComicRoute().go(context);
        }
      });
    } catch (e) {
      if (mounted) {
        DialogUtils.close(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.statusChangeFailed(e.toString())),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
    }
  }

  Future<void> _saveAsPrivate() async {
    final t = AppLocalizations.of(context)!;

    // Show loading spinner
    DialogUtils.loading(context);

    try {
      await draftPanelsMutation.run(ref, (tsx) async {
        // Save as private but keep published status so it appears in
        // "my-published" source and can be split into Private Comics card.
        await tsx.get(draftRepositoryProvider).updateStatus(widget.comicId, {
          'status': true,
          'is_private': true,
        });

        // Invalidate providers to refresh data
        ref.invalidate(comicDraftsProvider);
        ref.invalidate(comicsProvider(route: 'comics/my-published'));
        ref.invalidate(comicsProvider(route: 'comics/my-private'));
        ref.invalidate(draftPanelsProvider(widget.comicId));

        if (mounted) {
          // Hide loading spinner
          DialogUtils.close(context);

          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Comic saved as private'), backgroundColor: Colors.green),
          );

          // Redirect to My Comics page (private list)
          const CreateComicRoute().go(context);
        }
      });
    } catch (e) {
      if (mounted) {
        DialogUtils.close(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save as private: ${e.toString()}'),
            backgroundColor: AppColors.secondary,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = ColorScheme.of(context);
    final t = AppLocalizations.of(context)!;

    final asyncPanels = ref.watch(draftPanelsProvider(widget.comicId));

    // Check if preview video URL exists to determine if video icon should be shown
    final previewVideoUrl = asyncPanels.value?.previewVideoUrl;
    final hasPreviewVideo =
        previewVideoUrl != null &&
        previewVideoUrl.isNotEmpty &&
        previewVideoUrl.startsWith('https');

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            elevation: 0,
            leading: IconButton(
              style: theme.filledButtonStyles.light,
              onPressed: _handleBack,
              icon: const PhosphorIcon(PhosphorIconsBold.caretLeft),
            ),
            backgroundColor: Colors.transparent,
            title: Text(
              asyncPanels.value?.title ?? t.commonUntitled,
              style: TextStyle(color: cs.surface),
            ),
            actions: [
              if (hasPreviewVideo) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton(
                    onPressed: _navigateToPreview,
                    style: theme.filledButtonStyles.light.copyWith(
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.watchButtonLabel),
                        const Icon(PhosphorIconsFill.coin, size: 16),
                        const Text(" 1"),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    // Open credit usage modal without commission (own comic)
                    CreditUsageModal.show(
                      context,
                      comicId: widget.comicId,
                      pdfUrl: asyncPanels.value?.pdfUrl,
                      authorId: null, // null = no commission for own comic
                    );
                  },
                  style: theme.filledButtonStyles.light,
                  icon: const Icon(PhosphorIconsRegular.squaresFour),
                ),
              ],
            ],
            flexibleSpace: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: ValueListenableBuilder(
                  valueListenable: _isScrolledNotifer,
                  builder: (context, isScrolled, child) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      color: isScrolled ? Colors.black38 : cs.onSurfaceVariant,
                    );
                  },
                ),
              ),
            ),
          ),

          asyncPanels.maybeWhen(
            data: (value) {
              final isVideoProcessing = value.status == JobStatus.processing && !hasPreviewVideo;

              // If video is processing, only show the processing message, not panels
              if (isVideoProcessing) {
                return SliverList.separated(
                  itemCount: 1,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.padding,
                        AppSpacing.neighbor,
                        AppSpacing.padding,
                        AppSpacing.neighbor,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primary10,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary, width: 1),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                t.videoProcessingMessage,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.neutral70,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) => const SizedBox(height: 4),
                );
              }

              // Video is not processing, show panels normally
              return SliverList.separated(
                itemCount: value.panels?.length ?? 0,
                itemBuilder: (context, index) {
                  final panel = value.panels?[index];

                  if (panel == null) return null;

                  // Safety check: if panels have no images, user shouldn't be here (unless system error)
                  // This shouldn't happen for completed comics, but keep as safety net
                  if (panel.imageUrl == null || panel.imageUrl!.isEmpty) {
                    if (index == 0) {
                      // Only show this for the first item to avoid dupes
                      return Container(
                        height: 300,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(t.imageNotGenerated),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () =>
                                  EditDraftTextRoute(comicId: widget.comicId).go(context),
                              child: Text(t.backToEditDraft),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }

                  final imageWidget = Container(
                    constraints: const BoxConstraints(minHeight: 400),
                    width: double.infinity,
                    color: AppColors.shimmerBase,
                    child: LoadingImageNetwork(
                      panel.imageUrl,
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                    ),
                  );

                  return imageWidget;
                },
                separatorBuilder: (context, index) => const SizedBox(height: 4),
              );
            },
            loading: () => SliverList.separated(
              itemCount: 4,
              itemBuilder: (context, index) =>
                  const AppShimmer(child: Skeleton(height: 200, width: double.infinity, radius: 0)),
              separatorBuilder: (context, index) => const SizedBox(height: 4),
            ),
            orElse: () => const SliverToBoxAdapter(child: SizedBox(height: 1)),
          ),
        ],
      ),
      floatingActionButton: asyncPanels.whenOrNull(
        data: (value) {
          final hasPublisher = value.statusPublish ?? false;
          return Consumer(
            builder: (context, ref, _) {
              final MutationState(:isPending) = ref.watch(draftPanelsMutation);

              return Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Private Button
                    ElevatedButton.icon(
                      onPressed: isPending ? null : () => _saveAsPrivate(),
                      icon: const Icon(Icons.lock_outline, size: 18),
                      label: Text(
                        'Private',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasPublisher ? Colors.grey[300] : AppColors.primary,
                        foregroundColor: hasPublisher ? Colors.black54 : Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Publish Button
                    ElevatedButton.icon(
                      onPressed: isPending ? null : () => _togglePublish(true),
                      icon: const Icon(Icons.public, size: 18),
                      label: Text(
                        t.actionPublish,
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasPublisher ? AppColors.primary : Colors.grey[300],
                        foregroundColor: hasPublisher ? Colors.white : Colors.black54,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
