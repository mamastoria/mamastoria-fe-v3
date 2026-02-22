import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/models/comics/comic_comments.dart';
import 'package:mama_story_flutter/providers/comics/comic_comments_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/comment_card.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ComicComments extends StatelessWidget {
  const ComicComments({super.key, required this.comicId});

  final int comicId;

  AsyncValue<List<Comment>> _selectComments(AsyncValue<ComicCommentsData> data) =>
      data.whenData((comic) => comic.comments);

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.padding,
        vertical: AppSpacing.friend,
      ),
      sliver: Consumer(
        builder: (context, ref, child) {
          final comments = ref.watch(comicCommentsProvider(comicId).select(_selectComments));

          return comments.when(
            data: (comments) {
              if (comments.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context)!.comicDetailNoComments,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                      ),
                    ),
                  ),
                );
              }
              return SliverList.separated(
                itemCount: comments.length,
                itemBuilder: (context, index) => CommentCard(
                  comment: comments[index],
                  comicId: comicId,
                  onReply: () => ref.invalidate(comicCommentsProvider(comicId)),
                ),
                separatorBuilder: _separatorBuilder,
              );
            },
            loading: _sliverSkeleton,
            error: (e, st) => const SliverToBoxAdapter(child: SizedBox.shrink()),
          );
        },
      ),
    );
  }

  static Widget _sliverSkeleton() => SliverList.separated(
    itemCount: 10,
    itemBuilder: (context, index) => CommentCard.skeleton(),
    separatorBuilder: _separatorBuilder,
  );

  static SizedBox _separatorBuilder(BuildContext context, int index) =>
      const SizedBox(height: AppSpacing.friend);
}
