import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/utils/breakpoints_util.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class BoardingItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final String? ctaText;
  final Color? color;
  final Function()? onNext;

  const BoardingItem({
    super.key,
    this.title = '',
    this.subtitle = '',
    this.imagePath = 'assets/images/boarding-1.png',
    this.ctaText,
    this.color = AppColors.primary,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = BreakpointsUtil.of(context).is5XL;

    if (isDesktop) {
      return Container(
        color: color,
        child: SafeArea(
          child: SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.padding),
              child: Row(
                spacing: AppSpacing.stranger,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.all(Radius.circular(RadiusSize.x4l)),
                        image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
                      ),
                    ),
                  ),

                  Expanded(child: _buildSheet(context, isDesktop: isDesktop)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      color: color,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
                  ),
                ),
              ),
              _buildSheet(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSheet(BuildContext context, {bool isDesktop = false}) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isDesktop
            ? const BorderRadius.all(Radius.circular(RadiusSize.x4l))
            : const BorderRadius.only(
                topLeft: Radius.circular(RadiusSize.x4l),
                topRight: Radius.circular(32),
              ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: 60,
          left: 20,
          right: 20,
          bottom: isDesktop ? 48 : MediaQuery.of(context).padding.bottom + 24,
        ),
        child: Column(
          spacing: AppSpacing.stranger,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                spacing: AppSpacing.neighbor,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      height: isDesktop ? 1.25 : 1,
                      fontSize: isDesktop ? FontSize.xxxl : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: isDesktop ? FontSize.md : FontSize.sm,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: ButtonSize.lg,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(ctaText ?? t.commonNext),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
