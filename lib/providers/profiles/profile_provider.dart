import 'package:mama_story_flutter/core/extensions/cache_for_extension.dart';
import 'package:mama_story_flutter/core/extensions/cancel_token_extension.dart';
import 'package:mama_story_flutter/core/storages/profile_storage.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_provider.g.dart';

@riverpod
Future<ProfileData> profile(Ref ref) async {
  // Try to load from storage first
  final cachedProfile = await ProfileStorage.getProfile();
  if (cachedProfile != null) {
    // Return cached data immediately, but still fetch fresh data in background
    Future.microtask(() async {
      try {
        final repo = ref.read(profileRepositoryProvider);
        final response = await repo.getProfile(cancelToken: ref.cancelToken());
        final freshProfile = response.data;
        await ProfileStorage.setProfile(freshProfile);
      } catch (e) {
        // Silently fail background refresh
      }
    });
    return cachedProfile;
  }

  // No cache, fetch from API
  final repo = ref.watch(profileRepositoryProvider);
  final response = await repo.getProfile(cancelToken: ref.cancelToken());
  final user = response.data;

  // Save to storage
  if (user != null) {
    await ProfileStorage.setProfile(user);
    ref.cacheFor();
    return user;
  }

  throw Exception('Failed to load profile');
}
