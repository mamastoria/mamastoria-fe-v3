import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class LabeledDivider extends StatelessWidget {
  const LabeledDivider({super.key, this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Row(
      spacing: AppSpacing.friend,
      children: [
        const Expanded(child: Divider()),
        Text(text ?? t.commonOr),
        const Expanded(child: Divider()),
      ],
    );
  }
}
