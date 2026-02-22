import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/models/follows/follow_counts.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/repositories/follow_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'follow_provider.g.dart';

@riverpod
Future<FollowCounts> followCounts(Ref ref, int userId) async {
  final repo = ref.watch(followRepositoryProvider);
  final response = await repo.getFollowCounts(userId);
  if (response.data == null) {
    // return default or throw
    return const FollowCounts(followersCount: 0, followingCount: 0);
  }
  return response.data!;
}

@riverpod
Future<bool> isFollowing(Ref ref, int userId) async {
  final repo = ref.watch(followRepositoryProvider);
  final response = await repo.checkIsFollowing(userId);
  if (response.data == null) return false;
  return response.data!.isFollowing;
}

@riverpod
Future<List<ProfileData>> followersList(Ref ref, int userId) async {
  final repo = ref.watch(followRepositoryProvider);
  final response = await repo.getFollowers(userId);
  return response.data ?? [];
}

@riverpod
Future<List<ProfileData>> followingList(Ref ref, int userId) async {
  final repo = ref.watch(followRepositoryProvider);
  final response = await repo.getFollowing(userId);
  return response.data ?? [];
}

@riverpod
class FollowController extends _$FollowController {
  @override
  FutureOr<void> build() {}

  Future<void> toggleFollow(int userId, bool isCurrentlyFollowing) async {
    final repo = ref.read(followRepositoryProvider);
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      if (isCurrentlyFollowing) {
        await repo.unfollowUser(userId);
      } else {
        await repo.followUser(userId);
      }

      // Invalidate providers to refresh UI
      ref.invalidate(isFollowingProvider(userId));
      ref.invalidate(followCountsProvider(userId));
      ref.invalidate(followersListProvider(userId));

      // Also invalidate current user's following list and counts
      final currentUser = await ref.read(profileProvider.future);
      final currentUserId = currentUser.idUsers;
      if (currentUserId != null) {
        ref.invalidate(followingListProvider(currentUserId));
        ref.invalidate(followCountsProvider(currentUserId));
      }
    });
  }
}
