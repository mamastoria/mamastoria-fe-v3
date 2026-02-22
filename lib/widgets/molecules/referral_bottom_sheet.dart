import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';

class ReferralBottomSheet extends StatelessWidget {
  const ReferralBottomSheet({super.key});

  void _handleCopy(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary60,
        content: Text(AppLocalizations.of(context)!.referralCopySuccess),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: AppSpacing.padding,
            right: AppSpacing.padding,
            top: AppSpacing.neighbor,
          ),
          child: Consumer(
            builder: (context, ref, child) {
              final asyncReferralCode = ref.watch(profileProvider.select(_selectReferralCodeId));
              final isAsyncReferralCodeExist =
                  asyncReferralCode.hasValue && asyncReferralCode.value != null;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.referralTitle, style: textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.family / 2),
                  Text(
                    t.referralSubtext,
                    style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.padding),
                  asyncReferralCode.maybeWhen(
                    data: (referralCode) => Container(
                      padding: const EdgeInsets.all(AppSpacing.padding),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: Text(
                        referralCode ?? '-',
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    orElse: () =>
                        const AppShimmer(child: Skeleton(height: 75, width: double.infinity)),
                  ),
                  const SizedBox(height: AppSpacing.padding),
                  SizedBox(
                    height: ButtonSize.lg,
                    width: double.infinity,
                    child: FilledButton(
                      style: theme.filledButtonStyles.secondary,
                      onPressed: !isAsyncReferralCodeExist
                          ? null
                          : () => _handleCopy(context, asyncReferralCode.value!),
                      child: Text(t.referralCtaText),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.padding),
                ],
              );
            },
          ),
        ),
        Positioned(
          top: AppSpacing.neighbor / 2,
          right: AppSpacing.padding / 2,
          child: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }

  AsyncValue<String?> _selectReferralCodeId(AsyncValue<ProfileData> profile) =>
      profile.whenData((data) => data.referralCodeId);
}
