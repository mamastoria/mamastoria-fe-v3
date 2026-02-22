import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/providers/subscription/subscription_plans_provider.dart';
import 'package:mama_story_flutter/widgets/organisms/subscription_plan_card.dart';
import 'package:mama_story_flutter/widgets/organisms/subscription_plan_card_skeleton.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class GetPremiumScreen extends StatefulWidget {
  const GetPremiumScreen({super.key});

  @override
  State<GetPremiumScreen> createState() => _GetPremiumScreenState();
}

class _GetPremiumScreenState extends State<GetPremiumScreen> {
  static const List<List<Color>> _gradients = [
    [Color(0xFFF54B73), Color(0xFFC17BFE)],
    [Color(0xFFF9D905), Color(0xFF016E4D)],
    [Color(0xFF58B5F8), Color(0xFF0ED630)],
  ];

  static const List<Color> _colors = [
    AppColors.secondary,
    AppColors.quarternary,
    AppColors.primary,
  ];

  static const List<Color> _textColors = [
    AppColors.secondary60,
    AppColors.quarternary60,
    AppColors.primary70,
  ];

  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    final textTheme = theme.textTheme;

    return Scaffold(
      body: Stack(
        children: [
          // Background Decor
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.05),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Custom App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.friend,
                    vertical: AppSpacing.family,
                  ),
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(PhosphorIconsBold.x, color: AppColors.neutral),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      shadowColor: Colors.black.withOpacity(0.1),
                      elevation: 2,
                    ),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Heading Section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  "PREMIUM",
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                t.getPremiumTitle,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.neutral,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                t.getPremiumSubtitle,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: AppColors.neutral50,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Package Selection Label
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                          child: Text(
                            t.topUpSelectPackageTitle,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.neutral,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // PageView
                        SizedBox(
                          height: 480,
                          child: Consumer(
                            builder: (context, ref, child) {
                              final plans = ref.watch(subscriptionPlansProvider);

                              return plans.when(
                                data: (data) => Column(
                                  children: [
                                    Expanded(
                                      child: PageView.builder(
                                        controller: _pageController,
                                        itemCount: data.list.length,
                                        itemBuilder: (context, index) {
                                          final plan = data.list[index];
                                          final colorIndex = index % _colors.length;

                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.friend,
                                            ),
                                            child: SubscriptionPlanCard(
                                              plan: plan,
                                              gradientColors: _gradients[colorIndex],
                                              color: _colors[colorIndex],
                                              textColor: _textColors[colorIndex],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    SmoothPageIndicator(
                                      controller: _pageController,
                                      count: data.list.length,
                                      effect: const ExpandingDotsEffect(
                                        dotWidth: 8,
                                        dotHeight: 8,
                                        spacing: 6,
                                        expansionFactor: 3,
                                        activeDotColor: AppColors.primary,
                                        dotColor: AppColors.neutral10,
                                      ),
                                    ),
                                  ],
                                ),
                                error: (err, st) => Center(child: Text("Error: $err")),
                                loading: () => const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                                  child: SubscriptionPlanCardSkeleton(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
