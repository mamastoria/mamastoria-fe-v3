import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/core/router/routes.dart';

import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:mama_story_flutter/providers/comics/comic_detail_provider.dart';
import 'package:mama_story_flutter/providers/comics/processing_video_provider.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/comics/generate_video_provider.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/repositories/commission_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';
import 'package:mama_story_flutter/widgets/molecules/credit_usage_modal.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/core/utils/text_normalizer.dart';
import 'package:mama_story_flutter/providers/follows/follow_provider.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ComicDetailHeaderCover extends ConsumerStatefulWidget {
  const ComicDetailHeaderCover({super.key, required this.comic});

  final ComicDetail comic;

  @override
  ConsumerState<ComicDetailHeaderCover> createState() => _ComicDetailHeaderCoverState();
}

class _ComicDetailHeaderCoverState extends ConsumerState<ComicDetailHeaderCover> {
  Timer? _pollingTimer;
  bool _isPolling = false;
  bool _isVideoRequesting = false;
  bool _hasTriggeredVideoGeneration = false;

  static const _height = 236.0;
  static const _width = 160.0;

  int _getComicId(BuildContext context) =>
      ComicDetailRoute.fromState(GoRouterState.of(context)).comicId;
  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startPolling(int comicId) {
    if (_pollingTimer != null) return;
    _isPolling = true;
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      ref.invalidate(comicDetailProvider(comicId));
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isPolling = false;
    // Jangan reset _hasTriggeredVideoGeneration agar tombol tetap disable
    // _hasTriggeredVideoGeneration = false;
  }

  Future<void> _doRead(BuildContext context, WidgetRef ref, {required String mode}) async {
    final comicId = _getComicId(context);
    final auth = ref.read(authProvider).value;
    final currentUser = auth?.user;
    final currentUserId = currentUser?.idUsers;
    final currentUserName = currentUser?.fullName ?? 'Seseorang';
    final readCost = CreditService.getCreditRequirement('read');

    final isCreator =
        currentUserId != null &&
        widget.comic.userId != null &&
        currentUserId == widget.comic.userId;
    // Check for video availability
    final videoUrl = widget.comic.previewVideoUrl;
    final hasVideo = videoUrl != null && videoUrl.isNotEmpty && videoUrl.startsWith('http');

    // Creator doesn't need to pay to read their own comics
    if (isCreator) {
      try {
        if (mode == 'watch' && hasVideo) {
          ComicWatchRoute(comicId: comicId).push(context);
        } else {
          ReadComicRoute(comicId: comicId).push(context);
        }
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal membuka: $e")));
      }
      return;
    }

    // Check credit (Only non-creators pay)
    final currentCredit = auth?.user?.kredit ?? 0.0;
    if (currentCredit < readCost) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Token tidak mencukupi, silakan Top Up.")));

      // Redirect to top-up page after showing message
      await Future.delayed(const Duration(milliseconds: 500));
      if (context.mounted) {
        const TopUpRoute().push(context);
      }
      return;
    }

    try {
      final authNotifier = ref.read(authProvider.notifier);
      final profileRepo = ref.read(profileRepositoryProvider);

      // 1. Deduct Credit
      await authNotifier.updateCredit(
        amount: readCost,
        description: '$mode komik (ID: $comicId)',
        repo: profileRepo,
      );

      Future<dynamic>? navigationFuture;

      // 2. Navigate immediately (Authorization successful)
      if (mode == 'watch' && hasVideo) {
        navigationFuture = ComicWatchRoute(comicId: comicId).push(context);
      } else {
        navigationFuture = ReadComicRoute(comicId: comicId).push(context);
      }

      // 3. Background Tasks (Commission & Tracking)
      // Task 1 & 3: Commission & Notif Logic
      // Only create commission/notif if user is NOT the creator
      if (widget.comic.userId != null && !isCreator) {
        try {
          final commissionAmount = CreditService.getAuthorCommission(readCost);
          final comicTitle = widget.comic.title ?? 'komik';
          await ref.read(commissionRepositoryProvider).create({
            "id_user": widget.comic.userId,
            "kredit": commissionAmount,
            "type": mode,
            "keterangan":
                "Komik mu: $comicTitle dibaca/ditonton. Yeay dapat ${CreditService.formatCredit(commissionAmount)} token",
            "created_at": DateTime.now().toIso8601String(),
          });

          // Create Notification for Commission
          await ref.read(notificationRepositoryProvider).create({
            "user_id": widget.comic.userId,
            "type": "commission",
            "title": "Komisi Masuk",
            "message":
                "Yeay! Kamu dapat ${CreditService.formatCredit(commissionAmount)} token karena komikmu $comicTitle dibaca/ditonton.",
          });

          // Milestone Notifications for Views
          final currentViews = widget.comic.totalViews ?? 0;
          final newViews = currentViews + 1;

          if (currentViews == 0) {
            await ref.read(notificationRepositoryProvider).create({
              "user_id": widget.comic.userId,
              "type": "info",
              "title": "Pecah telur, komik mu ada yang membaca",
              "message": "$currentUserName adalah pembaca komik ${widget.comic.title} pertama",
            });
          } else if (newViews % 10 == 0) {
            await ref.read(notificationRepositoryProvider).create({
              "user_id": widget.comic.userId,
              "type": "info",
              "title": "Prestasi, komik ${widget.comic.title} sudah dibaca $newViews orang",
              "message": "$currentUserName adalah pembaca komikmu ke $newViews",
            });
          }
        } catch (e) {}
      }

      // Track read for non-authors
      try {
        await ComicDetailNotifier.likeMutation.run(
          ref,
          (tsx) => tsx.get(comicRepositoryProvider).read(comicId),
        );
      } catch (e) {}

      // Wait for user to come back, then refresh to show updated views
      await navigationFuture;
      ref.invalidate(comicDetailProvider(comicId));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal memproses: $e")));
    }
  }

  Future<void> _requestVideo(BuildContext context, WidgetRef ref) async {
    if (_hasTriggeredVideoGeneration || _isVideoRequesting) return;

    setState(() {
      _isVideoRequesting = true;
    });

    final comicId = _getComicId(context);

    try {
      await ref.read(generateVideoControllerProvider.notifier).generate(comicId, context: context);

      if (context.mounted) {
        setState(() {
          _hasTriggeredVideoGeneration = true;
        });
        // Keep Komikmu "Video dalam Proses" in sync with detail button
        ref.invalidate(processingVideoDraftsProvider);

        _startPolling(comicId);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isVideoRequesting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    ref.listen(generateVideoControllerProvider, (prev, next) {
      final t = AppLocalizations.of(context)!;
      next.whenOrNull(
        loading: () {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(t.comicPreparingVideo)));
        },
        data: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t.comicVideoQueued), backgroundColor: Colors.green),
          );
        },
        error: (err, stack) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(t.comicVideoFailed), backgroundColor: Colors.red));
        },
      );
    });

    final videoState = ref.watch(generateVideoControllerProvider);
    final isVideoLoading = videoState.isLoading;

    final videoUrl = widget.comic.previewVideoUrl;
    final hasVideo = videoUrl != null && videoUrl.isNotEmpty && videoUrl.startsWith('http');
    if (hasVideo && _isPolling) {
      _stopPolling();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.neighbor,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LoadingImageNetwork(
            widget.comic.coverUrl!,
            constraints: const BoxConstraints(minHeight: _height, maxWidth: _width),
            width: _width,
            height: _height,
          ),
        ),

        Expanded(
          child: Column(
            spacing: AppSpacing.family - 2,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                TextNormalizer.titleCase(widget.comic.title ?? ''),
                style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.surface),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),

              const SizedBox(height: AppSpacing.family),

              Column(
                spacing: AppSpacing.family,
                children: [
                  Container(
                    constraints: const BoxConstraints(maxWidth: 200),
                    width: double.infinity,
                    height: ButtonSize.sm,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final MutationState(:isPending) = ref.watch(
                          ComicDetailNotifier.likeMutation,
                        );

                        return FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: hasVideo ? const Color(0xFF2F7D32) : Colors.white,
                            foregroundColor: hasVideo ? Colors.white : AppColors.neutral,
                            disabledBackgroundColor: Colors.grey[400],
                            disabledForegroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9999),
                            ),
                          ),
                          onPressed:
                              (!isPending && !isVideoLoading && !_hasTriggeredVideoGeneration && !_isVideoRequesting)
                              ? () {
                                  if (hasVideo) {
                                    _doRead(context, ref, mode: 'watch');
                                  } else {
                                    _requestVideo(context, ref);
                                  }
                                }
                              : null,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ButtonProgressIndicator(
                              loading: isPending || isVideoLoading || _isVideoRequesting,
                              size: FontSize.md,
                              color: hasVideo ? Colors.white : AppColors.neutral,
                              child: (isPending || isVideoLoading || _isVideoRequesting)
                                  ? Text(hasVideo ? t.comicPreparingVideo : t.comicPreparingVideo)
                                  : hasVideo
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text("${t.comicWatch} "),
                                        const Icon(PhosphorIconsFill.coin, size: 16),
                                        Text(
                                          " ${CreditService.formatCredit(CreditService.getCreditRequirement('read'))}",
                                        ),
                                      ],
                                    )
                                  : _hasTriggeredVideoGeneration 
                                      ? Text(t.commonProcessing)
                                      : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text("${t.comicCreateVideo} "),
                                        const Icon(PhosphorIconsFill.coin, size: 16),
                                          Text(
                                            " ${CreditService.formatCredit(CreditService.getCreditRequirement('create_video'))}",
                                          ),
                                      ],
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 200),
                    width: double.infinity,
                    height: ButtonSize.sm,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final MutationState(:isPending) = ref.watch(
                          ComicDetailNotifier.likeMutation,
                        );

                        return FilledButton(
                          style: theme.filledButtonStyles.primary.copyWith(
                            shape: WidgetStatePropertyAll(
                              RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                            ),
                          ),
                          onPressed: () {
                            if (!isPending) _doRead(context, ref, mode: 'read');
                          },
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ButtonProgressIndicator(
                              loading: isPending,
                              size: FontSize.md,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text("${t.comicRead} "),
                                  Icon(PhosphorIconsFill.coin, size: 16),
                                  Text(
                                    " ${CreditService.formatCredit(CreditService.getCreditRequirement('read'))}",
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Consumer(
                    builder: (context, ref, child) {
                      // Always show 'Layanan' button regardless of ownership
                      return Container(
                        constraints: const BoxConstraints(maxWidth: 200),
                        width: double.infinity,
                        height: ButtonSize.sm,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.grey[800],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9999),
                            ),
                          ),
                          onPressed: () => CreditUsageModal.show(
                            context,
                            authorId: widget.comic.userId,
                            comicId: widget.comic.comicId,
                            pdfUrl: widget.comic.pdfUrl,
                          ),
                          icon: const Icon(PhosphorIconsRegular.squaresFour),
                          iconAlignment: IconAlignment.end,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              t.comicService,
                              style: const TextStyle(fontSize: FontSize.sm),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Consumer(
                    builder: (context, ref, child) {
                      final auth = ref.watch(authProvider).asData?.value;
                      final currentUserId = auth?.user?.idUsers;
                      final targetUserId = widget.comic.userId;

                      // Safety check for targetUserId
                      if (targetUserId == null) return const SizedBox.shrink();

                      final isOwner = currentUserId != null && currentUserId == targetUserId;

                      if (isOwner) {
                        return Container(
                          constraints: const BoxConstraints(maxWidth: 200),
                          width: double.infinity,
                          height: ButtonSize.base,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9999),
                              ),
                            ),
                            onPressed: () => const CreateComicRoute().go(context),
                            icon: const Icon(PhosphorIconsFill.bookBookmark, size: 18),
                            iconAlignment: IconAlignment.end,
                            label: Text(
                              t.comicYourComic,
                              style: const TextStyle(fontSize: FontSize.sm),
                            ),
                          ),
                        );
                      }

                      final asyncIsFollowing = ref.watch(isFollowingProvider(targetUserId));
                      final isPending = ref.watch(followControllerProvider).isLoading;

                      return Container(
                        constraints: const BoxConstraints(maxWidth: 200),
                        width: double.infinity,
                        height: ButtonSize.sm,
                        child: asyncIsFollowing.when(
                          data: (isFollowing) {
                            return FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: (isPending || isFollowing)
                                    ? Colors.grey[800]
                                    : Colors.blue,
                                disabledBackgroundColor: Colors.grey[800],
                                disabledForegroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                              ),
                              // Disable button when already following or when pending
                              onPressed: (isPending || isFollowing)
                                  ? null
                                  : () async {
                                      ref
                                          .read(followControllerProvider.notifier)
                                          .toggleFollow(targetUserId, isFollowing);
                                    },
                              icon: Icon(
                                (isPending || isFollowing)
                                    ? PhosphorIconsRegular.check
                                    : PhosphorIconsRegular.userPlus,
                                size: 18,
                              ),
                              iconAlignment: IconAlignment.end,
                              label: Text(
                                (isPending || isFollowing) ? "Mengikuti" : "Ikuti Saya",
                                style: const TextStyle(fontSize: FontSize.sm),
                              ),
                            );
                          },
                          loading: () => FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9999),
                              ),
                            ),
                            onPressed: null,
                            icon: const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            ),
                            iconAlignment: IconAlignment.end,
                            label: const Text(
                              "Ikuti Saya",
                              style: TextStyle(fontSize: FontSize.sm),
                            ),
                          ),
                          error: (_, __) => FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9999),
                              ),
                            ),
                            onPressed: () => ref
                                .read(followControllerProvider.notifier)
                                .toggleFollow(targetUserId, false),
                            icon: const Icon(PhosphorIconsRegular.userPlus, size: 18),
                            iconAlignment: IconAlignment.end,
                            label: const Text(
                              "Ikuti Saya",
                              style: TextStyle(fontSize: FontSize.sm),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
