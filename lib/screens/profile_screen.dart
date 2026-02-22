import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/logout_button.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/providers/authentication/logout_provider.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/social_features_provider.dart';
import 'package:mama_story_flutter/repositories/subscription_repository.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/widgets/molecules/payment_webview_dialog.dart';
import 'package:mama_story_flutter/widgets/organisms/social_safety_dialogs.dart';
import 'package:mama_story_flutter/providers/follows/follow_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh profile and drafts data when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(profileProvider);
      ref.invalidate(comicDraftsProvider);
    });
  }

  void _showContactDialog(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          t.profileContactUs,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.profileContactUsPrompt,
              style: const TextStyle(color: Color(0xFF6C757D), fontSize: 14),
            ),
            const SizedBox(height: 16),
            // Email option
            InkWell(
              onTap: () async {
                final Uri emailUri = Uri.parse('mailto:admin@mamastoria.com');
                if (await canLaunchUrl(emailUri)) {
                  await launchUrl(emailUri, mode: LaunchMode.externalApplication);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(t.profileEmailError)));
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF339AF0)),
                ),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsFill.envelope, color: Color(0xFF339AF0), size: 20),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "admin@mamastoria.com",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(0xFF339AF0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // WhatsApp option
            InkWell(
              onTap: () async {
                final Uri whatsappUri = Uri.parse('https://wa.me/6287825785182');
                if (await canLaunchUrl(whatsappUri)) {
                  await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(t.profileWhatsappError)));
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F9F0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF20C997)),
                ),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsFill.whatsappLogo, color: Color(0xFF20C997), size: 20),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "+62 878-2578-5182",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Color(0xFF20C997),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.commonClose))],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final currentLocale = ref.read(localeProvider).value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.commonSelectLanguage,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Text("🇮🇩", style: TextStyle(fontSize: 24)),
                    title: Text(t.commonIndonesian),
                    trailing: currentLocale?.languageCode == 'id'
                        ? const Icon(PhosphorIconsFill.checkCircle, color: Colors.green)
                        : null,
                    onTap: () {
                      ref.read(localeProvider.notifier).changeLocale('id');
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    leading: const Text("🇺🇸", style: TextStyle(fontSize: 24)),
                    title: Text(t.commonEnglish),
                    trailing: currentLocale?.languageCode == 'en'
                        ? const Icon(PhosphorIconsFill.checkCircle, color: Colors.green)
                        : null,
                    onTap: () {
                      ref.read(localeProvider.notifier).changeLocale('en');
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    final asyncProfile = ref.watch(profileProvider);

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/n_bg_clean.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Header
                asyncProfile.when(
                  data: (profile) {
                    final initials = (profile.fullName ?? t.commonUser)
                        .trim()
                        .split(' ')
                        .map((l) => l.isNotEmpty ? l[0] : '')
                        .take(2)
                        .join()
                        .toUpperCase();

                    return Row(
                      children: [
                        // Avatar
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFF6B35), // Orange color fallback
                            image:
                                (profile.profilePhotoPath != null &&
                                    profile.profilePhotoPath!.isNotEmpty)
                                ? DecorationImage(
                                    image: NetworkImage(profile.profilePhotoPath!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          alignment: Alignment.center,
                          child:
                              (profile.profilePhotoPath == null ||
                                  profile.profilePhotoPath!.isEmpty)
                              ? Text(
                                  initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 28,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        // Name and Stats
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.fullName ?? t.commonUser,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.neutral70,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Consumer(
                                builder: (context, ref, child) {
                                  final idUsers = profile.idUsers;
                                  if (idUsers == null) return const SizedBox.shrink();

                                  final asyncCounts = ref.watch(followCountsProvider(idUsers));
                                  final followers = asyncCounts.value?.followersCount ?? 0;
                                  final following = asyncCounts.value?.followingCount ?? 0;

                                  return InkWell(
                                    onTap: () => FollowListRoute(userId: idUsers).push(context),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          PhosphorIconsRegular.users,
                                          size: 14,
                                          color: Color(0xFF1A5F7A), // Teal/Blue color
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          t.profileFollowersCount(followers),
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: const Color(0xFF1A5F7A),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Icon(
                                          PhosphorIconsRegular.userCheck,
                                          size: 14,
                                          color: Color(0xFF1A5F7A),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          t.profileFollowingCount(following),
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: const Color(0xFF1A5F7A),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        // Edit Button
                        Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: AppColors.neutral10.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: TextButton.icon(
                            onPressed: () async {
                              await const EditProfileRoute().push(context);
                              ref.invalidate(profileProvider);
                            },
                            icon: const Icon(
                              PhosphorIconsBold.pencilSimple,
                              color: AppColors.neutral70,
                              size: 16,
                            ),
                            label: Text(
                              t.commonEdit,
                              style: const TextStyle(
                                color: AppColors.neutral70,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => Row(
                    children: [
                      const Skeleton(height: 70, width: 70, radius: 35),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Skeleton(height: 24, width: 150),
                            const SizedBox(height: 8),
                            const Skeleton(height: 16, width: 200),
                          ],
                        ),
                      ),
                    ],
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 24),

                // Token Balance Card
                asyncProfile.when(
                  data: (profile) {
                    final kredit = profile.kredit ?? 0.0;
                    return Container(
                      height: 80, // Reduced height
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFE4A76), Color(0xFFFF8E77)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(20), // Slightly reduced radius

                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFE4A76).withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                t.profileTokenBalance,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(
                                    PhosphorIconsFill.coins,
                                    color: Color(0xFFFFD43B),
                                    size: 24, // Smaller icon
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    t.profileTokenAmount(CreditService.formatCredit(kredit)),
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      // Smaller font
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Quicksand',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          FilledButton.icon(
                            onPressed: () async {
                              await const TopUpRoute().push(context);
                              ref.invalidate(profileProvider);
                            },
                            icon: const Icon(PhosphorIconsRegular.plus, size: 16), // Smaller icon
                            label: Text(
                              t.profileTopUp,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ), // Smaller text
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFFD6336C),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ), // Smaller padding
                              minimumSize: const Size(0, 36), // Smaller height
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const Skeleton(height: 80, width: double.infinity, radius: 20),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 16),

                // Rating Card
                Container(
                  height: 80, // Reduced height
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF8E77), Color(0xFFD6336C), Color(0xFF7048E8)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD6336C).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${t.commonRating} 4.5",
                        style: theme.textTheme.titleLarge?.copyWith(
                          // Smaller font
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Row(
                            children: List.generate(5, (index) {
                              if (index < 4) {
                                return const Padding(
                                  padding: EdgeInsets.only(right: 2),
                                  child: Icon(
                                    PhosphorIconsFill.star,
                                    color: Color(0xFFFFD43B),
                                    size: 20,
                                  ), // Smaller stars
                                );
                              } else {
                                return const Padding(
                                  padding: EdgeInsets.only(right: 2),
                                  child: Icon(
                                    PhosphorIconsRegular.starHalf,
                                    color: Color(0xFFFFD43B),
                                    size: 20,
                                  ),
                                );
                              }
                            }),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            t.profileCommunityInspirator,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // MY COMICS PREVIEW SECTION
                asyncProfile.when(
                  data: (profile) => _MyComicsPreview(userId: profile.idUsers),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                // Menu Items List
                ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _MenuCard(
                      icon: PhosphorIconsFill.bookBookmark,
                      color: const Color(0xFF4DA6FF),
                      title: t.profileMyComics,
                      onPressed: () async {
                        await const CreateComicRoute().push(context);
                        ref.invalidate(profileProvider);
                      },
                    ),
                    const SizedBox(height: 8),
                    _MenuCard(
                      icon: PhosphorIconsFill.translate,
                      color: const Color(0xFF7048E8),
                      title: t.commonSelectLanguage,
                      trailing: Text(
                        ref.watch(localeProvider).value?.languageCode == 'en' ? "EN" : "ID",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                      onPressed: () => _showLanguageDialog(context),
                    ),
                    const SizedBox(height: 8),
                    _MenuCard(
                      icon: PhosphorIconsFill.clockCounterClockwise,
                      color: const Color(0xFFFF922B),
                      title: t.profileTransactionHistory,
                      onPressed: () async {
                        await const PaymentHistoryRoute().push(context);
                        ref.invalidate(profileProvider);
                      },
                    ),
                    const SizedBox(height: 8), // Reduced space
                    _MenuCard(
                      icon: PhosphorIconsFill.wallet,
                      color: const Color(0xFF40C057),
                      title: t.profileCommission,
                      onPressed: () async {
                        await const CommissionRoute().push(context);
                        ref.invalidate(profileProvider);
                      },
                    ),
                    const SizedBox(height: 8), // Reduced space
                    _MenuCard(
                      icon: PhosphorIconsFill.money,
                      color: const Color(0xFF20C997),
                      title: t.profileWithdrawal,
                      onPressed: () async {
                        await const WithdrawalRoute().push(context);
                        ref.invalidate(profileProvider);
                      },
                    ),
                    const SizedBox(height: 8),
                    _MenuCard(
                      icon: PhosphorIconsFill.shareNetwork,
                      color: const Color(0xFF7048E8),
                      title: t.navReferral,
                      onPressed: () async {
                        await const ReferralRoute().push(context);
                        ref.invalidate(profileProvider);
                      },
                    ),
                    const SizedBox(height: 8),
                    _MenuCard(
                      icon: PhosphorIconsFill.usersThree,
                      color: const Color(0xFFE91E63),
                      title: t.profileFamilyMode,
                      onPressed: () => _showSocialSettingsDialog(context),
                    ),
                    const SizedBox(height: 8),
                    _MenuCard(
                      icon: PhosphorIconsFill.shieldCheck,
                      color: const Color(0xFF339AF0),
                      title: t.commonPrivacyPolicy,
                      onPressed: () async {
                        final Uri url = Uri.parse(
                          'https://nanobananacomic-482111.web.app/privacy.html',
                        );
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    _MenuCard(
                      icon: PhosphorIconsFill.headset,
                      color: const Color(0xFFF76707),
                      title: t.profileContactUs,
                      onPressed: () => _showContactDialog(context),
                    ),
                  ],
                ),

                const SizedBox(height: 32),
                const SizedBox(width: double.infinity, height: 48, child: LogoutButton()),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog.adaptive(
                          title: Text(t.commonDeleteConfirmTitle),
                          content: Text(t.commonDeleteAccountWarning),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(t.commonBack),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                try {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(t.commonProcessing),
                                        backgroundColor: AppColors.neutral70,
                                      ),
                                    );
                                  }

                                  await ref.read(authProvider.notifier).deleteAccount();

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                    const AccountDeletedRoute().go(context);
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(t.errorGeneral),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                              style: TextButton.styleFrom(foregroundColor: Colors.red),
                              child: Text(t.commonDelete),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Text(
                      t.commonDeleteAccount,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSocialSettingsDialog(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final isEnabled = ref.watch(socialFeaturesProvider);
          return AlertDialog(
            title: Text(t.profileFamilySettings),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.profileFamilySettingsDesc, style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t.profileSocialFeatures,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Switch(
                      value: isEnabled,
                      onChanged: (value) {
                        Navigator.pop(context); // Close current dialog
                        if (value) {
                          // Enabling requires parental gate
                          showDialog(
                            context: context,
                            builder: (context) => ParentalGateDialog(
                              onSuccess: () {
                                ref.read(socialFeaturesProvider.notifier).setEnabled(true);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(t.profileSocialFeaturesEnabled),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                // Reopen settings (optional)
                                _showSocialSettingsDialog(context);
                              },
                            ),
                          );
                        } else {
                          // Disabling is free
                          ref.read(socialFeaturesProvider.notifier).setEnabled(false);
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(t.profileSocialFeaturesDisabled)));
                          // Reopen settings (optional)
                          _showSocialSettingsDialog(context);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isEnabled
                      ? t.profileSocialFeaturesEnabledDesc
                      : t.profileSocialFeaturesDisabledDesc,
                  style: TextStyle(
                    fontSize: 12,
                    color: isEnabled ? Colors.green : Colors.grey[600],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(t.commonClose)),
            ],
          );
        },
      ),
    );
  }

}
class _MyComicsPreview extends ConsumerWidget {
  const _MyComicsPreview({required this.userId});
  final int? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId == null) return const SizedBox.shrink();
    final t = AppLocalizations.of(context)!;
    debugPrint('Building _MyComicsPreview for userId: $userId');

    // Use a unique ID for the provider to ensure we are getting this specific query
    // Actually comicsProvider is family so checking same params works.
    final asyncComics = ref.watch(comicsProvider(query: ComicsQuery(userId: userId)));

    return asyncComics.when(
      data: (data) {
        if (data.list.isEmpty) return const SizedBox.shrink();

        final comics = data.list.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                t.profileSelfMadeComics,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.neutral70,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: comics.length + 1, // +1 for "See All"
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  if (index == comics.length) {
                    // See All Card
                    return SizedBox(
                      width: 100,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        elevation: 1,
                        shadowColor: Colors.black.withOpacity(0.05),
                        child: InkWell(
                          onTap: () async {
                            await const CreateComicRoute().push(context);
                            ref.invalidate(profileProvider);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                PhosphorIconsBold.bookBookmark,
                                color: Color(0xFF4DA6FF),
                                size: 28,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                t.profileSeeMyComics,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF343A40),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  final comic = comics[index];
                  final id = comic.comicId ?? comic.id;

                  return SizedBox(
                    width: 100,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          if (id != null) {
                            GoRouter.of(
                              context,
                            ).push('/comic/$id', extra: {'manageMode': true});
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Hero(
                                tag: 'profile_comic_${id ?? index}',
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: LoadingImageNetwork(
                                      comic.coverUrl,
                                      height: double.infinity,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              comic.title ?? t.commonUntitledComic,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF343A40),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.onPressed,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onPressed;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE9ECEF), // Very subtle shadow
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Start Icon Container
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1), // Soft background matching icon color
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                // End Icon Container
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF343A40),
                    ),
                  ),
                ),
                if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
                const Icon(PhosphorIconsBold.caretRight, color: Color(0xFFADB5BD), size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
