import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/localization/language.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const _availableLanguages = [
    Language(code: "en", title: "English"),
    Language(code: "id", title: "Indonesia"),
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = ColorScheme.of(context);
    final currentLocale = Localizations.localeOf(context).toString();

    return Container(
      color: colorScheme.surface,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(title: Text(t.commonLanguage), centerTitle: true),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.neighbor)),

            Consumer(
              builder: (context, ref, child) {
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                  sliver: SliverList.separated(
                    itemCount: _availableLanguages.length,
                    separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.friend),
                    itemBuilder: (context, index) {
                      final language = _availableLanguages[index];
                      final isLocaleActive = language.code == currentLocale;

                      return FilledButton(
                        onPressed: () {
                          final locale = ref.read(localeProvider.notifier);
                          locale.changeLocale(language.code);
                        },
                        style:
                            FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            ).merge(
                              isLocaleActive
                                  ? theme.filledButtonStyles.secondary
                                  : theme.filledButtonStyles.lightDim,
                            ),
                        child: Text(
                          language.title,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isLocaleActive ? colorScheme.surface : null,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
