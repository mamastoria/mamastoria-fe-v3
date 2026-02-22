import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/providers/authentication/auth_mutation.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;

    void showConfirmLogout() {
      showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) => Consumer(
          builder: (context, ref, child) {
            final logout = ref.watch(logoutMutation);

            return AlertDialog.adaptive(
              title: Text(t.commonLogoutConfirmTitle),
              content: Text(t.commonLogoutConfirmContent),
              actions: <Widget>[
                TextButton(
                  onPressed: logout.isPending
                      ? null
                      : () {
                          Navigator.of(context).pop();
                        },
                  child: Text(t.commonCancel),
                ),
                TextButton(
                  onPressed: logout.isPending ? null : () => doLogout(ref),
                  style: theme.textButtonStyles.secondary,
                  child: ButtonProgressIndicator(
                    type: ButtonProgressIndicatorType.inline,
                    loading: logout.isPending,
                    size: 12,
                    color: theme.colorScheme.secondary,
                    child: Text(t.commonLogout),
                  ),
                ),
              ],
            );
          },
        ),
      );
    }

    return Consumer(
      builder: (context, ref, child) {
        final logout = ref.watch(logoutMutation);

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE9ECEF),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: logout.isPending ? null : () => showConfirmLogout(),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(PhosphorIconsFill.signOut, size: 20, color: AppColors.secondary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        t.commonLogout,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF343A40),
                        ),
                      ),
                    ),
                    const Icon(PhosphorIconsBold.caretRight, color: Color(0xFFADB5BD), size: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
