import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';

class ComicDetailHeaderCoverSkeleton extends StatelessWidget {
  const ComicDetailHeaderCoverSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Cover Image Placeholder
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const Skeleton(height: 236, width: 160),
          ),

          const SizedBox(width: AppSpacing.neighbor),

          // Right Column
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(height: 24, width: 180), // Title
                SizedBox(height: AppSpacing.sibling),
                Skeleton(height: 16, width: 120), // Author
                SizedBox(height: AppSpacing.sibling),
                Wrap(
                  runSpacing: AppSpacing.sibling,
                  children: [
                    Skeleton(height: 14, width: 100),
                    SizedBox(width: 8),
                    Skeleton(height: 14, width: 40),
                  ],
                ),
                SizedBox(height: AppSpacing.sibling),
                Skeleton(height: 14, width: 140), // Genre
                SizedBox(height: AppSpacing.sibling),
                Skeleton(height: 14, width: 100), // Page count
                SizedBox(height: AppSpacing.family),
                Column(
                  spacing: AppSpacing.family,
                  children: [
                    Skeleton(height: 32, width: double.infinity), // Baca button
                    Skeleton(height: 32, width: double.infinity), // Tonton button
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
