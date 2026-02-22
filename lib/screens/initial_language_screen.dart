import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';

class InitialLanguageScreen extends ConsumerWidget {
  const InitialLanguageScreen({super.key});

  static const _availableLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'id', 'name': 'Bahasa Indonesia'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              
              // Logo
              Image.asset(
                "assets/images/mamastoria-large.png",
                width: 166 * 1.2,
                fit: BoxFit.cover,
              ),
              
              const SizedBox(height: 24),
              
              Text(
                t.commonSelectLanguage,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 40),
              
              // Language options
              ..._availableLanguages.map((language) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () async {
                        print('DEBUG: Tombol ${language['name']} ditekan');
                        
                        // Change locale and save to storage
                        await ref.read(localeProvider.notifier).changeLocale(language['code']!);
                        print('DEBUG: Locale changed to ${language['code']}');
                        
                        // Refresh the needsInitialLanguageSelection provider
                        // This will trigger the router to re-evaluate the redirect
                        await ref.refresh(needsInitialLanguageSelectionProvider.future);
                        print('DEBUG: needsInitialLanguageSelection refreshed');
                        
                        // Navigate to boarding
                        context.go('/boarding');
                        print('DEBUG: Navigasi ke /boarding');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        language['name']!,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              
              const Spacer(),
              
              // Version text
              Text(
                "v1.0.0",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
