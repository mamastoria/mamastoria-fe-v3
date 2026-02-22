import 'dart:async';

import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:mama_story_flutter/core/extensions/cache_for_extension.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/services/notification_message_service.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comic_detail_provider.g.dart';

@riverpod
class ComicDetailNotifier extends _$ComicDetailNotifier {
  static final likeMutation = Mutation();
  static final videoMutation = Mutation<PreviewVideoData>();

  ComicDetail get _comic => state.requireValue;

  @override
  Future<ComicDetail> build(int id) async {
    final repo = ref.watch(comicRepositoryProvider);

    final comic = await repo.getComic(id, cancelToken: ref.cancelToken());
    final status = await repo.likeStatus(id, cancelToken: ref.cancelToken());

    ref.cacheFor();

    if (comic.data == null) {
      throw Exception('Comic not found');
    }

    final isLiked = status.data?.isLiked ?? false;
    return comic.data!.copyWith(isLiked: isLiked);
  }

  FutureOr<void> like() async {
    if (_comic.isLiked) return;
    await ref.read(comicRepositoryProvider).like(id);

    final newTotalLikes = (_comic.totalLikes ?? 0) + 1;
    final updatedComic = _comic.copyWith(isLiked: true, totalLikes: newTotalLikes);
    state = AsyncData(updatedComic);

    // Get current user info for personalized notifications
    final auth = ref.read(authProvider);
    final currentUser = auth.value?.user;

    final authorId = _comic.userId;

    // Only notify author (no commission) when someone else likes the comic
    if (authorId != null && currentUser?.idUsers != authorId) {
      try {
        // Notification Logic
        final userLocale = ref.read(localeProvider).value?.languageCode ?? 'id';
        if (newTotalLikes == 1) {
          // First like
          final notif = NotificationMessageService.getFirstLikeNotification(
            comicTitle: _comic.title ?? 'komik Anda',
            locale: userLocale,
          );
          await ref.read(notificationRepositoryProvider).create({
            'user_id': authorId,
            'type': 'like',
            'title': notif['title']!,
            'message': notif['message']!,
          });
        } else if (newTotalLikes > 0 && newTotalLikes % 10 == 0) {
          // Milestone
          final notif = NotificationMessageService.getLikeMilestoneNotification(
            comicTitle: _comic.title ?? 'komik Anda',
            count: newTotalLikes,
            locale: userLocale,
          );
          await ref.read(notificationRepositoryProvider).create({
            'user_id': authorId,
            'type': 'like',
            'title': notif['title']!,
            'message': notif['message']!,
          });
        }
      } catch (e) {
        // Log error but don't fail the like operation
      }
    }
  }

  FutureOr<void> dislike() async {
    if (!_comic.isLiked) return;
    await ref.read(comicRepositoryProvider).dislike(id);

    final newTotalLikes = (_comic.totalLikes ?? 1) - 1;
    state = AsyncData(
      _comic.copyWith(isLiked: false, totalLikes: newTotalLikes < 0 ? 0 : newTotalLikes),
    );
  }
}
