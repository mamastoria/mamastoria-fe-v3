import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';

class SingleComicDraftSkeleton extends StatelessWidget {
  const SingleComicDraftSkeleton({super.key});

  static const double coverSize = 70;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Row(
      children: [
        Expanded(
          child: Row(
            spacing: AppSpacing.friend,
            mainAxisSize: MainAxisSize.max,
            children: [
              Skeleton(height: coverSize, width: coverSize, radius: 8),

              Expanded(
                child: Column(
                  spacing: AppSpacing.family / 2,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Skeleton(height: 14, width: 180),
                    Skeleton(height: 12, width: 120),
                    Skeleton(height: 12, width: 80),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Skeleton(width: 24, height: 24, radius: 12),
      ],
    ),
  );
}
