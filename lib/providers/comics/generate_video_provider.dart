import 'package:flutter/material.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/repositories/generate_comic_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generate_video_provider.g.dart';

@Riverpod(keepAlive: true)
class GenerateVideoController extends _$GenerateVideoController {
  @override
  FutureOr<void> build() {
    // Keep provider alive during async operations
  }

  Future<void> generate(int comicId, {required BuildContext context}) async {
    state = const AsyncLoading();

    // Get current user from auth
    final authState = ref.read(authProvider).asData?.value;
    final user = authState?.user;

    if (user == null) {
      state = AsyncError('User tidak ditemukan', StackTrace.current);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anda harus login terlebih dahulu'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // Proceed with video generation
    state = await AsyncValue.guard(() async {
      // Backend queues the video; credits are deducted in the worker after video finishes
      final repo = ref.read(generateComicRepositoryProvider);
      await repo.generateVideo(comicId);

      // Refresh user profile in case balance changes later (worker debit)
      ref.read(authProvider.notifier).refreshUserProfile();
    });
  }
}
