import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/core/utils/text_normalizer.dart';
import 'package:mama_story_flutter/core/utils/genre_localizer.dart';
import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:mama_story_flutter/providers/comics/comic_share_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:mama_story_flutter/providers/masters/master_list_provider.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ComicDetailContent extends ConsumerWidget {
  const ComicDetailContent({super.key, required this.comic});

  final ComicDetail comic;

  static Widget skeleton() => const _ComicDetailContentSkeleton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Fetch genres to resolve IDs to Names
    final asyncGenres = ref.watch(masterListProvider(MasterPath.genres));
    String genreText = comic.genresString;

    if (asyncGenres.hasValue && comic.genre != null) {
      final genresList = asyncGenres.value!.list;
      final names = comic.genre!.map((idStr) {
        // Try to find by ID (string comparison) or Key
        final found = genresList.firstWhere(
          (g) => g.id.toString() == idStr || g.key == idStr,
          orElse: () => const Master(),
        );
        final genreName = found.name ?? idStr;
        // Localize the genre name based on current language
        return GenreLocalizer.localizeGenre(genreName, t);
      }).toList();

      if (names.isNotEmpty) {
        genreText = names.join(', ');
      }
    }

    return SafeArea(
      top: false,
      child: Container(
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.padding),
          child: Column(
            spacing: AppSpacing.friend,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionInfo(
                theme,
                title: t.comicDetailTitle,
                text: TextNormalizer.titleCase(comic.title),
              ),
              _SynopsisSection(text: comic.synopsis ?? '', t: t),
              _buildSectionInfo(theme, title: t.comicDetailGenre, text: genreText),
              _buildSectionInfo(
                theme,
                title: t.comicDetailRelease,
                text: t.dateYMMMMd(comic.createdAt!),
              ),
              _buildPublisherSection(theme, t),

              const SizedBox(height: AppSpacing.friend),
              _ComicStatsDisplay(comic: comic),

              // Similar comics moved to parent screen to be below comments
            ],
          ),
        ),
      ),
    );
  }

  Column _buildSectionInfo(ThemeData theme, {String? title, String? text}) {
    return Column(
      spacing: 4,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title ?? '',
          style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        Text(text ?? ''),
      ],
    );
  }

  Widget _buildPublisherSection(ThemeData theme, AppLocalizations t) {
    String creatorName = comic.publisher ?? '';
    if (comic.user != null) {
      final u = comic.user!;
      if (u.username != null && u.username!.trim().isNotEmpty) {
        creatorName = u.username!;
      } else if (u.fullName != null && u.fullName!.trim().isNotEmpty) {
        creatorName = u.fullName!;
      }
    }

    return Column(
      spacing: 4,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.comicDetailCreator,
          style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        Text(TextNormalizer.nameCase(creatorName)),
      ],
    );
  }
}

class _ComicStatsDisplay extends ConsumerWidget {
  const _ComicStatsDisplay({required this.comic});
  final ComicDetail comic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(comicShareStatsProvider(comic.comicId!));

    final views = (stats.value?.totalViews ?? comic.totalViews ?? 0);
    // Use like count from provider if available for realtime updates, although likes
    // might be handled differently in ComicDetailProvider.
    // However, ComicStats DOES return total_likes.
    final likes = (stats.value?.totalLikes ?? comic.totalLikes ?? 0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          _StatItem(icon: PhosphorIconsRegular.eye, count: views, theme: theme),
          const SizedBox(width: 16),
          _StatItem(icon: PhosphorIconsFill.heart, count: likes, theme: theme),
          const SizedBox(width: 16),
          _StatItem(
            icon: PhosphorIconsRegular.chatCircle,
            count: comic.totalComments ?? 0,
            theme: theme,
          ),
          const SizedBox(width: 16),
          _StatItem(
            icon: PhosphorIconsRegular.shareFat,
            count: stats.value?.totalShares ?? 0,
            theme: theme,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.icon, required this.count, required this.theme});

  final IconData icon;
  final int count;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          "$count",
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SynopsisSection extends StatefulWidget {
  const _SynopsisSection({required this.text, required this.t});

  final String text;
  final AppLocalizations t;

  @override
  State<_SynopsisSection> createState() => _SynopsisSectionState();
}

class _SynopsisSectionState extends State<_SynopsisSection> {
  bool showMore = false;

  void _toggleShowMore() => setState(() => showMore = !showMore);

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final cs = ColorScheme.of(context);

    final maxLines = showMore ? null : 5;
    final overflow = showMore ? null : TextOverflow.ellipsis;

    final normalizedText = TextNormalizer.sentenceCase(widget.text);
    final textSpan = TextSpan(text: normalizedText, style: textTheme.bodyMedium);
    final tp = TextPainter(text: textSpan, maxLines: maxLines, textDirection: TextDirection.ltr);

    return LayoutBuilder(
      builder: (context, constraints) {
        tp.layout(maxWidth: constraints.maxWidth);
        final bool isOverflow = tp.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.t.comicDetailSynopsis,
              style: textTheme.titleMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.family / 2),

            Text(normalizedText, maxLines: maxLines, overflow: overflow),

            if (isOverflow || showMore)
              GestureDetector(
                onTap: _toggleShowMore,
                child: Text(
                  showMore ? widget.t.comicDetailSeeLess : widget.t.comicDetailSeeMore,
                  style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ComicDetailContentSkeleton extends StatelessWidget {
  const _ComicDetailContentSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.padding),
          child: AppShimmer(
            child: Column(
              spacing: AppSpacing.friend,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionInfo(),
                _buildSectionInfo(),
                _buildSectionInfo(),
                _buildSectionInfo(),
                _buildSectionInfo(),
                const Divider(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionInfo() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeleton(height: 16, width: 100), // title
        SizedBox(height: 8),
        Skeleton(height: 14, width: double.infinity), // line 1
        SizedBox(height: 6),
        Skeleton(height: 14, width: 250), // line 2 shorter
      ],
    );
  }
}
