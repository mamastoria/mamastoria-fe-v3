import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';

import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class PostLoginOnboardingScreen extends ConsumerStatefulWidget {
  const PostLoginOnboardingScreen({super.key});

  @override
  ConsumerState<PostLoginOnboardingScreen> createState() => _PostLoginOnboardingScreenState();
}

class _PostLoginOnboardingScreenState extends ConsumerState<PostLoginOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  double get createCost => CreditService.getCreditRequirement('create_comic');
  double get readCost => CreditService.getCreditRequirement('read');
  double get pdfCost => CreditService.getCreditRequirement('download_pdf');
  double get mp4Cost => CreditService.getCreditRequirement('download_mp4');
  double get videoCost => CreditService.getCreditRequirement('create_video');
  double get printHdCost => CreditService.getCreditRequirement('print_hd');
  double get watermarkCost => CreditService.getCreditRequirement('remove_watermark');
  double get souvenirCost => CreditService.getCreditRequirement('request_comic');

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    try {
      debugPrint('Finishing onboarding...');

      // Show loading indicator
      if (mounted) {
        final t = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.commonSavingPreferences), duration: const Duration(seconds: 1)),
        );
      }

      await ref.read(authProvider.notifier).setPostLoginOnboardingShown();
      debugPrint('Onboarding marked as shown');

      if (mounted) {
        debugPrint('Navigating to home...');
        const HomeRoute().go(context);
      }
    } catch (e) {
      debugPrint('Error finishing onboarding: $e');
      if (mounted) {
        final t = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${t.commonError}$e'), backgroundColor: Colors.red));
      }
    }
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              )
            : null,
        actions: [TextButton(onPressed: _finishOnboarding, child: Text(t.commonSkip))],
      ),
      body: Column(
        children: [
          // Page indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
            child: Row(
              children: List.generate(
                3,
                (index) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 4,
                    decoration: BoxDecoration(
                      color: index == _currentPage ? AppColors.primary : AppColors.neutral10,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.stranger),
          // PageView
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (page) {
                setState(() {
                  _currentPage = page;
                });
              },
              children: [
                _buildCommissionSlide(theme),
                _buildTokenUsageSlide(theme),
                _buildTokenPackagesSlide(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommissionSlide(ThemeData theme) {
    final t = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          // Headline
          Text(
            t.onboardingEarnTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.foreground,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 8),
          // Subheadline
          Text(
            t.onboardingEarnSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.neutral50),
          ),
          const SizedBox(height: 24),

          // Compact List Items - 5 Cards
          _buildCompactBenefitItem(
            icon: PhosphorIconsBold.checkCircle,
            title: t.onboardingInviteFriends,
            amount: t.onboardingInviteCommission,
            showCoinIcon: true,
          ),
          const SizedBox(height: 12),
          _buildCompactBenefitItem(
            icon: PhosphorIconsBold.checkCircle,
            title: t.onboardingReadDownloadPrint,
            amount: t.onboardingReadCommission,
            showCoinIcon: true,
          ),
          const SizedBox(height: 12),
          _buildCompactBenefitItem(
            icon: PhosphorIconsBold.checkCircle,
            title: t.onboardingTrendingContent,
            amount: t.onboardingTrendingBonus,
            showCoinIcon: true,
          ),
          const SizedBox(height: 12),
          _buildCompactBenefitItem(
            icon: PhosphorIconsBold.checkCircle,
            title: t.onboardingDailyMissions,
            amount: t.onboardingMissionBonus,
            showCoinIcon: true,
          ),
          const SizedBox(height: 12),
          _buildCompactBenefitItem(
            icon: PhosphorIconsBold.checkCircle,
            title: t.onboardingFastWithdrawal,
            amount: t.onboardingMinWithdrawal,
            showCoinIcon: true,
          ),

          const SizedBox(height: 40),
          // CTA Button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _nextPage,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                t.commonContinue,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactBenefitItem({
    required IconData icon,
    required String title,
    required String amount,
    bool showCoinIcon = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary5,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (showCoinIcon) ...[
                      Icon(PhosphorIconsBold.coins, color: AppColors.primary, size: 14),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      amount,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTokenPackagesSlide(ThemeData theme) {
    final t = AppLocalizations.of(context)!;
    // Packages data: name, tokens, description, isHighlighted
    final packages = [
      ('Basic', 20, t.onboardingPackageBeginner, false),
      ('Standard', 50, t.onboardingPackageBestSeller, true),
      ('Premium', 100, t.onboardingPackageSave, false),
      ('Business', 200, t.onboardingPackageProfessional, false),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // Headline
          Text(
            t.onboardingTokenPackagesTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.foreground,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          // Subheadline
          Text(
            t.onboardingTokenPackagesSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.neutral50),
          ),
          const SizedBox(height: 20),

          // Compact List Items
          Column(
            spacing: 12,
            children: packages.map((package) {
              final (name, tokens, description, isHighlighted) = package;
              return _buildCompactTokenPackageCard(
                name: name,
                tokens: tokens,
                description: description,
                isHighlighted: isHighlighted,
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
          // CTA Button diposisikan lebih tinggi agar tidak perlu scroll jauh
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _finishOnboarding,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                t.onboardingStartNow,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 14),
          // Info box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary5,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(PhosphorIconsBold.info, color: AppColors.primary, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.onboardingTokenInfo,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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

  Widget _buildCompactTokenPackageCard({
    required String name,
    required int tokens,
    required String description,
    required bool isHighlighted,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlighted ? AppColors.primary5 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlighted ? AppColors.primary : AppColors.neutral10,
          width: isHighlighted ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isHighlighted ? AppColors.primary : AppColors.primary5,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              PhosphorIconsBold.coins,
              color: isHighlighted ? Colors.white : AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isHighlighted ? AppColors.primary : AppColors.foreground,
                      ),
                    ),
                    if (isHighlighted) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '⭐ ${AppLocalizations.of(context)!.onboardingPopular}',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(PhosphorIconsBold.coins, color: AppColors.primary, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${CreditService.formatCredit(tokens.toDouble())} Token',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(description, style: TextStyle(fontSize: 11, color: AppColors.neutral50)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTokenUsageSlide(ThemeData theme) {
    final t = AppLocalizations.of(context)!;
    // Debug: Print all cost values
    debugPrint('=== TOKEN COSTS DEBUG ===');
    debugPrint('createCost: $createCost');
    debugPrint('readCost: $readCost');
    debugPrint('pdfCost: $pdfCost');
    debugPrint('mp4Cost: $mp4Cost');
    debugPrint('printHdCost: $printHdCost');
    debugPrint('watermarkCost: $watermarkCost');
    debugPrint('souvenirCost: $souvenirCost');

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // Headline
          Text(
            t.onboardingTokenUsageTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.foreground,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          // Subheadline
          Text(
            t.onboardingTokenUsageSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.neutral50),
          ),
          const SizedBox(height: 24),

          // Token cost items - Grid for compactness
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.neutral10),
            ),
            child: Column(
              children: [
                _TokenCostItem(icon: PhosphorIconsBold.plus, title: t.onboardingCreateComic, cost: createCost),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _TokenCostItem(
                  icon: PhosphorIconsBold.eye,
                  title: t.onboardingReadWatch,
                  cost: readCost,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _TokenCostItem(icon: PhosphorIconsBold.filmSlate, title: t.onboardingCreateVideo, cost: videoCost),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _TokenCostItem(icon: PhosphorIconsBold.filePdf, title: t.onboardingDownloadPdf, cost: pdfCost),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _TokenCostItem(
                  icon: PhosphorIconsBold.videoCamera,
                  title: t.onboardingDownloadMp4,
                  cost: mp4Cost,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _TokenCostItem(
                  icon: PhosphorIconsBold.printer,
                  title: t.onboardingPrintHd,
                  cost: printHdCost,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _TokenCostItem(
                  icon: PhosphorIconsBold.eraser,
                  title: t.onboardingRemoveWatermark,
                  cost: watermarkCost,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _TokenCostItem(
                  icon: PhosphorIconsBold.package,
                  title: t.onboardingPrintSouvenir,
                  cost: souvenirCost,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Info box
          Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.neutral50, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t.onboardingAutoDeduct,
                  style: TextStyle(color: AppColors.neutral50, fontSize: 12),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          // CTA Button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _nextPage,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                t.commonContinue,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget to display token cost for each activity
class _TokenCostItem extends StatelessWidget {
  const _TokenCostItem({required this.icon, required this.title, required this.cost});

  final IconData icon;
  final String title;
  final double cost;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.foreground,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary5,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(PhosphorIconsBold.coins, color: AppColors.primary, size: 12),
                const SizedBox(width: 4),
                Text(
                  CreditService.formatCredit(cost),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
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
