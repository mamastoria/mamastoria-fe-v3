import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/widgets/atoms/labeled_divider.dart';
import 'package:mama_story_flutter/widgets/molecules/auth_with_providers.dart';
import 'package:mama_story_flutter/widgets/molecules/login_form.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: 80, // Reduced further
            title: Padding(
              padding: const EdgeInsets.only(top: 32), // Moved down further
              child: Row(
                spacing: AppSpacing.family, // 8
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/images/mamastoria-small.png", width: 48),
                  Text(
                    'MamaStoria',
                    style: theme.textTheme.headlineSmall!.copyWith(
                      color: AppColors.surface,
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                    ),
                  ),
                ],
              ),
            ),
            foregroundColor: AppColors.surface,
            backgroundColor: Colors.transparent,
          ),

          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500), // Max width for tablet/web
                decoration: BoxDecoration(
                  color: AppColors.surface, // Assuming surface is white/light
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      t.loginTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 24),

                    const LoginForm(),
                    const SizedBox(height: 8),
                    const LabeledDivider(),
                    const SizedBox(height: 8),

                    // Bottom Actions
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AuthWithProviders(cta: t.commonLogin),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () {
                            const RegisterRoute().push(context);
                          },
                          child: RichText(
                            text: TextSpan(
                              text: t.signupPrompt,
                              style: theme.textTheme.bodyMedium!.copyWith(
                                color: AppColors.neutral,
                                fontWeight: FontWeight.bold,
                              ),
                              children: <TextSpan>[
                                TextSpan(
                                  text: t.commonSignup,
                                  style: theme.textTheme.bodyMedium!.copyWith(
                                    color: AppColors.primary80,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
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
                  ],
                ),
              ),
            ),
          ),
        ),

        Positioned(top: -40, left: -40, child: _buildCircle(theme: theme)),
        Positioned(top: 80, right: -80, child: _buildCircle(theme: theme)),
      ],
    );
  }

  Widget _buildCircle({required ThemeData theme, Color? color}) {
    return Container(
      width: 124,
      height: 124,
      decoration: BoxDecoration(
        color: color ?? theme.colorScheme.secondary,
        borderRadius: BorderRadius.circular(9999),
        border: BoxBorder.all(color: theme.colorScheme.onPrimary, width: 1),
      ),
    );
  }
}
