import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/comic_card.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class MyPublishedComicSliverGrid extends StatelessWidget {
  const MyPublishedComicSliverGrid({super.key});

  static const _route = 'comics';

  static Future<void> refresh(WidgetRef ref) async {
    final auth = ref.read(authProvider);
    final userId = auth.value?.user?.idUsers;
    if (userId == null) return;
    final query = ComicsQuery(userId: userId);
    return await ref.refresh(comicsProvider(route: _route, query: query).future);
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
        final auth = ref.watch(authProvider);
        final userId = auth.value?.user?.idUsers;

        if (userId == null) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final query = ComicsQuery(userId: userId);
        final asyncComics = ref.watch(comicsProvider(route: _route, query: query));

        return asyncComics.when(
          data: (value) {
            final filtered = value.list;

            if (filtered.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.friend),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.neighbor),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context)?.publishedEmpty ?? "Belum ada komik dipublikasikan",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              );
            }

            return SliverGrid.builder(
              gridDelegate: _gridDelegate,
              itemCount: filtered.length,
              itemBuilder: (context, index) => ComicCard(comic: filtered[index], manageMode: true),
            );
          },
          loading: _skeleton,
          error: (err, st) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.neighbor),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)?.publishedLoadError ?? 'Gagal memuat komik saya: $err',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static SliverGrid _skeleton() {
    return SliverGrid.builder(
      gridDelegate: _gridDelegate,
      itemCount: 4,
      itemBuilder: (context, index) => ComicCard.skeleton(),
    );
  }
}
