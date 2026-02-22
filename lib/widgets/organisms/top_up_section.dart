import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/subscription/subscription_plans.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/providers/subscription/subscription_packages_provider.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/repositories/subscription_repository.dart';

import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/repositories/commission_repository.dart';
import 'package:mama_story_flutter/repositories/payment_transaction_repository.dart';
import 'package:mama_story_flutter/core/constants/monetization_constants.dart';
import 'package:mama_story_flutter/core/utils/payment_calculations.dart';
import 'package:mama_story_flutter/widgets/molecules/payment_webview_dialog.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class TopUpSection extends ConsumerStatefulWidget {
  final VoidCallback? onSuccess;
  final int? selectedPackageId;

  const TopUpSection({super.key, this.onSuccess, this.selectedPackageId});

  @override
  ConsumerState<TopUpSection> createState() => _TopUpSectionState();
}

class _TopUpSectionState extends ConsumerState<TopUpSection> {
  int? _selectedPackageIndex;
  // removed _usdRate which was static const double _usdRate = 16500;

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  // Calculation methods moved to PaymentCalculations logic

  Future<void> _handlePurchase(BuildContext context, SubscriptionPlan selectedPackage) async {
    final t = AppLocalizations.of(context)!;
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.commonPaymentProcessing), duration: const Duration(seconds: 1)),
      );

      final payload = {
        "packageId": selectedPackage.id,
        "package_id": selectedPackage.id,
        "slug": selectedPackage.slug,
        "package_name": selectedPackage.name ?? "${selectedPackage.publishQuota} Token",
        "packageName": selectedPackage.name ?? "${selectedPackage.publishQuota} Token",
        "name": selectedPackage.name ?? "${selectedPackage.publishQuota} Token",
        "amount": selectedPackage.price,
        "payment_method": "DOKU",
        "paymentMethod": "DOKU",
      };
      debugPrint("Sending purchase payload: $payload");

      final repo = ref.read(subscriptionRepositoryProvider);
      final response = await repo.purchase(payload);

      final data = response.data;
      if (data == null) throw Exception("No data returned from payment request");

      final paymentUrl = data.paymentUrl;
      final invoiceNumber = data.invoiceNumber;

      if (paymentUrl != null && invoiceNumber != null && context.mounted) {
        // Use Dialog as requested by user
        final result = await PaymentWebViewDialog.show(
          context,
          paymentUrl: paymentUrl,
          onPaymentComplete: () {
            // This callback might be triggered by JS channel or redirects
          },
          onPaymentFailed: () {
            if (mounted)
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(t.commonPaymentFailed)));
          },
          onCheckStatus: () async {
            try {
              final repo = ref.read(subscriptionRepositoryProvider);
              final statusResponse = await repo.checkPaymentStatus(invoiceNumber);
              final data = statusResponse.data;
              if (data == null) return false;
              final status = data.status.toUpperCase();
              return status == 'SUCCESS' || status == 'COMPLETED' || status == 'PAID';
            } catch (e) {
              return false;
            }
          },
        );

        if (result == true && context.mounted) {
          await _onPaymentSuccess(context, selectedPackage);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.commonPaymentFailedWithError(e.toString())), backgroundColor: AppColors.secondary),
        );
      }
    }
  }

  Future<void> _onPaymentSuccess(BuildContext context, SubscriptionPlan selectedPackage) async {
    final t = AppLocalizations.of(context)!;
    try {
      // 1. Update UI Feedback
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.commonPaymentSuccess), backgroundColor: Colors.green),
        );
      }

      // 2. Update Credit locally first for immediate feedback
      await ref
          .read(authProvider.notifier)
          .updateCredit(
            amount: (selectedPackage.publishQuota ?? 0).toDouble(),
            description: "Top Up ${selectedPackage.name ?? 'Token'}",
            repo: ref.read(profileRepositoryProvider),
            type: 'add',
          );

      // 3. Refresh Profile from server to be sure
      await ref.read(authProvider.notifier).refreshUserProfile();

      // 3a. Invalidate profileProvider to update ProfileScreen UI
      ref.invalidate(profileProvider);

      // 4. Show success dialog with current token balance
      if (context.mounted) {
        final currentCredit = ref.read(authProvider).value?.user?.kredit ?? 0.0;
        _showSuccessDialog(context, (selectedPackage.publishQuota ?? 0).toDouble(), currentCredit);
      }

      // 5. Trigger Success Callback (if any)
      widget.onSuccess?.call();

      // 6. Post-Purchase Actions (Notifications & Referrals)
      await _handlePostPurchaseActions(selectedPackage, t);
    } catch (e) {
      debugPrint("Payment Confirmation Error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal verifikasi akhir: $e"), backgroundColor: Colors.orange),
        );
      }
    }
  }

  void _showSuccessDialog(BuildContext context, double boughtAmount, double totalBalance) {
    final t = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: EdgeInsets.zero,
        content: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.green.shade50.withOpacity(0.5)],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.green.shade100, shape: BoxShape.circle),
                child: const Icon(PhosphorIconsFill.checkCircle, color: Colors.green, size: 64),
              ),
              const SizedBox(height: 20),
              Text(
                t.paymentSuccessTitle,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.green),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                t.paymentSuccessMessage(CreditService.formatCredit(boughtAmount)),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.neutral50, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF02E65), Color(0xFFFF6B9D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF02E65).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(PhosphorIconsFill.coin, color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.paymentTotalBalanceNow,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "${CreditService.formatCredit(totalBalance)} Token",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(
                    t.paymentStartCreating,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handlePostPurchaseActions(SubscriptionPlan package, AppLocalizations t) async {
    try {
      final auth = ref.read(authProvider).value;
      final user = auth?.user;
      if (user == null || user.idUsers == null) return;

      final notifRepo = ref.read(notificationRepositoryProvider);

      // [notif topup] - use localized strings
      await notifRepo.create({
        "user_id": user.idUsers,
        "type": "info",
        "title": t.notifTopupSuccessAltTitle,
        "message": t.notifTopupSuccessAltMessage('${package.publishQuota}'),
        "data": "",
      });

      // Check Parent Referral
      final subscriptionRepo = ref.read(subscriptionRepositoryProvider);

      try {
        final referralRes = await subscriptionRepo.checkReferralBonus(userId: user.idUsers!);
        final referrerId = referralRes.referrerId;

        if (referrerId != null) {
          // [notif parent referal] - use localized strings
          await notifRepo.create({
            "user_id": referrerId,
            "type": "info",
            "title": t.notifReferralCommissionTitle(CreditService.formatCredit(10)),
            "message": t.notifReferralCommissionMessage(
                user.fullName ?? 'A friend', CreditService.formatCredit(10)),
            "data": "",
          });

          // [commisi parent referal] - use localized string
          final commissionRepo = ref.read(commissionRepositoryProvider);
          await commissionRepo.create({
            "id_user": referrerId,
            "kredit": 10.0,
            "keterangan": t.commissionReferralDescription(CreditService.formatCredit(10)),
          });

          // create payment_transaction
          final paymentTransactionRepo = ref.read(paymentTransactionRepositoryProvider);
          await paymentTransactionRepo.create({
            "user_id": referrerId,
            "type_transaction": "commission",
            "amount": 10.0,
            "status": "success",
          });
        }
      } catch (e) {
        // If check fails (e.g. 404 or network), just ignore referral logic
        debugPrint("Referral check failed: $e");
      }
    } catch (e) {
      debugPrint("Post Purchase Logic Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final asyncPackages = ref.watch(subscriptionPackagesProvider);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.padding,
              vertical: AppSpacing.neighbor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Current Balance Indicator
                Consumer(
                  builder: (context, ref, child) {
                    final currentCredit = ref.watch(authProvider).value?.user?.kredit ?? 0.0;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, Color(0xFF4ADE80)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -20,
                            top: -20,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.4),
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  PhosphorIconsFill.wallet,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.walletCurrentBalance,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: Colors.white.withOpacity(0.9),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    "${CreditService.formatCredit(currentCredit)} Token",
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Center(
                  child: Text(
                    t.topUpSelectPackage,
                    style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.neutral50),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                asyncPackages.when(
                  data: (packages) {
                    if (packages.isEmpty) return const SizedBox.shrink();
                    final basePackage = packages.first;

                    // Auto-select package if selectedPackageId is provided
                    if (widget.selectedPackageId != null && _selectedPackageIndex == null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        final index = packages.indexWhere((p) => p.id == widget.selectedPackageId);
                        if (index != -1 && mounted) {
                          setState(() {
                            _selectedPackageIndex = index;
                          });
                        }
                      });
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: packages.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final package = packages[index];
                        final isSelected = _selectedPackageIndex == index;
                        // Calculate discount dynamically from API data
                        final discount = PaymentCalculations.calculateDiscount(
                          package,
                          basePackage,
                        );
                        final originalPrice = PaymentCalculations.calculateOriginalPrice(
                          package,
                          basePackage,
                        );

                        final isBestSeller = (package.publishQuota ?? 0) == 100;

                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedPackageIndex = index;
                            });
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withOpacity(0.05)
                                  : (isBestSeller
                                        ? const Color(0xFFFFFBE6) // Light gold tint
                                        : Colors.white),
                              borderRadius: BorderRadius.circular(16),
                              border: isBestSeller
                                  ? Border.all(
                                      color: const Color(0xFFFFC107), // Gold/Amber border
                                      width: 2,
                                    )
                                  : Border.all(
                                      color: isSelected ? AppColors.primary : AppColors.neutral10,
                                      width: isSelected ? 2 : 1,
                                    ),
                              boxShadow: [
                                if (isSelected || isBestSeller)
                                  BoxShadow(
                                    color: isBestSeller
                                        ? const Color(0xFFFFC107).withOpacity(0.2)
                                        : AppColors.primary.withOpacity(0.15),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                else
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${CreditService.formatCredit((package.publishQuota ?? 0).toDouble())} Token",
                                        style: theme.textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.neutral,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Text(
                                            _formatCurrency(package.price ?? 0),
                                            style: theme.textTheme.bodyLarge?.copyWith(
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.neutral,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            "/ ${PaymentCalculations.formatUsd(package.price ?? 0, MonetizationConstants.usdExchangeRate)}",
                                            style: theme.textTheme.bodyMedium?.copyWith(
                                              color: AppColors.neutral40,
                                              fontSize: 13,
                                            ),
                                          ),
                                          if (originalPrice != null) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              _formatCurrency(originalPrice),
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                color: AppColors.neutral30,
                                                decoration: TextDecoration.lineThrough,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (isBestSeller)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        margin: const EdgeInsets.only(bottom: 4),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFFB300).withOpacity(0.4),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              PhosphorIconsFill.crown,
                                              size: 10,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              t.topUpBestSeller,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 9,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (discount != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        margin: const EdgeInsets.only(bottom: 8),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFFFFA726), Color(0xFFFF7043)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFFA726).withOpacity(0.3),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          discount,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    Icon(
                                      isSelected
                                          ? PhosphorIconsFill.checkCircle
                                          : PhosphorIconsRegular.circle,
                                      color: isSelected ? AppColors.primary : AppColors.neutral20,
                                      size: 28,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(child: Text('Error: $error')),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.padding),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: asyncPackages.when(
              data: (packages) {
                final selectedPackage = _selectedPackageIndex != null
                    ? packages[_selectedPackageIndex!]
                    : null;
                final priceText = selectedPackage != null
                    ? _formatCurrency(selectedPackage.price ?? 0)
                    : "";

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Home Icon (Left)
                    IconButton(
                      onPressed: () => const HomeRoute().go(context),
                      icon: Icon(PhosphorIconsRegular.house, size: 24, color: AppColors.primary),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    ),
                    // Main Button
                    Expanded(
                      child: FilledButton(
                        onPressed: selectedPackage != null
                            ? () => _handlePurchase(context, selectedPackage)
                            : null,
                        style: theme.filledButtonStyles.primary.copyWith(
                          backgroundColor: WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.disabled)) {
                              return AppColors.neutral20;
                            }
                            return AppColors.primary;
                          }),
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          ),
                        ),
                        child: Text(
                          selectedPackage != null ? "${t.topUpBuyNow} - $priceText" : t.topUpSelectPackageBtn,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    // Next Icon (Right)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        PhosphorIconsRegular.arrowRight,
                        size: 24,
                        color: AppColors.primary,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    ),
                  ],
                );
              },
              loading: () => const FilledButton(onPressed: null, child: Text("Memuat...")),
              error: (_, __) => const FilledButton(onPressed: null, child: Text("Error")),
            ),
          ),
        ),
      ],
    );
  }
}
