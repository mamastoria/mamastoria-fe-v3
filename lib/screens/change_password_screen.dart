import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/widgets/organisms/change_password_form.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key, required this.email, this.resetToken});

  final String email;
  final String? resetToken;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.changePasswordTitle,
                style: theme.textTheme.headlineSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.family / 2),

              Text(t.changePasswordSubtitle),

              const SizedBox(height: AppSpacing.outsider),

              Expanded(
                child: ChangePasswordForm(email: email, resetToken: resetToken),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
