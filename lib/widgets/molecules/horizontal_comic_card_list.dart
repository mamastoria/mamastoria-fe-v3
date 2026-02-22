import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/comic_card.dart';
import 'package:mama_story_flutter/widgets/atoms/section_bar.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';

class HorizontalComicCardList extends ConsumerWidget {
  const HorizontalComicCardList(this.provider, {super.key, this.title, this.trailing});
  final ComicsNotifierProvider provider;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncComics = ref.watch(provider);

    if (asyncComics.value != null && asyncComics.value!.list.isEmpty) {
      return const SizedBox(height: AppSpacing.stranger);
    }

    return Column(
      spacing: AppSpacing.friend,
      children: [
        if (title != null) SectionBar(title: title!, trailing: trailing),

        SizedBox(
          height: 120 + AppSpacing.outsider,
          child: asyncComics.when(
            data: (value) => ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: value.list.length,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                final comic = value.list[index];

                if (comic.coverUrl == null) return const SizedBox.shrink();

                return SizedBox(width: 120, height: 120, child: ComicCard(comic: comic));
              },
              separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.family),
            ),
            error: (e, st) {
              debugPrint("HorizontalComicCardList ERROR: $e");
              return Container(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Komik belum ada",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.neutral),
                ),
              );
            },
            loading: _skeleton,
          ),
        ),
      ],
    );
  }

  Widget _skeleton() => ListView.separated(
    scrollDirection: Axis.horizontal,
    itemBuilder: (context, index) =>
        const AppShimmer(child: Skeleton(height: 120, width: 120, radius: 12)),
    separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.family),
    itemCount: 5,
  );
}
