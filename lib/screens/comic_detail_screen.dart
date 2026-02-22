import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/core/extensions/router_context_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_comments.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/comics/comic_comments_provider.dart';
import 'package:mama_story_flutter/providers/comics/comic_detail_provider.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:mama_story_flutter/screens/error_screen.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/comment_textfield.dart';
import 'package:mama_story_flutter/widgets/atoms/error_general_text.dart';

import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_comments.dart';
import 'package:mama_story_flutter/widgets/molecules/horizontal_comic_card_list.dart';
import 'package:mama_story_flutter/widgets/organisms/comic_detail_content.dart';
import 'package:mama_story_flutter/widgets/organisms/comic_detail_header.dart';
import 'package:mama_story_flutter/providers/comics/comic_share_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ComicDetailScreen extends ConsumerStatefulWidget {
  const ComicDetailScreen({super.key, required this.comicId});

  final int comicId;

  @override
  ConsumerState<ComicDetailScreen> createState() => _ComicDetailScreenState();
}

class _ComicDetailScreenState extends ConsumerState<ComicDetailScreen> {
  static const _toolbarHeight = kToolbarHeight + 50;
  static const _animationDuration = Duration(milliseconds: 300);

  final _scrollController = ScrollController();
  final _isScrolledNotifier = ValueNotifier(false);

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_scrollListener);

    // Refresh profile to ensure token balance is up-to-date
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).refreshUserProfile();
    });
  }

  @override
  void dispose() {
    super.dispose();

    _scrollController
      ..removeListener(_scrollListener)
      ..dispose();

    _isScrolledNotifier.dispose();
  }

  void _scrollListener() {
    _handleListenerNotifier(
      _scrollController,
      height: _toolbarHeight,
      notifier: _isScrolledNotifier,
    );
  }

  void _handleListenerNotifier(
    ScrollController controller, {
    required double height,
    required ValueNotifier<bool> notifier,
  }) {
    if (controller.offset > height && !notifier.value) {
      notifier.value = true;
    } else if (controller.offset <= height && notifier.value) {
      notifier.value = false;
    }
  }

  Future<void> _handleRefresh() async => await Future.wait([
    ref.refresh(comicDetailProvider(comicId).future),
    ref.refresh(comicCommentsProvider(comicId).future),
  ]);

  AsyncValue<int> _selectTotalComments(AsyncValue<ComicCommentsData> s) =>
      s.whenData((comments) => comments.totalComments);

  int get comicId => widget.comicId;

  void _openShareSheet(ComicDetail comic) {
    final t = AppLocalizations.of(context)!;
    final title = comic.title ?? 'Komik';
    final shareUrl = '${Env.webUrl}/public/comic/${comic.comicId}';
    final shareText = t.comicShareText(title, shareUrl);

    Future<void> launchShare(Uri uri) async {
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        await Share.share(shareText);
      }
    }

    Future<void> launchPreferAppOrWeb({required Uri appUri, required Uri webUri}) async {
      // Try deep link to app first; fallback to web share; last resort system share sheet.
      try {
        if (await canLaunchUrl(appUri)) {
          await launchUrl(appUri, mode: LaunchMode.externalApplication);
          return;
        }
      } catch (_) {}

      try {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        return;
      } catch (_) {}

      await Share.share(shareText);
    }

    void trackShare() {
      ref.read(comicShareStatsProvider(comic.comicId!).notifier).trackShare();
    }

    Future<void> copyLink() async {
      await Clipboard.setData(ClipboardData(text: shareUrl));
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.comicLinkCopied)));
      trackShare();
    }

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.comicShareTitle),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ShareOption(
                      label: t.shareWhatsApp,
                      assetPath: 'assets/icons/share/whatsapp.png',
                      onTap: () async {
                        final encodedText = Uri.encodeComponent(shareText);
                        final whatsappAppUri = Uri.parse('whatsapp://send?text=$encodedText');
                        final whatsappWebUri = Uri.parse('https://wa.me/?text=$encodedText');

                        try {
                          if (await canLaunchUrl(whatsappAppUri)) {
                            await launchUrl(whatsappAppUri, mode: LaunchMode.externalApplication);
                          } else {
                            await launchUrl(whatsappWebUri, mode: LaunchMode.externalApplication);
                          }
                        } catch (_) {
                          await Share.share(shareText);
                        }

                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareFacebook,
                      assetPath: 'assets/icons/share/facebook.png',
                      onTap: () async {
                        final uri = Uri.parse(
                          'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(shareUrl)}',
                        );
                        await launchShare(uri);
                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareX,
                      assetPath: 'assets/icons/share/x.png',
                      onTap: () async {
                        final uri = Uri.parse(
                          'https://twitter.com/intent/tweet?text=${Uri.encodeComponent(shareText)}',
                        );
                        await launchShare(uri);
                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareInstagram,
                      assetPath: 'assets/icons/share/instagram.png',
                      onTap: () async {
                        await Share.share(shareText);
                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareTelegram,
                      badgeText: 'TG',
                      badgeColor: const Color(0xFF229ED9),
                      onTap: () async {
                        final uri = Uri.parse(
                          'https://t.me/share/url?url=${Uri.encodeComponent(shareUrl)}&text=${Uri.encodeComponent(shareText)}',
                        );
                        await launchShare(uri);
                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareLine,
                      badgeText: 'LN',
                      badgeColor: const Color(0xFF00C300),
                      onTap: () async {
                        final uri = Uri.parse(
                          'https://social-plugins.line.me/lineit/share?url=${Uri.encodeComponent(shareUrl)}',
                        );
                        await launchShare(uri);
                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareTikTok,
                      assetPath: 'assets/icons/share/tiktok.svg',
                      isSvg: true,
                      onTap: () async {
                        final appUri = Uri(
                          scheme: 'snssdk1233',
                          host: 'share',
                          queryParameters: {'url': shareUrl},
                        );
                        final webUri = Uri.parse(
                          'https://www.tiktok.com/share?url=${Uri.encodeComponent(shareUrl)}',
                        );
                        await launchPreferAppOrWeb(appUri: appUri, webUri: webUri);
                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareEmail,
                      badgeText: 'EM',
                      badgeColor: const Color(0xFF6C757D),
                      onTap: () async {
                        final uri = Uri.parse(
                          'mailto:?subject=${Uri.encodeComponent(title)}&body=${Uri.encodeComponent(shareText)}',
                        );
                        await launchShare(uri);
                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareCopyLink,
                      badgeText: 'CL',
                      badgeColor: const Color(0xFF2F7D32),
                      onTap: () async {
                        await copyLink();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareOthers,
                      badgeText: '⋯',
                      badgeColor: const Color(0xFF8E8E93),
                      onTap: () async {
                        await Share.share(shareText);
                        trackShare();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final asyncComic = ref.watch(comicDetailProvider(comicId));

    return switch (asyncComic) {
      AsyncValue(:final error?) => ErrorScreen(
        message: error.toString(),
        onRetry: _handleRefresh,
      ),
      _ => Scaffold(
        backgroundColor: AppColors.surface,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leadingWidth: 80,
          leading: IconButton(
            style: theme.filledButtonStyles.light,
            onPressed: context.safePop,
            icon: const PhosphorIcon(PhosphorIconsBold.caretLeft),
          ),
          toolbarHeight: kToolbarHeight + 16,
          foregroundColor: theme.colorScheme.surface,
          flexibleSpace: ValueListenableBuilder(
            valueListenable: _isScrolledNotifier,
            builder: (context, isScrolled, child) => TweenAnimationBuilder(
              tween: Tween(begin: 0.0, end: isScrolled ? 6.0 : 0.0),
              duration: _animationDuration,
              builder: (context, sigma, child) => ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: child!,
                ),
              ),
              child: AnimatedContainer(
                duration: _animationDuration,
                color: isScrolled ? Colors.black38 : Colors.transparent,
              ),
            ),
          ),
          title: ValueListenableBuilder(
            valueListenable: _isScrolledNotifier,
            builder: (context, isScrolled, child) => asyncComic.maybeWhen(
              data: (value) => AnimatedOpacity(
                duration: _animationDuration,
                opacity: isScrolled ? 1 : 0,
                child: Text("${asyncComic.value?.title}"),
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          actionsPadding: const EdgeInsets.only(right: 12),
          actions: [
            asyncComic.maybeWhen(
              data: (comic) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Like Button
                  Consumer(
                    builder: (context, ref, child) {
                      final isLiked = comic.isLiked;
                      return IconButton(
                        style: theme.filledButtonStyles.light,
                        onPressed: () {
                          final notifier = ref.read(comicDetailProvider(comicId).notifier);
                          isLiked ? notifier.dislike() : notifier.like();
                        },
                        icon: PhosphorIcon(
                          isLiked ? PhosphorIconsFill.heart : PhosphorIconsRegular.heart,
                          color: isLiked ? AppColors.secondary : theme.colorScheme.surface,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(width: 8),
                  // Share Button
                  Consumer(
                    builder: (context, ref, child) {
                      return IconButton(
                        style: theme.filledButtonStyles.light,
                        onPressed: () async {
                          _openShareSheet(comic);
                        },
                        icon: PhosphorIcon(
                          PhosphorIconsRegular.shareFat,
                          color: theme.colorScheme.surface,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  // Report Button (More)
                  PopupMenuButton<String>(
                    style: theme.filledButtonStyles.light,
                    icon: PhosphorIcon(
                          PhosphorIconsRegular.dotsThreeVertical,
                          color: theme.colorScheme.surface,
                    ),
                    onSelected: (value) {
                      if (value == 'report') {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(t.comicReportContent),
                            content: Text(t.comicReportBody),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context), child: Text(t.comicCancel)),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(t.comicReportSuccess))
                                  );
                                },
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                child: Text(t.comicReportContent),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'report',
                        child: Row(
                          children: [
                             Icon(Icons.flag, color: Colors.red, size: 20),
                             SizedBox(width: 8),
                             Text(t.comicReportContent, style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _handleRefresh,
          edgeOffset: 20,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              const SliverToBoxAdapter(child: ComicDetailHeader()),
              SliverToBoxAdapter(
                child: asyncComic.when(
                  data: (value) => ComicDetailContent(comic: value),
                  loading: () => ComicDetailContent.skeleton(),
                  error: (e, st) => ErrorGeneralText(e, st),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.only(left: AppSpacing.padding, top: 4),
                sliver: Consumer(
                  builder: (context, ref, child) {
                    final totalComments = ref.watch(
                      comicCommentsProvider(comicId).select(_selectTotalComments),
                    );

                    return SliverToBoxAdapter(
                      child: totalComments.whenOrNull(
                        data: (total) {
                          if (total > 0) {
                            return Text(t.comicCommentsTitle(total.toString()), style: theme.textTheme.titleMedium);
                          }
                          return const SizedBox.shrink();
                        },
                        loading: () => AppShimmer(
                          child: Skeleton(height: theme.textTheme.titleMedium?.fontSize, width: 50),
                        ),
                      ),
                    );
                  },
                ),
              ),

              ComicComments(comicId: comicId),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.friend)),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                  child: Consumer(
                    builder: (context, ref, child) {
                      final similiarComicsProvider = comicsProvider(
                        route: 'comics/$comicId/similar',
                      );
                      return HorizontalComicCardList(similiarComicsProvider, title: t.comicSimilar);
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.friend * 2)),
            ],
          ),
        ),
        bottomNavigationBar: CommentTextField(comicId: comicId),
      ),
    };
  }
}

class _ShareOption extends StatelessWidget {
  const _ShareOption({
    required this.label,
    required this.onTap,
    this.assetPath,
    this.isSvg = false,
    this.badgeText,
    this.badgeColor,
  });

  final String label;
  final String? assetPath;
  final bool isSvg;
  final String? badgeText;
  final Color? badgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Widget? leading;
    if (assetPath != null && assetPath!.isNotEmpty) {
      leading = Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        alignment: Alignment.center,
        child: isSvg
            ? SvgPicture.asset(assetPath!, width: 16, height: 16)
            : Image.asset(assetPath!, width: 16, height: 16, fit: BoxFit.contain),
      );
    } else if (badgeText != null && badgeColor != null) {
      leading = Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(
          badgeText!,
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
        ),
      );
    }

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 8)],
          Text(label),
        ],
      ),
    );
  }
}
