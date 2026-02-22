import 'dart:async';

import 'package:mama_story_flutter/core/extensions/cache_for_extension.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'public_comic_detail_provider.g.dart';

@riverpod
class PublicComicDetailNotifier extends _$PublicComicDetailNotifier {
  @override
  Future<ComicDetail> build(int id) async {
    final repo = ref.watch(comicRepositoryProvider);

    // Use public endpoint that doesn't require authentication
    final comic = await repo.getPublicComic(id, cancelToken: ref.cancelToken());

    ref.cacheFor();

    if (comic.data == null) {
      throw Exception('Comic not found');
    }
    return comic.data!;
  }
}
