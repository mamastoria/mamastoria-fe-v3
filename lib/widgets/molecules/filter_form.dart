import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/controllers/set_controller.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_sort_by_selector.dart';
import 'package:mama_story_flutter/widgets/molecules/nuances_selector.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class FilterForm extends ConsumerStatefulWidget {
  const FilterForm({super.key, this.onApplyFilter, this.scrollController});

  final VoidCallback? onApplyFilter;
  final ScrollController? scrollController;

  @override
  ConsumerState<FilterForm> createState() => _FilterFormState();
}

class _FilterFormState extends ConsumerState<FilterForm> {
  late final SetController<String> _nuancesController;
  late final ValueNotifier<ComicSortBy?> _sortByNotifier;

  @override
  void initState() {
    super.initState();

    final query = ref.read(comicsQueryProvider);

    _nuancesController = SetController<String>(selected: query.genre?.toSet());
    _sortByNotifier = ValueNotifier<ComicSortBy?>(query.sortBy);
  }

  @override
  void dispose() {
    _nuancesController.dispose();
    _sortByNotifier.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    final tx = TextTheme.of(context);
    final cs = ColorScheme.of(context);

    final titleStyle = tx.titleMedium?.copyWith(color: cs.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.family),
      child: CustomScrollView(
        controller: widget.scrollController,
        slivers: [
          // Title and close button
          SliverAppBar(
            pinned: true,
            floating: false,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 2,
            automaticallyImplyLeading: false,
            title: Text(
              t.filterTitle,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SliverToBoxAdapter(child: Divider(height: 1)),

          // SliverList content
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.friend),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(t.filterTheme, style: titleStyle),
                const SizedBox(height: AppSpacing.family),
                NuancesSelector(controller: _nuancesController),

                const SizedBox(height: AppSpacing.neighbor),

                Text(t.filterSortBy, style: titleStyle),
                const SizedBox(height: AppSpacing.family),
                ComicSortBySelector(notifier: _sortByNotifier),

                const SizedBox(height: AppSpacing.neighbor),

                Row(
                  spacing: AppSpacing.family,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: ButtonSize.lg,
                        child: OutlinedButton(
                          style: Theme.of(context).outlinedButtonStyles.secondary.copyWith(
                            shape: WidgetStatePropertyAll(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(RadiusSize.md),
                              ),
                            ),
                          ),
                          onPressed: () {
                            final query = ref.read(comicsQueryProvider);
                            final notifier = ref.read(comicsQueryProvider.notifier);

                            _nuancesController.selected = {};
                            _sortByNotifier.value = null;

                            notifier.replace(query.copyWith(genre: null, sortBy: null));
                          },
                          child: Text(t.filterClear),
                        ),
                      ),
                    ),

                    Expanded(
                      child: SizedBox(
                        height: ButtonSize.lg,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(RadiusSize.sm),
                            ),
                          ),
                          onPressed: () {
                            final query = ref.read(comicsQueryProvider);
                            final notifier = ref.read(comicsQueryProvider.notifier);

                            notifier.replace(
                              query.copyWith(
                                genre: _nuancesController.selected.toList(),
                                sortBy: _sortByNotifier.value,
                              ),
                            );

                            Navigator.pop(context);
                            widget.onApplyFilter?.call();
                          },
                          child: Text(t.filterApply),
                        ),
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
