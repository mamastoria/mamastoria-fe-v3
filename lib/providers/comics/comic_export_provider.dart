import 'package:mama_story_flutter/core/exceptions/comic_export_exception.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/core/utils/riverpod.dart';
import 'package:mama_story_flutter/models/comics/comic_export.dart';
import 'package:mama_story_flutter/repositories/draft_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comic_export_provider.g.dart';

@Riverpod(retry: disableRetry)
Future<ComicExportData> comicExport(Ref ref, int id) async {
  final repo = ref.watch(draftRepositoryProvider);
  final exportedMedia = await repo.media(id, cancelToken: ref.cancelToken());

  final data = exportedMedia.data;

  if (data == null || [data.videoUrl, data.pdfUrl].any((value) => value == null)) {
    throw ComicExportException('Media sedang diproses, silahkan coba lagi nanti');
  }

  return data;
}
