import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

/// Generic screen untuk menampilkan komik berdasarkan kategori genre tertentu
/// Sorted by popularity (most viewed)
class CategoryComicsScreen extends ConsumerStatefulWidget {
  const CategoryComicsScreen({
    super.key,
    required this.categoryTitle,
    required this.categoryIcon,
    required this.genreIds,
  });

  final String categoryTitle;
  final IconData categoryIcon;
  final List<int> genreIds; // Misalnya [1, 5, 9, 11] untuk kategori Keluarga

  @override
  ConsumerState<CategoryComicsScreen> createState() => _CategoryComicsScreenState();
}

class _CategoryComicsScreenState extends ConsumerState<CategoryComicsScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    const delta = 200.0;

    if (maxScroll - currentScroll <= delta) {
      final query = _buildQuery();
      ref.read(comicsProvider(query: query).notifier).loadNextPage();
    }
  }

  ComicsQuery _buildQuery() {
    return ComicsQuery(
      sortBy: ComicSortBy.popularity,
      genre: widget.genreIds.map((id) => id.toString()).toList(),
    );
  }

  Future<void> _handleRefresh() async {
    final query = _buildQuery();
    final future = ref.refresh(comicsProvider(query: query).future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final query = _buildQuery();
    final asyncComics = ref.watch(comicsProvider(query: query));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(widget.categoryIcon, size: 24),
            const SizedBox(width: 12),
            Text(widget.categoryTitle),
          ],
        ),
        centerTitle: false,
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: asyncComics.when(
          data: (data) {
            if (data.list.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      PhosphorIconsRegular.book,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(t.categoryEmptyTitle, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      t.categoryEmptySubtitle(widget.categoryTitle.toLowerCase()),
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Header info
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.padding),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.categoryCount(data.list.length.toString()),
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.categorySortByPopularity,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Grid komik
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.padding,
                    vertical: AppSpacing.friend,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: AppSpacing.friend,
                      mainAxisSpacing: AppSpacing.friend,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index >= data.list.length) {
                          // Loading indicator
                          if (data.isFetchingNextPage) {
                            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                          }
                          return const SizedBox.shrink();
                        }

                        final comic = data.list[index];
                        return ComicTile(comic: comic);
                      },
                      childCount: data.list.length + (data.isFetchingNextPage ? 1 : 0),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(PhosphorIconsBold.warning, size: 48, color: Colors.orange),
                const SizedBox(height: 16),
                Text(t.categoryLoadError),
                const SizedBox(height: 8),
                Text('Error: $error'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.refresh(comicsProvider(query: query)),
                  child: Text(t.commonTryAgain),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple comic tile widget
class ComicTile extends StatelessWidget {
  const ComicTile({super.key, required this.comic});

  final Comic comic;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final statStyle = textTheme.labelSmall?.copyWith(color: colorScheme.outline, fontSize: 10);

    Widget stat(IconData icon, int? value, {Color? iconColor}) {
      return Row(
        children: [
          Icon(icon, size: 12, color: iconColor ?? colorScheme.outline),
          const SizedBox(width: 4),
          Text('${value ?? 0}', style: statStyle),
        ],
      );
    }

    return GestureDetector(
      onTap: () {
        if (comic.id != null) {
          ComicDetailRoute(comicId: comic.id!).go(context);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover image
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: double.infinity,
                color: colorScheme.surfaceContainerHighest,
                child: comic.coverUrl != null
                    ? Image.network(
                        comic.coverUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Icon(PhosphorIconsRegular.image, color: colorScheme.outline),
                          );
                        },
                      )
                    : Center(child: Icon(PhosphorIconsRegular.image, color: colorScheme.outline)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Title
          Text(
            comic.title ?? t.commonUntitled,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          // Stats (views, likes)
          Row(
            children: [
              stat(PhosphorIconsRegular.eye, comic.totalViews),
              const SizedBox(width: 8),
              stat(PhosphorIconsFill.heart, comic.totalLikes, iconColor: Colors.red.shade400),
            ],
          ),
        ],
      ),
    );
  }
}
