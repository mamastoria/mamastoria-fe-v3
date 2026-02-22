import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';
import 'package:mama_story_flutter/core/utils/text_normalizer.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ComicCard extends ConsumerWidget {
  const ComicCard({super.key, required this.comic, this.manageMode = false});

  final Comic comic;
  final bool manageMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) => GestureDetector(
    onTap: () {
      if (comic.comicId == null && comic.id == null) return;
      final id = (comic.comicId ?? comic.id)!;

      if (manageMode) {
        GoRouter.of(context).push('/comic/$id', extra: {'manageMode': true});
      } else {
        ComicDetailRoute(comicId: id).push(context);
      }
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.family,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              color: Colors.grey[300],
              child: LoadingImageNetwork(
                comic.coverUrl,
                height: double.infinity,
                width: double.infinity,
                radius: 16,
              ),
            ),
          ),
        ),

        SizedBox(
          height: AppSpacing.stranger,
          child: Text(
            TextNormalizer.titleCase(comic.title ?? AppLocalizations.of(context)!.commonUntitledComic),
            maxLines: 2,
            style: const TextStyle(height: 1.2),
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // Stats (views and likes)
        Row(
          children: [
            _buildStatIcon(
              icon: PhosphorIconsRegular.eye,
              count: comic.totalViews ?? 0,
              colorScheme: Theme.of(context).colorScheme,
            ),
            const SizedBox(width: 8),
            _buildStatIcon(
              icon: PhosphorIconsFill.heart,
              count: comic.totalLikes ?? 0,
              iconColor: Colors.red.shade400,
              colorScheme: Theme.of(context).colorScheme,
            ),
          ],
        ),
      ],
    ),
  );

  static Widget skeleton() {
    return const AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: SizedBox.expand(child: Skeleton(radius: 16))),

          SizedBox(height: AppSpacing.family),

          Skeleton(height: FontSize.base, width: double.infinity),
          SizedBox(height: AppSpacing.family / 2),
          Skeleton(height: FontSize.base, width: 100),
        ],
      ),
    );
  }

  Widget _buildStatIcon({
    required IconData icon,
    required int count,
    required ColorScheme colorScheme,
    Color? iconColor,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 12,
          color: iconColor ?? colorScheme.outline,
        ),
        const SizedBox(width: 4),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 10,
            color: colorScheme.outline,
          ),
        ),
      ],
    );
  }
}
