import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/widgets/atoms/comic_card.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ComicSliverGrid extends StatelessWidget {
  const ComicSliverGrid({super.key});

  static Future<void> refresh(WidgetRef ref) async {
    final query = ref.read(comicsQueryProvider);
    return await ref.refresh(comicsProvider(query: query).future);
  }

  static const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 195,
    childAspectRatio: 195 / 342,
    mainAxisSpacing: AppSpacing.friend,
    crossAxisSpacing: AppSpacing.friend,
  );

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final query = ref.watch(comicsQueryProvider);
        final asyncComics = ref.watch(comicsProvider(query: query));

        return asyncComics.when(
          data: (value) {
            if (value.list.isEmpty) {
              final t = AppLocalizations.of(context)!;
              final theme = Theme.of(context);
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIconsFill.magnifyingGlassMinus,
                          size: 72,
                          color: theme.colorScheme.outline.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          t.commonComicNotFound,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.outline,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.commonTryAgain,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return SliverGrid.builder(
              gridDelegate: _gridDelegate,
              itemCount: value.list.length,
              itemBuilder: (context, index) => ComicCard(comic: value.list[index]),
            );
          },
          loading: skeleton,
          error: (err, st) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.neighbor),
              child: Center(
                child: Text(
                  'Gagal memuat komik: $err',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static SliverGrid skeleton() {
    return SliverGrid.builder(
      gridDelegate: _gridDelegate,
      itemCount: 4,
      itemBuilder: (context, index) => ComicCard.skeleton(),
    );
  }
}
