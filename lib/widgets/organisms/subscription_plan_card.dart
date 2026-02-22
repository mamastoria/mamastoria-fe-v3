import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/subscription/subscription_plans.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class SubscriptionPlanCard extends StatelessWidget {
  const SubscriptionPlanCard({
    super.key,
    required this.plan,
    required this.gradientColors,
    required this.color,
    required this.textColor,
  });

  final SubscriptionPlan plan;
  final List<Color> gradientColors;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final displayPrice = (plan.price ?? 0) == 16500 ? "3.7 USD" : t.formatCurrency(plan.price ?? 0);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(21),
        ),
        child: Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(displayPrice, style: textTheme.headlineSmall),
                Text(
                  t.commonMonthShort,
                  style: textTheme.labelMedium?.copyWith(color: AppColors.neutral30),
                ),

                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: const Icon(PhosphorIconsFill.rocketLaunch, color: Colors.white, size: 24),
                ),
              ],
            ),
            Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${plan.name}",
                  style: textTheme.labelLarge?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (plan.description != null)
                  Text(
                    "${plan.description}",
                    style: textTheme.bodySmall?.copyWith(color: AppColors.neutral50),
                  ),
              ],
            ),

            const Divider(height: 24),

            Expanded(
              child: Column(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.commonYouGet,
                    style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(children: _buildBenefits(context, iconColor: color)),
                  ),
                ],
              ),
            ),

            SizedBox(
              height: 54,
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: color,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                onPressed: () {
                  TopUpRoute(selectedPackageId: plan.id).push(context);
                },
                child: Text(
                  t.commonSubscribePlan(plan.name ?? ""),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildBenefits(BuildContext context, {required Color iconColor}) {
    final t = AppLocalizations.of(context)!;

    // Logic for determining benefits based on package size or ID
    // Package 1: Basic
    // Package 2: Standard
    // Package 3: Premium
    // Package 4: Business

    final List<String> commonBenefits = [
      t.subscriptionBenefitFullAccess,
      t.subscriptionBenefitPriorityRender,
      t.subscriptionBenefitHighQuality,
    ];

    if ((plan.publishQuota ?? 0) >= 100) {
      commonBenefits.add(t.subscriptionBenefitNoWatermark);
      commonBenefits.add(t.subscriptionBenefitIncomeOpportunity);
    }

    return commonBenefits
        .map((benefit) => _buildFeature(text: benefit, iconColor: iconColor))
        .toList();
  }

  Padding _buildFeature({required String text, required Color iconColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        spacing: 12,
        children: [
          Icon(PhosphorIconsFill.checkCircle, size: 20, color: iconColor),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.neutral,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
