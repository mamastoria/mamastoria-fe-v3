import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/repositories/draft_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'review_comic_draft_provider.g.dart';

final draftPanelsMutation = Mutation();

@riverpod
Future<ComicPanels> draftPanels(Ref ref, int id) async {
  final repo = ref.watch(draftRepositoryProvider);
  final panels = await repo.panels(id, cancelToken: ref.cancelToken());
  if (panels.data == null) {
    throw Exception('Failed to load panels');
  }
  return panels.data!;
}
