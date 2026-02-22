import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';

import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';

import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/providers/messages/unread_notification_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'paginated_notification_provider.g.dart';

@Riverpod(keepAlive: true)
class PaginatedNotificationNotifier extends _$PaginatedNotificationNotifier {
  NotificationRepository get _repo => ref.watch(notificationRepositoryProvider);
  bool get _isAllowFetchNextPage =>
      state.value != null && state.requireValue.hasMore && !state.requireValue.isFetchingNextPage;

  @override
  Future<InfiniteQueryState<Notif>> build() async {
    // Watch unread count so the list refreshes automatically when new notifications arrive (via realtime)
    ref.watch(unreadNotificationCountProvider);

    final response = await _repo.list(cancelToken: ref.cancelToken());
    final data = response.data;
    final meta = response.meta;
    final pagination = meta != null ? Pagination.fromJson(meta) : const Pagination();

    return InfiniteQueryState(list: data ?? [], previousPagination: pagination);
  }

  FutureOr<void> loadNextPage() async {
    if (!_isAllowFetchNextPage) return null;

    state = AsyncData(state.requireValue.copyWith(isFetchingNextPage: true));

    final nextPage = (state.requireValue.previousPagination?.currentPage ?? 1) + 1;
    final response = await _repo.list(page: nextPage, cancelToken: ref.cancelToken());
    final prevData = response.data;
    final meta = response.meta;
    final pagination = meta != null ? Pagination.fromJson(meta) : const Pagination();

    state = AsyncData(
      InfiniteQueryState(
        isFetchingNextPage: false,
        list: [...state.requireValue.list, ...?prevData],
        previousPagination: pagination,
      ),
    );
    return null;
  }

  Future<void> markAllAsRead() async {
    await _repo.readAll();

    // Update local state to mark all as read
    if (state.value != null) {
      final updatedList = state.requireValue.list.map((notif) {
        // Create a new notification with readAt set to current time
        return Notif(
          id: notif.id,
          type: notif.type,
          title: notif.title,
          message: notif.message,
          notifiableType: notif.notifiableType,
          notifiableId: notif.notifiableId,
          data: notif.data,
          readAt: DateTime.now(), // Mark as read
          createdAt: notif.createdAt,
          updatedAt: notif.updatedAt,
          humanTimestamp: notif.humanTimestamp,
        );
      }).toList();

      state = AsyncData(state.requireValue.copyWith(list: updatedList));
    }

    // Invalidate the unread count provider to refresh the UI
    ref.invalidate(unreadNotificationCountProvider);
  }
}
