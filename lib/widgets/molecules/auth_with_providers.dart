import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/widgets/atoms/apple_button.dart';
import 'package:mama_story_flutter/widgets/atoms/google_button.dart';

class AuthWithProviders extends StatelessWidget {
  const AuthWithProviders({super.key, required this.cta});

  final String cta;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.friend,
      children: [
        GoogleButton(text: t.commonWithGoogle(cta)),
        AppleButton(text: t.commonWithApple(cta)),
      ],
    );
  }
}
