import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/repositories/comic_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'comic_panels_provider.g.dart';

@riverpod
class ComicPanels extends _$ComicPanels {
  @override
  Future<List<ComicPanel>> build(int comicId) async {
    final repo = ref.watch(comicRepositoryProvider);
    final response = await repo.getPanels(comicId, cancelToken: ref.cancelToken());
    // Extract panels list from ComicPanels object
    return response.data?.panels ?? [];
  }
}
