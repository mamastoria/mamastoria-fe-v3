import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/providers/referral/referral_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  void _handleCopy(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    final t = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t.referralCodeCopied),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  AsyncValue<String?> _selectReferralCodeId(AsyncValue<ProfileData> profile) =>
      profile.whenData((data) => data.referralCodeId);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    final asyncReferralCode = ref.watch(profileProvider.select(_selectReferralCodeId));
    final referralListAsync = ref.watch(referralListProvider);

    return Scaffold(
      backgroundColor: AppColors.neutral10.withOpacity(0.3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(PhosphorIconsRegular.arrowLeft, color: AppColors.neutral70, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          t.referralTitle,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.neutral70,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(PhosphorIconsBold.arrowClockwise, color: AppColors.primary, size: 24),
            onPressed: () {
              ref.invalidate(profileProvider);
              ref.invalidate(referralListProvider);
            },
            tooltip: "Refresh",
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kode Referral Section
            Text(
              t.referralCodeTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.neutral70,
              ),
            ),
            const SizedBox(height: 16),

            // Referral Code Card
            asyncReferralCode.maybeWhen(
              data: (code) {
                final displayCode = code ?? '-';
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.neutral10, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        displayCode,
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          color: AppColors.neutral70,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary10,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: code == null ? null : () => _handleCopy(context, code),
                          icon: Icon(PhosphorIconsBold.copy, color: AppColors.primary70),
                          tooltip: "Salin Kode",
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const AppShimmer(child: Skeleton(height: 80, width: double.infinity)),
              orElse: () => const SizedBox.shrink(),
            ),

            const SizedBox(height: 12),

            // Helper Text
            Text(
              t.referralInvite,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.primary70,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 32),

            // Raih Cuan Section Header
            Text(
              t.referralEarningTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.neutral70,
              ),
            ),

            const SizedBox(height: 16),

            // 5 Cards
            _buildEarningCard(
              icon: PhosphorIconsBold.handshake,
              iconColor: AppColors.primary,
              title: '🤝 ${t.referralInviteFriendsAction}',
              subtitle: '💰 ${t.referralCommissionReward}',
              bgColor: AppColors.primary10,
              textTheme: textTheme,
            ),
            const SizedBox(height: 12),

            const SizedBox(height: 32),

            // Daftar Teman Section
            Text(
              t.referralFriendsList,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.neutral70,
              ),
            ),

            const SizedBox(height: 16),

            // Friends List
            referralListAsync.when(
              data: (users) {
                if (users.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.primary10,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            PhosphorIconsBold.usersThree,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          t.referralNoFriends,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.neutral50,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final referral = users[index];
                    final user = referral.referredUser;

                    if (user == null) return const SizedBox.shrink();

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.neutral10, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Avatar
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [AppColors.primary, AppColors.primary60],
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              (user.fullName ?? "User")
                                  .trim()
                                  .split(' ')
                                  .map((l) => l.isNotEmpty ? l[0] : '')
                                  .take(2)
                                  .join()
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // User Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.fullName ?? "User",
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.neutral70,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.email ?? user.phoneNumber ?? "-",
                                  style: textTheme.bodySmall?.copyWith(color: AppColors.neutral50),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              error: (err, stack) => Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    t.referralLoadError,
                    style: textTheme.bodyMedium?.copyWith(color: AppColors.secondary),
                  ),
                ),
              ),
              loading: () => ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, __) =>
                    const AppShimmer(child: Skeleton(height: 80, width: double.infinity)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Color bgColor,
    required TextTheme textTheme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral10, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.neutral70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.neutral50,
                    fontWeight: FontWeight.w500,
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
