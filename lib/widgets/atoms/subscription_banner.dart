import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class SubscriptionBanner extends StatelessWidget {
  const SubscriptionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cs = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return GestureDetector(
      onTap: () => const GetPremiumRoute().push(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: const BoxDecoration(color: AppColors.secondary50),
          width: double.infinity,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 40,
                  right: AppSpacing.friend,
                  top: 8,
                  bottom: 8,
                ),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        "${t.bannerSubscriptionTitle} :",
                        style: textTheme.headlineSmall?.copyWith(
                          color: cs.surface,
                          fontSize: FontSize.sm,
                          letterSpacing: 0.25,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: AppSpacing.friend,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary60,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          "1 USD - ${t.commonSeeMore}",
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: FontSize.xs,
                            fontWeight: FontWeight.bold,
                            color: cs.surface,
                            letterSpacing: 0.25,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Positioned(left: -35, top: -40, child: _buildCircle(width: 67, height: 67)),
              Positioned(right: -50, bottom: -78, child: _buildCircle(width: 133, height: 133)),
            ],
          ),
        ),
      ),
    );
  }

  Container _buildCircle({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.tertiary),
    );
  }
}
