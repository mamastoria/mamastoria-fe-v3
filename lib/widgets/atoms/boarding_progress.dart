import 'package:flutter/material.dart';

class BoardingProgress extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  const BoardingProgress({super.key, this.progress = 0});

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.1, 1.0);
    final theme = Theme.of(context);

    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 4,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withAlpha(128),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: clampedProgress),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          builder: (context, double progress, child) {
            return FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                width: double.infinity,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withAlpha(200),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
