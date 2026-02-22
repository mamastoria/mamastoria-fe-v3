import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/breakpoints.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/breakpoints_util.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/widgets/atoms/labeled_divider.dart';
import 'package:mama_story_flutter/widgets/molecules/auth_with_providers.dart';
import 'package:mama_story_flutter/widgets/molecules/register_form.dart';
import 'package:url_launcher/url_launcher.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;

    final isDesktop = BreakpointsUtil.of(context).is5XL;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 100,
        automaticallyImplyLeading: isDesktop,
        backgroundColor: Colors.transparent,
        surfaceTintColor: AppColors.primary30,
        title: Text(t.signupTitle, textAlign: TextAlign.center, maxLines: 2),
        titleTextStyle: theme.textTheme.headlineSmall?.copyWith(color: AppColors.foreground),
        centerTitle: true,
      ),
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewportConstraints) {
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: viewportConstraints.maxHeight,
                    maxWidth: Breakpoints.x2l,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: AppSpacing.padding,
                        right: AppSpacing.padding,
                        top: AppSpacing.stranger,
                        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.stranger,
                      ),
                      child: Column(
                        spacing: AppSpacing.stranger,
                        children: [
                          // Welcome message
                          Text(
                            t.signupWelcomeTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: AppColors.foreground,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          // Subtitle
                          Text(
                            t.signupWelcomeSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.neutral50, fontSize: 14),
                          ),
                          // Benefits list
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.primary5,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.primary10),
                            ),
                            child: Column(
                              spacing: 12,
                              children: [
                                _BenefitItem(
                                  icon: Icons.auto_stories,
                                  text: t.signupBenefitUnlimitedComic,
                                ),
                                _BenefitItem(
                                  icon: Icons.people,
                                  text: t.signupBenefitCommunity,
                                ),
                                _BenefitItem(
                                  icon: Icons.star,
                                  text: t.signupBenefitFreeToken,
                                ),
                              ],
                            ),
                          ),
                          const RegisterForm(),
                          const LabeledDivider(),
                          AuthWithProviders(cta: t.commonSignup),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {
                              const LoginRoute().go(context);
                            },
                            child: RichText(
                              text: TextSpan(
                                text: t.loginPrompt,
                                style: theme.textTheme.bodyMedium!.copyWith(
                                  color: AppColors.neutral,
                                  fontWeight: FontWeight.bold,
                                ),
                                children: <TextSpan>[
                                  TextSpan(
                                    text: t.commonLogin,
                                    style: theme.textTheme.bodyMedium!.copyWith(
                                      color: AppColors.primary80,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () async {
                            final Uri url = Uri.parse('https://nanobananacomic-482111.web.app/privacy.html');
                            try {
                              await launchUrl(url, mode: LaunchMode.externalApplication);
                            } catch (e) {
                               debugPrint('Could not launch $url: $e');
                            }
                          },
                            child: Text(
                              t.commonPrivacyPolicy,
                              style: const TextStyle(
                                color: AppColors.neutral50,
                                fontSize: 12,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Helper widget to display a benefit item with icon and text
class _BenefitItem extends StatelessWidget {
  const _BenefitItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
