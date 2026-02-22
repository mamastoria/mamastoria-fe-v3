import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:mama_story_flutter/models/services/data_list.dart';
import 'package:mama_story_flutter/providers/masters/master_list_provider.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/character_image.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AssetsLibrary extends StatefulWidget {
  const AssetsLibrary({super.key, required this.label, required this.path});

  final String label;
  final MasterPath path;

  @override
  State<AssetsLibrary> createState() => _AssetsLibraryState();
}

class _AssetsLibraryState extends State<AssetsLibrary> {
  final _notifier = ValueNotifier<String?>(null);

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Consumer(
      builder: (context, ref, child) {
        final provider = masterListProvider(widget.path);
        final asyncCharacters = ref.watch(provider);

        return RefreshIndicator(
          onRefresh: () => ref.refresh(provider.future),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.stranger)),

              switch (asyncCharacters) {
                AsyncValue.loading => const SliverToBoxAdapter(child: SizedBox.shrink()),
                _ => const SliverToBoxAdapter(child: SizedBox.shrink()),
              },

              ..._buildAssetsSliverSection(
                context,
                label: "${widget.label} Mama Storia",
                notifier: _notifier,
                asyncValue: asyncCharacters,
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.outsider)),
              ..._buildAssetsSliverSection(
                context,
                label: "${widget.label} Buatanmu",
                notifier: _notifier,
                asyncValue: asyncCharacters,
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.outsider)),

              SliverToBoxAdapter(
                child: SizedBox(
                  height: ButtonSize.xxxl,
                  child: FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(RadiusSize.lg),
                      ),
                    ),
                    child: Text(
                      "Buat ${widget.label}",
                      style: textTheme.headlineSmall?.copyWith(color: colorScheme.surface),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildAssetsSliverSection(
    BuildContext context, {
    required String label,
    required ValueNotifier<String?> notifier,
    required AsyncValue<DataList<Master>> asyncValue,
  }) {
    final theme = Theme.of(context);

    return switch (asyncValue) {
      AsyncData(:final value) => [
        SliverToBoxAdapter(
          child: Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.friend)),

        ValueListenableBuilder(
          valueListenable: notifier,
          builder: (context, key, child) {
            final isExpanded = label == key;
            return SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: AppSpacing.friend,
                crossAxisSpacing: AppSpacing.friend,
                childAspectRatio: CharacterImage.ratio,
              ),
              itemCount: isExpanded ? value.list.length : min(6, value.list.length),
              itemBuilder: (context, index) => CharacterImage(character: value.list[index]),
            );
          },
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.family)),

        SliverToBoxAdapter(
          child: ValueListenableBuilder(
            valueListenable: notifier,
            builder: (context, key, child) {
              final isExpanded = label == key;
              return OutlinedButton.icon(
                onPressed: () => notifier.value = isExpanded ? null : label,
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(RadiusSize.md),
                  ),
                ),
                iconAlignment: IconAlignment.end,
                icon: Icon(
                  isExpanded ? PhosphorIconsRegular.caretUp : PhosphorIconsRegular.caretDown,
                ),
                label: Text(isExpanded ? "Tampilkan Lebih Sedikit" : "Tampilkan Lainnya"),
              );
            },
          ),
        ),
      ],
      AsyncValue(error: != null) => [],
      AsyncValue() => [SliverToBoxAdapter(child: _skeleton())],
    };
  }

  Widget _skeleton() => AppShimmer(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Skeleton(height: FontSize.base, width: 200, radius: 4),

        const SizedBox(height: AppSpacing.friend),

        // Grid placeholder
        GridView.builder(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AppSpacing.friend,
            crossAxisSpacing: AppSpacing.friend,
            childAspectRatio: CharacterImage.ratio,
          ),
          itemCount: 6,
          itemBuilder: (context, index) =>
              Skeleton(radius: RadiusSize.md, color: AppColors.shimmerBase),
        ),

        const SizedBox(height: AppSpacing.family),

        const Skeleton(height: ButtonSize.base, width: double.infinity, radius: RadiusSize.md),
      ],
    ),
  );
}
