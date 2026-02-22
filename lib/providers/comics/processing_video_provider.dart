import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/service/api_client_provider.dart';

JobStatus? _parseJobStatus(Object? raw) {
  if (raw is! String) return null;
  final normalized = raw.toLowerCase();
  for (final status in JobStatus.values) {
    if (status.name == normalized) {
      return status;
    }
  }
  return null;
}

List<dynamic> _extractQueue(dynamic data) {
  if (data is Map<String, dynamic>) {
    final inner = data['data'];
    if (inner is List) return inner;
    if (inner is Map<String, dynamic>) {
      return (inner['videos_in_queue'] as List?) ??
          (inner['videos_in_process'] as List?) ??
          (inner['queue'] as List?) ??
          const [];
    }
    return (data['videos_in_queue'] as List?) ??
        (data['videos_in_process'] as List?) ??
        (data['queue'] as List?) ??
        const [];
  }
  if (data is List) return data;
  return const [];
}

String? _readString(Map item, List<String> keys) {
  for (final key in keys) {
    final value = item[key];
    if (value is String && value.isNotEmpty) return value;
  }
  return null;
}

int? _readInt(Map item, List<String> keys) {
  for (final key in keys) {
    final value = item[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
  }
  return null;
}

final processingVideoDraftsProvider =
    FutureProvider.autoDispose<List<ComicDraftCompact>>((ref) async {
  final dio = ref.watch(apiClientProvider);
  final response =
      await dio.get('/api/v1/comics/video-queue/status', cancelToken: ref.cancelToken());
  final data = response.data;

  final queue = _extractQueue(data);

  if (queue.isEmpty) {
    return const <ComicDraftCompact>[];
  }

  return queue
      .whereType<Map>()
      .map(
        (item) => ComicDraftCompact(
          comicId: _readInt(item, const ['comic_id', 'id']),
          title: _readString(item, const ['title', 'comic_title', 'name']),
          coverUrl: _readString(item, const ['cover_url', 'coverUrl', 'cover']),
          pageCount: _readInt(item, const ['panels_count', 'page_count', 'pageCount']),
          status: _parseJobStatus(item['status'] ?? item['state']) ?? JobStatus.processing,
        ),
      )
      .toList();
});
