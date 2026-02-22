import 'package:dio/dio.dart';
import 'package:mama_story_flutter/models/comics/comic_stats.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/services/notification_message_service.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comic_share_provider.g.dart';

@riverpod
class ComicShareStats extends _$ComicShareStats {
  @override
  FutureOr<ComicStats> build(int comicId) async {
    final repo = ref.watch(comicRepositoryProvider);
    final response = await repo.getShareStats(comicId);
    return response.data ?? const ComicStats();
  }

  Future<void> trackShare() async {
    final repo = ref.read(comicRepositoryProvider);
    // Optimistic update or just fetch?
    // The API returns the new total count (int).
    // Our state is ComicStats object.

    // Let's assume we want to keep existing stats but update share count.
    final previousState = state.value;

    // Call API
    final response = await repo.trackShare(comicId);

    // Update state
    if (previousState != null) {
      final newShares = response.data;
      if (newShares != null) {
        state = AsyncData(previousState.copyWith(totalShares: newShares));
      }
    } else {
      // If mostly unlikely state is null/loading but we got a successful share response
      // We can reload
      ref.invalidateSelf();
    }

    try {
      // Create Notification
      final comicResponse = await repo.getComic(comicId, cancelToken: CancelToken());
      final comic = comicResponse.data;
      if (comic == null) return;
      final authorId = comic.userId;

      final auth = ref.read(authProvider);
      final currentUser = auth.value?.user;

      if (authorId != null && currentUser?.idUsers != authorId) {
        final userLocale = ref.read(localeProvider).value?.languageCode ?? 'id';
        final notif = NotificationMessageService.getShareNotification(
          userName: currentUser?.fullName ?? 'Seseorang',
          comicTitle: comic.title ?? 'komik Anda',
          locale: userLocale,
        );
        await ref.read(notificationRepositoryProvider).create({
          'user_id': authorId,
          'type': 'share',
          'title': notif['title']!,
          'message': notif['message']!,
        });
      }
    } catch (e) {
      // Ignore
    }
  }
}
