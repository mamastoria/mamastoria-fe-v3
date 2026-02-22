import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/models/comics/comic_story_summary.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/repositories/generate_comic_repository.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generate_comic_provider.g.dart';

@riverpod
class GenerateComicNotifier extends _$GenerateComicNotifier {
  GenerateComicRepository get _repo => ref.read(generateComicRepositoryProvider);

  @override
  ComicStorySummaryData build() => throw UnimplementedError("Notifier Only");

  // Mutation
  static final editMutation = Mutation();
  static final transcribeMutation = Mutation<TranscribeStoryIdeaData>();

  Future<void> generateComic(int id) async {
    // Keep provider alive during async operation
    final link = ref.keepAlive();
    try {
      // 1. Trigger AI Generation
      await _repo.generateComic(id);

      // 2. Deduct Credit (1 Token)
      final cost = CreditService.getCreditRequirement('create_comic');
      final profileRepo = ref.read(profileRepositoryProvider);
      await ref
          .read(authProvider.notifier)
          .updateCredit(
            amount: cost,
            description: 'Generate Comic AI (ID: $id)',
            repo: profileRepo,
            type: 'subtract',
          );

      // 3. Refresh State
      ref.invalidate(comicDraftsProvider);
      // refreshUserProfile is already called inside updateCredit, but we can call it again to be safe
      await ref.read(authProvider.notifier).refreshUserProfile();
    } catch (e) {
      rethrow;
    } finally {
      link.close();
    }
  }
}
