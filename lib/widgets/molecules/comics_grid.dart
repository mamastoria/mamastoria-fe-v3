import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/widgets/atoms/comic_card.dart';

class ComicsGrid extends StatelessWidget {
  const ComicsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);

    return SliverPadding(
      padding: const EdgeInsetsGeometry.symmetric(
        horizontal: AppSpacing.padding,
        vertical: AppSpacing.neighbor,
      ),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.friend,
          crossAxisSpacing: AppSpacing.friend,
          childAspectRatio: 9 / 16,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => Container(
            padding: const EdgeInsets.all(AppSpacing.sibling),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: cs.surface),
            child: const ComicCard(
              comic: Comic(id: 123, title: "hLlo", coverUrl: "https:/"),
            ),
          ),
          childCount: 20,
        ),
      ),
    );
  }
}
