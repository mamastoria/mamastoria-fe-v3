import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/providers/banners/banners_provider.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/featured_banner.dart';
import 'package:mama_story_flutter/widgets/atoms/subscription_banner.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_sliver_grid.dart';
import 'package:mama_story_flutter/widgets/molecules/custom_search_bar.dart';
import 'package:mama_story_flutter/widgets/molecules/home_header.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static final scrollController = Provider.autoDispose((Ref ref) {
    final controller = ScrollController();

    void onScrollListener() {
      final maxScroll = controller.position.maxScrollExtent;
      final currentScroll = controller.position.pixels;
      const delta = 200.0;

      if (maxScroll - currentScroll <= delta) {
        final query = ref.read(comicsQueryProvider);
        final notifier = comicsProvider(query: query).notifier;
        ref.read(notifier).loadNextPage();
      }
    }

    ref.onDispose(() {
      controller
        ..removeListener(onScrollListener)
        ..dispose();
    });

    controller.addListener(onScrollListener);

    return controller;
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static final _popularComicsProvider = comicsProvider(
    query: const ComicsQuery(sortBy: ComicSortBy.popularity),
  );

  Future _handleRefresh() {
    return Future.wait([
      ComicSliverGrid.refresh(ref),
      ref.refresh(_popularComicsProvider.future),
      // ref.refresh(_recentlyReadedComicsProvider.future),
      ref.refresh(bannersProvider.future),
      ref.refresh(profileProvider.future),
    ]);
  }

  void _scrollToGrid() {
    final scrollController = ref.read(HomeScreen.scrollController);

    if (!scrollController.hasClients) return;

    final maxScroll = scrollController.position.maxScrollExtent;
    final targetPosition = maxScroll > 1000 ? 1000.0 : maxScroll;

    scrollController.animateTo(
      targetPosition,
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final scrollController = ref.watch(HomeScreen.scrollController);

    return Container(
      decoration: BoxDecoration(color: theme.colorScheme.surface),
      child: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: CustomScrollView(
          controller: scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: theme.colorScheme.primary,
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HomeHeader(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                        child: const SubscriptionBanner(),
                      ),

                    ],
                  ),
                ),
              ),
            ),
            MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: SliverAppBar(
                pinned: true,
                automaticallyImplyLeading: false,
                toolbarHeight: 64,
                backgroundColor: theme.colorScheme.primary,
                title: CustomSearchBar(
                  placeholder: t.homeSearchStory,
                  creatorPlaceholder: t.homeCreatorSearchHint,
                  onApply: _scrollToGrid,
                ),
                titleSpacing: AppSpacing.padding,
              ),
            ),

            Consumer(
              builder: (context, ref, child) {
                final query = ref.watch(comicsQueryProvider);
                final isSearching = query.q != null && query.q!.isNotEmpty;

                if (isSearching) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }

                return SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.zero,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 2),
                      child: Column(
                        spacing: AppSpacing.sibling,
                        children: [
                          const FeaturedBanner(),
                          // Temporarily disabled until HistoryProvider is implemented
                          // HorizontalComicCardList(
                          //   _recentlyReadedComicsProvider,
                          //   title: t.commonRecentlyRead,
                          // ),
                          // SubscriptionBanner moved above Search Story bar
                          // 4 Kategori Genre - Menggantikan Popular Comics
                          _buildGenreCategorySection(context, theme, t),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            Consumer(
              builder: (context, ref, child) {
                final query = ref.watch(comicsQueryProvider);
                final isSearching = query.q != null && query.q!.isNotEmpty;

                return SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.padding,
                        isSearching ? 0 : AppSpacing.friend,
                        AppSpacing.padding,
                        AppSpacing.friend,
                      ),
                      child: Text(
                      t.homeExplorePopular,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),

            Consumer(
              builder: (context, ref, child) {
                final query = ref.watch(comicsQueryProvider);
                final isSearching = query.q != null && query.q!.isNotEmpty;

                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.padding,
                    isSearching ? AppSpacing.friend : 0,
                    AppSpacing.padding,
                    AppSpacing.padding,
                  ),
                  sliver: const ComicSliverGrid(),
                );
              },
            ),

            Consumer(
              builder: (context, ref, child) {
                final query = ref.watch(comicsQueryProvider);
                final isFetchingNextPage = ref.watch(
                  comicsProvider(
                    query: query,
                  ).select((data) => data.value != null && data.value!.isFetchingNextPage),
                );

                if (!isFetchingNextPage) {
                  return const SliverToBoxAdapter(child: SizedBox.square(dimension: 1));
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.padding,
                    0,
                    AppSpacing.padding,
                    AppSpacing.padding,
                  ),
                  sliver: ComicSliverGrid.skeleton(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreCategorySection(BuildContext context, ThemeData theme, AppLocalizations t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.homeExploreByGenre,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 90, // Reduced from 100
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            children: [
              _buildGenreCardBig(
                context,
                imagePath: 'assets/images/nuances/nuance_family_fiction.png',
                title: t.genreFamilyKids,
                onTap: () => const FamilyKidsComicsRoute().go(context),
              ),
              const SizedBox(width: 16),
              _buildGenreCardBig(
                context,
                imagePath: 'assets/images/nuances/nuance_adventure.png',
                title: t.genreAdventureFantasy,
                onTap: () => const AdventureFantasyComicsRoute().go(context),
              ),
              const SizedBox(width: 16),
              _buildGenreCardBig(
                context,
                imagePath: 'assets/images/nuances/nuance_comedy.png',
                title: t.genreComedyLifestyle,
                onTap: () => const ComedyLifestyleComicsRoute().go(context),
              ),
              const SizedBox(width: 16),
              _buildGenreCardBig(
                context,
                imagePath: 'assets/images/nuances/nuance_drama.png',
                title: t.genreDramaInspiration,
                onTap: () => const DramaInspirationComicsRoute().go(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGenreCardBig(
    BuildContext context, {
    required String imagePath,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 56, // Slightly larger icon since no card
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                cacheWidth: 112,
                cacheHeight: 112,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                    ),
                    child: Icon(
                      PhosphorIconsBold.image,
                      color: Theme.of(context).colorScheme.primary,
                      size: 24,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
                height: 1.2,
                fontSize: 11,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
