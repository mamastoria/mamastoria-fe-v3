import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/models/services/pair.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ComicSortBySelector extends StatefulWidget {
  const ComicSortBySelector({super.key, this.notifier});

  final ValueNotifier<ComicSortBy?>? notifier;

  @override
  State<ComicSortBySelector> createState() => _ComicSortBySelectorState();
}

class _ComicSortBySelectorState extends State<ComicSortBySelector> {
  late ValueNotifier<ComicSortBy?> _notifier;

  @override
  void initState() {
    super.initState();

    _notifier = widget.notifier ?? ValueNotifier<ComicSortBy?>(null);
  }

  @override
  void dispose() {
    if (widget.notifier == null) _notifier.dispose();
    super.dispose();
  }

  List<Pair<ComicSortBy>> _getSortByList(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return [
      Pair(label: t.sortPageCount, value: ComicSortBy.pageCount),
      Pair(label: t.sortPopularity, value: ComicSortBy.popularity),
      Pair(label: t.sortReviews, value: ComicSortBy.reviews),
      Pair(label: t.sortNewest, value: ComicSortBy.newest),
      Pair(label: t.sortOldest, value: ComicSortBy.oldest),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sortByList = _getSortByList(context);

    return ValueListenableBuilder(
      valueListenable: _notifier,
      builder: (context, currentSortBy, child) {
        return Wrap(
          spacing: AppSpacing.family,
          runSpacing: AppSpacing.family,
          children: sortByList.map((sortBy) {
            final isSelected = currentSortBy == sortBy.value;
            return SizedBox(
              height: ButtonSize.lg,
              child: OutlinedButton(
                onPressed: () => _notifier.value = isSelected ? null : sortBy.value,
                style:
                    OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(10),
                      ),
                    ).merge(
                      isSelected
                          ? theme.filledButtonStyles.primary
                          : theme.outlinedButtonStyles.neutral,
                    ),
                child: Text(sortBy.label),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
