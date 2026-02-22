import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/providers/comics/comic_detail_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/error_general_text.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_detail_header_cover.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_detail_header_cover_skeleton.dart';

class ComicDetailHeader extends ConsumerWidget {
  const ComicDetailHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comicId = ComicDetailRoute.fromState(GoRouterState.of(context)).comicId;
    final asyncComic = ref.watch(comicDetailProvider(comicId));

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        image: asyncComic.value?.coverUrl != null
            ? DecorationImage(
                image: NetworkImage(asyncComic.value!.coverUrl!),
                fit: BoxFit.cover,
                opacity: 0.25,
              )
            : null,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.padding, 12, AppSpacing.padding, AppSpacing.padding),
          child: asyncComic.when(
            data: (value) => ComicDetailHeaderCover(comic: value),
            error: (e, st) => ErrorGeneralText(e, st),
            loading: () => const ComicDetailHeaderCoverSkeleton(),
          ),
        ),
      ),
    );
  }
}
