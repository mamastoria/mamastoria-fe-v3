import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 20),
      color: theme.colorScheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Consumer(
            builder: (context, ref, child) {
              final asyncProfile = ref.watch(profileProvider);

              return asyncProfile.maybeWhen(
                data: (profile) => Text(
                  "Halo, ${profile.fullName?.split(" ").first}",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: FontSize.base,
                    color: theme.colorScheme.surface,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                loading: () => AppShimmer(
                  child: Skeleton(
                    height: FontSize.base,
                    width: 120,
                    color: AppColors.shimmerBase.withValues(alpha: 0.3),
                  ),
                ),
                orElse: () => const SizedBox.shrink(),
                skipLoadingOnRefresh: false,
              );
            },
          ),
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxWidth: 285),
            child: Text(
              t.homeGreeting,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.surface,
                fontWeight: FontWeight.bold,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
