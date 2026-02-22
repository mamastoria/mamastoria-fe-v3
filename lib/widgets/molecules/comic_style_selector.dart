import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/providers/masters/master_list_provider.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:shimmer/shimmer.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ComicStyleSelector extends StatefulWidget {
  const ComicStyleSelector({super.key, this.notifier});

  final ValueNotifier<String?>? notifier;

  @override
  State<ComicStyleSelector> createState() => _ComicStyleSelectorState();
}

class _ComicStyleSelectorState extends State<ComicStyleSelector> {
  late ValueNotifier<String?> _comicStyleNotifier;

  static const double _listHeight = 146;
  static const double _boxSize = 100;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _comicStyleNotifier = widget.notifier ?? ValueNotifier<String?>(null);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    if (widget.notifier == null) _comicStyleNotifier.dispose();
    super.dispose();
  }

  void _scroll(double offset) {
    _scrollController.animateTo(
      _scrollController.offset + offset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cs = ColorScheme.of(context);

    return Consumer(
      builder: (context, ref, child) {
        final asyncComicStyles = ref.watch(masterListProvider(MasterPath.styles));

        return ValueListenableBuilder(
          valueListenable: _comicStyleNotifier,
          builder: (context, value, child) => asyncComicStyles.when(
            data: (value) => Row(
              children: [
                InkWell(
                  onTap: () => _scroll(-200),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(PhosphorIconsRegular.caretLeft, color: AppColors.neutral50),
                  ),
                ),
                Expanded(
                  child: SizedBox(
                    height: _listHeight,
                    child: ListView.separated(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      itemCount: value.list.length,
                      itemBuilder: (context, index) {
                        final style = value.list[index];
                        final key = style.validKey;
                        final bool isSelected = _comicStyleNotifier.value == key;

                        return GestureDetector(
                          onTap: () {
                            if (isSelected) return;
                            _comicStyleNotifier.value = key;
                          },
                          child: SizedBox(
                            width: _boxSize,
                            child: Column(
                              spacing: AppSpacing.family,
                              children: [
                                Stack(
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      curve: Curves.easeInOut,
                                      height: _boxSize,
                                      decoration: BoxDecoration(
                                        color: AppColors.neutral10,
                                        borderRadius: BorderRadius.circular(16),
                                        border: isSelected
                                            ? Border.all(color: AppColors.primary, width: 3)
                                            : Border.all(color: Colors.transparent, width: 3),
                                        boxShadow: isSelected
                                            ? [
                                                BoxShadow(
                                                  color: AppColors.primary.withOpacity(0.4),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ]
                                            : [],
                                        image: DecorationImage(
                                          image: NetworkImage(style.imageUrl!),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.2),
                                                blurRadius: 4,
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            PhosphorIconsBold.check,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: TextStyle(
                                    color: isSelected ? AppColors.primary : cs.onSurface,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                  child: Text(
                                    "${style.name}",
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: AppSpacing.family),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _scroll(200),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(PhosphorIconsRegular.caretRight, color: AppColors.neutral50),
                  ),
                ),
              ],
            ),
            error: (err, st) => Text(t.errorGeneral),
            loading: _buildSkeleton,
          ),
        );
      },
    );
  }

  Widget _buildSkeleton() => SizedBox(
    height: _listHeight,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Column(
          spacing: AppSpacing.family,
          children: [
            Container(
              width: _boxSize,
              height: _boxSize,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            Container(
              height: 12,
              width: _boxSize / 1.5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
      ),
      separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.family),
      itemCount: 8,
    ),
  );
}
