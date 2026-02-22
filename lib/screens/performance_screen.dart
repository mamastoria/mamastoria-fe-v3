import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class PerformanceScreen extends ConsumerWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = ColorScheme.of(context);

    final asyncProfile = ref.watch(profileProvider);

    return Container(
      color: colorScheme.surface,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              AppBar(title: Text(AppLocalizations.of(context)?.commonPerformance ?? "Performance")),
              asyncProfile.when(
                data: (profile) => CircleAvatar(
                  backgroundColor: colorScheme.onSurfaceVariant,
                  radius: 128 / 2,
                  backgroundImage: profile.profilePhotoPath != null
                      ? NetworkImage(profile.profilePhotoPath!)
                      : null,
                  child: profile.profilePhotoPath == null
                      ? Text(
                          (profile.fullName ?? "User").trim().isNotEmpty
                              ? (profile.fullName ?? "User").trim()[0].toUpperCase()
                              : "U",
                          style: TextStyle(
                            fontSize: 48,
                            color: colorScheme.onInverseSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                error: (_, __) => CircleAvatar(
                  backgroundColor: colorScheme.onSurfaceVariant,
                  radius: 128 / 2,
                  child: Icon(
                    PhosphorIconsRegular.user,
                    size: 64,
                    color: colorScheme.onInverseSurface,
                  ),
                ),
                loading: () => CircleAvatar(
                  backgroundColor: colorScheme.onSurfaceVariant,
                  radius: 128 / 2,
                  child: const CircularProgressIndicator(),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                child: Column(
                  spacing: AppSpacing.friend,
                  children: [
                    SizedBox(height: AppSpacing.stranger),

                    Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        _StatisticItem(
                          color: AppColors.primary70,
                          icon: PhosphorIconsFill.books,
                          valueText: "120 Komik",
                          label: "Diterbitkan",
                        ),
                        _StatisticItem(
                          color: AppColors.secondary60,
                          icon: PhosphorIconsFill.wallet,
                          valueText: "IDR 300.000",
                          label: "Dihasilkan",
                        ),
                        _StatisticItem(
                          color: AppColors.foreground,
                          icon: PhosphorIconsFill.eye,
                          valueText: "5 Ribu",
                          label: "Pembaca",
                        ),
                      ],
                    ),

                    DefaultTabController(
                      length: 3,
                      child: Column(
                        spacing: AppSpacing.friend,
                        children: [
                          TabBar(
                            tabs: [
                              Tab(child: Text(AppLocalizations.of(context)?.commonOneYear ?? "1 Year")),
                              Tab(child: Text(AppLocalizations.of(context)?.commonOneMonth ?? "1 Month")),
                              Tab(child: Text(AppLocalizations.of(context)?.commonOneWeek ?? "1 Week")),
                            ],
                          ),

                          SizedBox(
                            height: 410,
                            child: TabBarView(
                              children: [_DummyHistory(), _DummyHistory(), _DummyHistory()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DummyHistory extends StatelessWidget {
  const _DummyHistory();

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return ListView.separated(
      itemCount: 50,
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Text("${index + 1}. Cinta Datang Tanpa Sinyal", style: textTheme.labelLarge),
              const Spacer(),
              Text("IDR 50.000", style: textTheme.bodyMedium?.copyWith(color: AppColors.primary70)),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) =>
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
    );
  }
}

class _StatisticItem extends StatelessWidget {
  const _StatisticItem({
    required this.color,
    required this.icon,
    required this.valueText,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final String valueText;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Expanded(
      child: Column(
        spacing: AppSpacing.family / 4,
        children: [
          Icon(icon, color: color, size: 32),
          Text(valueText, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
          Text(label, style: textTheme.bodyMedium?.copyWith(color: AppColors.neutral50)),
        ],
      ),
    );
  }
}
