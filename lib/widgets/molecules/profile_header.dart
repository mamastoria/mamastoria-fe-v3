import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/providers/follows/follow_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key, this.actions = const []});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final asyncProfile = ref.watch(profileProvider);

    return Container(
      child: asyncProfile.when(
        data: (profile) {
          return Row(
            spacing: AppSpacing.friend,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors
                    .primaries[(profile.fullName ?? "User").hashCode % Colors.primaries.length],
                backgroundImage: profile.profilePhotoPath != null
                    ? NetworkImage(profile.profilePhotoPath!)
                    : null,
                child: profile.profilePhotoPath == null
                    ? Text(
                        (profile.fullName ?? "User")
                            .trim()
                            .split(' ')
                            .map((l) => l.isNotEmpty ? l[0] : '')
                            .take(2)
                            .join()
                            .toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName ?? "User",
                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (profile.idUsers != null) _FollowCountDisplay(userId: profile.idUsers!),
                  ],
                ),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          );
        },
        error: (error, stack) {
          return Row(
            spacing: AppSpacing.friend,
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.onSurfaceVariant,
                radius: 24,
                child: Icon(
                  PhosphorIconsRegular.user,
                  size: 24,
                  color: theme.colorScheme.onInverseSurface,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)?.errorGeneralTitle ?? "Error loading profile",
                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      AppLocalizations.of(context)?.commonRetry ?? "Tap to retry",
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          );
        },
        loading: skeleton,
      ),
    );
  }

  static Widget skeleton() => const AppShimmer(
    child: Row(
      children: [
        Skeleton(
          height: 48,
          width: 48,
          radius: 9999, // circular avatar
        ),
        SizedBox(width: AppSpacing.friend),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Skeleton(height: 16, width: 120), // name placeholder
            SizedBox(height: 8),
            Skeleton(height: 14, width: 80), // plan placeholder
          ],
        ),
        Spacer(),
        Skeleton(height: 32, width: 80), // action placeholder
      ],
    ),
  );
}

class _FollowCountDisplay extends ConsumerWidget {
  const _FollowCountDisplay({required this.userId});
  final int userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCounts = ref.watch(followCountsProvider(userId));
    final theme = Theme.of(context);

    // Ambil nilai count, default 0 jika belum load
    final followers = asyncCounts.value?.followersCount ?? 0;
    final following = asyncCounts.value?.followingCount ?? 0;

    return InkWell(
      onTap: () => FollowListRoute(userId: userId).push(context),
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(PhosphorIconsRegular.users, size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              AppLocalizations.of(context)?.profileFollowersCount(followers) ?? "$followers Followers",
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              PhosphorIconsRegular.userCheck,
              size: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              AppLocalizations.of(context)?.profileFollowingCount(following) ?? "$following Following",
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
