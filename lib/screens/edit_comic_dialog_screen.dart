import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';

class EditComicDialogScreen extends StatelessWidget {
  const EditComicDialogScreen({super.key});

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
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.family,
            children: [
              Text("Ubah Dialog", style: tx.titleMedium?.copyWith(color: cs.onSurfaceVariant)),
              TextField(
                maxLines: 4,
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.primary),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AppColors.primary),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  focusColor: AppColors.primary,
                  filled: true,
                  fillColor: AppColors.primary10,
                  hint: const Text("Ketik atau ceritakan dialog disini"),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.padding,
                    vertical: AppSpacing.friend,
                  ),
                ),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  onPressed: () {},
                  child: const ButtonProgressIndicator(loading: false, child: Text("Terapkan")),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
