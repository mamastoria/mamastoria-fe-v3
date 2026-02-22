import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';

class EditComicMusicScreen extends StatelessWidget {
  const EditComicMusicScreen({super.key});

  static const Color _background = Color(0xFFFFC8D2);
  static const double _widthFactor = 0.9;
  static const double _heightFactor = 0.65;

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    final tx = TextTheme.of(context);
    final media = MediaQuery.of(context);

    return Column(
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: media.size.width * _widthFactor,
            height: media.size.width * _heightFactor,
            decoration: BoxDecoration(color: _background, borderRadius: BorderRadius.circular(4)),
          ),
        ),

        const Spacer(),

        Container(
          color: cs.surface,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.padding,
            vertical: AppSpacing.friend,
          ),
          child: Column(
            spacing: AppSpacing.stranger,
            children: [
              Text("Musik", style: tx.labelLarge),
              SizedBox(
                height: 80, // <-- crucial fix
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 10,
                  separatorBuilder: (context, index) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      child: Container(
                        width: 70,
                        decoration: BoxDecoration(
                          color: AppColors.shimmerBase,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
