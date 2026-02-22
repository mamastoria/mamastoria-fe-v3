import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts_data.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/models/services/pagination.dart';
import 'package:mama_story_flutter/repositories/draft_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';

part 'comic_drafts_provider.g.dart';

@riverpod
class ComicDrafts extends _$ComicDrafts {
  DraftRepository get _repo => ref.watch(draftRepositoryProvider);

  bool get _isAllowFetchNextPage =>
      state.value != null &&
      state.requireValue.hasMore &&
      !state.requireValue.isFetchingNextPage &&
      state.requireValue.nextPageError == null;

  @override
  Future<InfiniteQueryState<ComicDraftCompact>> build() async {
    try {
      final response = await _repo.list(
        cancelToken: ref.cancelToken(),
        perPage: 10,
      );

      return InfiniteQueryState(
        list: response.drafts,
        previousPagination: response.pagination,
      );
    } catch (e) {
      rethrow;
    }
  }

  FutureOr<void> loadNextPage() async {
    if (!_isAllowFetchNextPage) return null;

    state = AsyncData(state.requireValue.copyWith(isFetchingNextPage: true, nextPageError: null));

    final nextPage = (state.requireValue.previousPagination?.currentPage ?? 1) + 1;

    try {
      final response = await _repo.list(
        page: nextPage,
        cancelToken: ref.cancelToken(),
        perPage: 10,
      );

      state = AsyncData(
        InfiniteQueryState(
          isFetchingNextPage: false,
          list: [...state.requireValue.list, ...response.drafts],
          previousPagination: response.pagination,
        ),
      );
    } catch (e) {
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
Future<ComicDraftsData> fetchComicDrafts(Ref ref) async {
  final drafts = ref.watch(draftRepositoryProvider);
  final response = await drafts.list(cancelToken: ref.cancelToken());
  return response;
}

@riverpod
FutureOr<ComicDraft?> comicDraft(Ref ref, int comicId) async {
  try {
    final dio = ref.watch(apiClientProvider);
    final response = await dio.get<dynamic>(
      '/api/v1/comics/$comicId/draft/status',
      cancelToken: ref.cancelToken(),
    );

    // Handle different response structures
    var draftJson = <String, dynamic>{};

    if (response.data is Map<String, dynamic>) {
      final data = response.data as Map<String, dynamic>;
      draftJson = (data['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    }

    // Normalize status values to match JobStatus's SCREAMING_SNAKE encoding.
    final normalizedStatus = _normalizeJobStatus(draftJson['status']);
    if (normalizedStatus != null) {
      draftJson['status'] = normalizedStatus;
    }

    // Map draft_job_status to status if needed (and normalize it too).
    if (draftJson['status'] == null && draftJson['draft_job_status'] != null) {
      draftJson['status'] = _normalizeJobStatus(draftJson['draft_job_status']);
    }

    final draft = draftJson.isNotEmpty ? ComicDraft.fromJson(draftJson) : null;

    if (draft == null) {
      return ComicDraft(comicId: comicId, status: JobStatus.processing);
    }

    var resolvedStatus = draft.status ?? JobStatus.processing;
    final hasPanels = draft.panels?.isNotEmpty == true;
    if (hasPanels &&
        (resolvedStatus == JobStatus.processing || resolvedStatus == JobStatus.rendering)) {
      resolvedStatus = JobStatus.scriptReady;
    }

    return draft.copyWith(status: resolvedStatus, isDone: resolvedStatus == JobStatus.scriptReady);
  } catch (e) {
    // Swallow expected cancellation noise from rapid re-fetches
    return ComicDraft(comicId: comicId, status: JobStatus.processing);
  }
}

String? _normalizeJobStatus(dynamic raw) {
  if (raw is! String || raw.trim().isEmpty) return null;
  final cleaned = raw.trim().replaceAll('-', '_').replaceAll(' ', '_');
  final snake = cleaned.replaceAllMapped(
    RegExp(r'([a-z0-9])([A-Z])'),
    (match) => '${match.group(1)}_${match.group(2)}',
  );
  return snake.toUpperCase();
}

