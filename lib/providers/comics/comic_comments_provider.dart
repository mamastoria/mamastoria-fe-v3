import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_comments.dart';
import 'package:mama_story_flutter/providers/comics/comic_detail_provider.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/services/notification_message_service.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comic_comments_provider.g.dart';

@riverpod
class ComicCommentsNotifier extends _$ComicCommentsNotifier {
  static final addComment = Mutation<Comment?>();

  @override
  Future<ComicCommentsData> build(int id) async {
    final repo = ref.watch(comicRepositoryProvider);
    final response = await repo.getComments(id, cancelToken: ref.cancelToken());
    final meta = response.meta;
    final total = meta != null && meta.containsKey('total') ? meta['total'] as int : 0;

    return ComicCommentsData(totalComments: total, comments: response.data ?? []);
  }

  Future<Comment?> add(ComicCommentsBody body) async {
    final repo = ref.read(comicRepositoryProvider);
    final comment = await repo.addComment(id, body);

    final current = state.value;
    if (current != null) {
      if (body.parentId != null) {
        // Add as reply to parent comment
        final updatedComments = current.comments.map((c) {
          if (c.id == body.parentId && comment.data != null) {
            return c.copyWith(replies: [comment.data!, ...c.replies]);
          }
          return c;
        }).toList();

        state = AsyncData(
          ComicCommentsData(totalComments: current.totalComments + 1, comments: updatedComments),
        );
      } else {
        // Add as top-level comment
        if (comment.data != null) {
          state = AsyncData(
            ComicCommentsData(
              totalComments: current.totalComments + 1,
              comments: [comment.data!, ...current.comments],
            ),
          );
        }
      }
    } else {
      ref.invalidateSelf();
    }

    // Create notification for comic author
    try {
      final comicDetail = await ref.read(comicDetailProvider(id).future);
      final currentUser = await ref.read(profileProvider.future);
      // final newTotalComments = (current?.totalComments ?? 0) + 1; // Unused for now

      // Only create notification if the commenter is not the comic author
      if (comicDetail.userId != null && comicDetail.userId != currentUser.idUsers) {
        final notificationRepo = ref.read(notificationRepositoryProvider);
        
        // Use user's selected language for notifications
        final userLocale = ref.read(localeProvider).value?.languageCode ?? 'id';
        final title = NotificationMessageService.getCommentTitle(
          userName: currentUser.fullName ?? 'Seseorang',
          comicTitle: comicDetail.title ?? 'komik Anda',
          locale: userLocale,
        );

        await notificationRepo.create({
          'user_id': comicDetail.userId,
          'type': 'comment',
          'title': title,
          'message': body.comment ?? '',
        });
      }
    } catch (e) {
      // Log error but don't fail the comment operation
    }

    return comment.data;
  }
}
