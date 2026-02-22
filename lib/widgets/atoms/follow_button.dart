import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/providers/follows/follow_provider.dart';

class FollowButton extends ConsumerWidget {
  const FollowButton({super.key, required this.targetUserId});

  final int targetUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncIsFollowing = ref.watch(isFollowingProvider(targetUserId));
    final followController = ref.watch(followControllerProvider);

    return asyncIsFollowing.when(
      data: (isFollowing) {
        final isPending = followController.isLoading;

        return SizedBox(
          height: 28,
          child: isFollowing || isPending
              ? OutlinedButton(
                  // Disable button when already following or when pending
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: const Text("Mengikuti"),
                )
              : FilledButton(
                  onPressed: () =>
                      ref.read(followControllerProvider.notifier).toggleFollow(targetUserId, false),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: const Text("Ikuti Saya"),
                ),
        );
      },
      loading: () =>
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
