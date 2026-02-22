import 'dart:async';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter/material.dart' hide Banner;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/banners/banner.dart';
import 'package:mama_story_flutter/providers/banners/banners_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/core/utils/text_normalizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class FeaturedBanner extends ConsumerStatefulWidget {
  const FeaturedBanner({super.key});

  @override
  ConsumerState<FeaturedBanner> createState() => _FeaturedComicState();
}

class _FeaturedComicState extends ConsumerState<FeaturedBanner> {
  static const _intervalDuration = Duration(seconds: 30);
  static const _pageDuration = Duration(milliseconds: 500);
  static const _pageCurve = Curves.ease;

  final PageController _controller = PageController();

  Timer? _interval;

  @override
  void initState() {
    super.initState();

    _interval = Timer.periodic(_intervalDuration, _intervalCallback);
  }

  @override
  void dispose() {
    super.dispose();

    _controller.dispose();
    _interval?.cancel();
  }

  void redirect(Banner banner) {
    final type = banner.type;
    if (type == null) return;

    switch (type) {
      case BannerType.comic:
        if (banner.comicId != null) ComicDetailRoute(comicId: banner.comicId!).push(context);
        break;

      case BannerType.banner:
        if (banner.targetUrl != null) launchUrl(Uri.parse(banner.targetUrl!));
        break;
    }
  }

  void _intervalCallback(Timer timer) {
    if (!_controller.hasClients) return;

    final asyncFeatured = ref.read(bannersProvider);
    if (asyncFeatured.value == null) return;

    final page = _controller.page!.toInt();
    final isLast = asyncFeatured.value?.length == page + 1;

    isLast
        ? _controller.animateToPage(0, duration: _pageDuration, curve: _pageCurve)
        : _controller.nextPage(duration: _pageDuration, curve: _pageCurve);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final asyncFeatured = ref.watch(bannersProvider);

        return asyncFeatured.when(
          data: (featured) {
            if (featured.isEmpty) return const SizedBox.shrink();
            return SizedBox(
              height: MediaQuery.of(context).size.height / 2.1,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(20),
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: featured.length,
                      itemBuilder: (context, index) => _buildBanner(context, featured[index]),
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.padding,
                    left: AppSpacing.padding,
                    child: SmoothPageIndicator(
                      controller: _controller, // PageController
                      count: min(30, featured.length),
                      effect: const ExpandingDotsEffect(
                        dotWidth: 6,
                        dotHeight: 6,
                        spacing: 4,
                        activeDotColor: Colors.white,
                        dotColor: Colors.white60,
                      ), // your preferred effect
                      onDotClicked: (index) {},
                    ),
                  ),
                ],
              ),
            );
          },
          error: (e, st) => const SizedBox.shrink(),
          loading: () => SizedBox(
            height: MediaQuery.of(context).size.height / 2.1,
            child: _buildPageViewSkeleton(),
          ),
          skipLoadingOnRefresh: false,
        );
      },
    );
  }

  Widget _buildBanner(BuildContext context, Banner banner) {
    final imgUrl = banner.coverUrl ?? banner.imageUrl;
    return GestureDetector(
      onTap: () => redirect(banner),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          image: imgUrl == null
              ? null
              : DecorationImage(
                  image: NetworkImage(imgUrl), // Replace with asset if needed
                  fit: BoxFit.cover,
                ),
        ),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black54, Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.friend,
            AppSpacing.friend,
            AppSpacing.friend,
            AppSpacing.padding + AppSpacing.friend,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                TextNormalizer.titleCase(banner.title ?? ''),
                style: TextTheme.of(context).titleLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                TextNormalizer.sentenceCase(banner.synopsis ?? banner.description ?? ''),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextTheme.of(context).bodySmall?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageViewSkeleton() => PageView.builder(
    itemCount: 3,
    itemBuilder: (context, index) => AppShimmer(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.friend),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Colors.black54),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.family / 2,
          children: [
            Skeleton(height: FontSize.md, width: 160, radius: 4),
            Skeleton(width: double.infinity, height: 40, radius: 4),
            Skeleton(width: 60, height: 6),
          ],
        ),
      ),
    ),
  );
}
