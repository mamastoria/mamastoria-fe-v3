import 'dart:ui';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';

import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/providers/comics/public_comic_detail_provider.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:mama_story_flutter/screens/error_screen.dart';
import 'package:mama_story_flutter/widgets/atoms/error_general_text.dart';
import 'package:mama_story_flutter/widgets/molecules/horizontal_comic_card_list.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PublicComicDetailScreen extends ConsumerStatefulWidget {
  const PublicComicDetailScreen({super.key, required this.comicId});

  final int comicId;

  @override
  ConsumerState<PublicComicDetailScreen> createState() => _PublicComicDetailScreenState();
}

class _PublicComicDetailScreenState extends ConsumerState<PublicComicDetailScreen> {
  // static const _toolbarHeight = kToolbarHeight + 50;
  static const _animationDuration = Duration(milliseconds: 300);

  final _scrollController = ScrollController();
  final _isScrolledNotifier = ValueNotifier(false);
  bool _showDownloadButton = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _checkAppAvailability();
  }

  Future<void> _checkAppAvailability() async {
    // Only check on mobile platforms
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      try {
        // Try to check if the app can be launched
        final uri = Uri.parse('mamastoria://open');
        final canLaunch = await canLaunchUrl(uri);
        if (mounted) {
          setState(() {
            _showDownloadButton = canLaunch;
          });
        }
      } catch (e) {
        // If error, hide the button on mobile
        if (mounted) {
          setState(() {
            _showDownloadButton = false;
          });
        }
      }
    }
  }

  Future<void> _handleDownloadOrOpenApp() async {
    try {
      if (kIsWeb) {
        // On web, always open Play Store
        final playStoreUrl = Uri.parse(
          'https://play.google.com/store/apps/details?id=com.mamastoria.app',
        );
        if (await canLaunchUrl(playStoreUrl)) {
          await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
        }
      } else if (Platform.isAndroid || Platform.isIOS) {
        // On mobile, try to open the app first
        final appUri = Uri.parse('mamastoria://open');
        if (await canLaunchUrl(appUri)) {
          await launchUrl(appUri, mode: LaunchMode.externalApplication);
        } else {
          // If app not installed, open Play Store/App Store
          final storeUrl = Platform.isAndroid
              ? Uri.parse('https://play.google.com/store/apps/details?id=com.mamastoria.app')
              : Uri.parse(
                  'https://apps.apple.com/app/mamastoria/id123456789',
                ); // Replace with actual App Store ID
          if (await canLaunchUrl(storeUrl)) {
            await launchUrl(storeUrl, mode: LaunchMode.externalApplication);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        final t = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.publicComicOpenAppError(e.toString()))));
      }
    }
  }

  void _scrollListener() {
    final isScrolled = _scrollController.hasClients && _scrollController.offset > 100;
    if (_isScrolledNotifier.value != isScrolled) {
      _isScrolledNotifier.value = isScrolled;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    _isScrolledNotifier.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    ref.invalidate(publicComicDetailProvider(widget.comicId));
  }

  int get comicId => widget.comicId;

  void _openShareSheet(ComicDetail comic) {
    final t = AppLocalizations.of(context)!;
    final title = comic.title ?? t.commonUntitled;
    final shareUrl = '${Env.webUrl}/public/comic/${comic.comicId}';
    final shareText = t.publicComicShareText(title, shareUrl);

    Future<void> launchShare(Uri uri) async {
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        await Share.share(shareText);
      }
    }

    Future<void> launchPreferAppOrWeb({required Uri appUri, required Uri webUri}) async {
      // Coba deep link ke app dulu, lalu fallback web, terakhir share sheet.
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

    Future<void> copyLink() async {
      await Clipboard.setData(ClipboardData(text: shareUrl));
      if (!context.mounted) return;
      final t = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.publicComicLinkCopied)));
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
                Text(t.publicComicShareTitle),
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
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    _ShareOption(
                      label: t.shareInstagram,
                      assetPath: 'assets/icons/share/instagram.png',
                      onTap: () async {
                        await Share.share(shareText);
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
    final theme = Theme.of(context);
    final asyncComic = ref.watch(publicComicDetailProvider(comicId));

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
            onPressed: () {
              // Navigate to home or login
              const BoardingRoute().go(context);
            },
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
                  // Share Button
                  IconButton(
                    style: theme.filledButtonStyles.light,
                    onPressed: () async {
                      _openShareSheet(comic);
                    },
                    icon: PhosphorIcon(
                      PhosphorIconsRegular.shareFat,
                      color: theme.colorScheme.surface,
                    ),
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
              // Simple cover image without auth-required widgets
              SliverToBoxAdapter(
                child: asyncComic.when(
                  data: (comic) => comic.coverUrl != null
                      ? Image.network(
                          comic.coverUrl!,
                          height: 400,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 400,
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Center(child: Icon(Icons.image_not_supported)),
                          ),
                        )
                      : Container(
                          height: 400,
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Center(child: Icon(Icons.image)),
                        ),
                  loading: () =>
                      Container(height: 400, color: theme.colorScheme.surfaceContainerHighest),
                  error: (_, __) => Container(
                    height: 400,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Center(child: Icon(Icons.error)),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: asyncComic.when(
                  data: (comic) => Padding(
                    padding: const EdgeInsets.all(AppSpacing.padding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          comic.title ?? '',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.neighbor),

                        // Stats (views, likes, comments, shares) - without interaction
                        Row(
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text('${comic.totalViews ?? 0}', style: theme.textTheme.bodySmall),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.favorite_outline,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text('${comic.totalLikes ?? 0}', style: theme.textTheme.bodySmall),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.comment_outlined,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text('${comic.totalComments ?? 0}', style: theme.textTheme.bodySmall),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.share_outlined,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text('${comic.totalShares ?? 0}', style: theme.textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.family),
                      ],
                    ),
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => ErrorGeneralText(e, st),
                ),
              ),

              // Login prompt for comments
              SliverPadding(
                padding: const EdgeInsets.only(left: AppSpacing.padding, top: 4),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context)!.publicComicCommentsTitle, style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.family),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.padding),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              AppLocalizations.of(context)!.publicComicLoginPrompt,
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.family),
                            FilledButton(
                              onPressed: () => const LoginRoute().go(context),
                              child: Text(AppLocalizations.of(context)!.publicComicLogin),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.friend)),

              // Similar Comics
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                  child: Consumer(
                    builder: (context, ref, child) {
                      final similiarComicsProvider = comicsProvider(
                        route: 'comics/$comicId/similar',
                      );
                      return HorizontalComicCardList(similiarComicsProvider, title: AppLocalizations.of(context)!.publicComicSimilarTitle);
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.friend * 2)),
            ],
          ),
        ),
        bottomNavigationBar: _showDownloadButton
            ? Container(
                padding: const EdgeInsets.all(AppSpacing.padding),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: FilledButton.icon(
                    onPressed: _handleDownloadOrOpenApp,
                    icon: const PhosphorIcon(PhosphorIconsBold.downloadSimple),
                    label: Text(
                      kIsWeb
                          ? AppLocalizations.of(context)!.publicComicDownloadApp
                          : (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
                          ? AppLocalizations.of(context)!.publicComicOpenApp
                          : AppLocalizations.of(context)!.publicComicDownloadApp,
                    ),
                  ),
                ),
              )
            : null,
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
