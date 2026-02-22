import 'dart:async';

import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/core/utils/error_logger.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comics_provider.g.dart';

@riverpod
class ComicsNotifier extends _$ComicsNotifier {
  ComicRepository get _repo => ref.watch(comicRepositoryProvider);
  late ComicsQuery? _query;
  late String _route;

  bool get _isAllowFetchNextPage =>
      state.value != null &&
      state.requireValue.hasMore &&
      !state.requireValue.isFetchingNextPage &&
      state.requireValue.nextPageError == null;

  @override
  Future<InfiniteQueryState<Comic>> build({ComicsQuery? query, String route = 'comics'}) async {
    _query = query;
    _route = route;
    try {
      final response = await _repo.getComics(
        route: route,
        query: query,
        perPage: 10,
        cancelToken: ref.cancelToken(),
      );

      return InfiniteQueryState(list: response.comics, previousPagination: response.pagination);
    } catch (e) {
      // Re-throw error to be handled by UI (Riverpod AsyncError)
      rethrow;
    }
  }

  FutureOr<void> loadNextPage() async {
    if (!_isAllowFetchNextPage) return null;

    state = AsyncData(state.requireValue.copyWith(isFetchingNextPage: true, nextPageError: null));

    final nextPage = (state.requireValue.previousPagination?.currentPage ?? 1) + 1;

    try {
      final prev = await _repo.getComics(
        page: nextPage,
        route: _route,
        query: _query,
        perPage: 10,
        cancelToken: ref.cancelToken(),
      );

      state = AsyncData(
        InfiniteQueryState(
          isFetchingNextPage: false,
          list: [...state.requireValue.list, ...prev.comics],
          previousPagination: prev.pagination,
        ),
      );
    } catch (e, stack) {
      ErrorLogger.logError('Failed to load next page of comics', e, stack, 'ComicsNotifier');

      state = AsyncData(
        state.requireValue.copyWith(isFetchingNextPage: false, nextPageError: e.toString()),
      );
    }
  }

  void retryLoadNextPage() {
    state = AsyncData(state.requireValue.copyWith(nextPageError: null));
    loadNextPage();
  }
}

@riverpod
class ComicsQueryNotifier extends _$ComicsQueryNotifier {
  @override
  ComicsQuery build() => const ComicsQuery();

  void replace(ComicsQuery query) => state = query;
}
