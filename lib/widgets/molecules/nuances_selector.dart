import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';

import 'package:mama_story_flutter/core/controllers/set_controller.dart';

import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:mama_story_flutter/providers/masters/master_list_provider.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:shimmer/shimmer.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class NuancesSelector extends ConsumerStatefulWidget {
  const NuancesSelector({super.key, this.controller});

  final SetController<String>? controller;

  @override
  ConsumerState<NuancesSelector> createState() => _NuancesSelectorState();
}

class _NuancesSelectorState extends ConsumerState<NuancesSelector> {
  late SetController<String> _controller;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _controller = widget.controller ?? SetController<String>();

    // Precache all nuance images for faster loading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final imagePaths = [
        'assets/images/nuances/nuance_superhero.png',
        'assets/images/nuances/nuance_family_fiction.png',
        'assets/images/nuances/nuance_comedy.png',
        'assets/images/nuances/nuance_adventure.png',
        'assets/images/nuances/nuance_fable.png',
        'assets/images/nuances/nuance_fantasy.png',
        'assets/images/nuances/nuance_mystery.png',
        'assets/images/nuances/nuance_drama.png',
        'assets/images/nuances/nuance_education.png',
        'assets/images/nuances/nuance_history.png',
        'assets/images/nuances/nuance_culinary.png',
        'assets/images/nuances/nuance_slice_of_life.png',
      ];

      for (final path in imagePaths) {
        precacheImage(AssetImage(path), context);
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.dispose();

    if (widget.controller == null) _controller.dispose();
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

    final asyncGenres = ref.watch(masterListProvider(MasterPath.genres));

    return asyncGenres.when(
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
              height: 130,
              child: ListView.separated(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                itemCount: value.list.length,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                separatorBuilder: (context, index) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final genre = value.list[index];
                  return _GenreCard(
                    genre: genre,
                    localizedName: _getLocalizedGenreName(context, genre.name),
                    controller: _controller,
                    assetPath: _getNuanceAsset(genre.name),
                  );
                },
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
      error: (err, st) => Text(t.commonError),
      loading: _buildSkeletonList,
    );
  }

  String _getLocalizedGenreName(BuildContext context, String? name) {
    final t = AppLocalizations.of(context)!;
    final n = name?.toLowerCase() ?? '';

    if (n.contains('superhero') || n.contains('pahlawan')) {
      return t.genreSuperhero;
    }
    if (n.contains('fiksi keluarga') || n.contains('family fiction')) {
      return t.genreFamilyFiction;
    }
    if (n.contains('keluarga') || n.contains('family')) {
      return t.genreFamilyFiction;
    }
    if (n.contains('komedi') || n.contains('comedy') || n.contains('lucu')) {
      return t.genreComedy;
    }
    if (n.contains('petualangan') || n.contains('adventure')) {
      return t.genreAdventure;
    }
    if (n.contains('fabel') ||
        n.contains('animal') ||
        n.contains('hewan') ||
        n.contains('fable')) {
      return t.genreFable;
    }
    if (n.contains('fantasi') || n.contains('fantasy') || n.contains('sihir')) {
      return t.genreFantasy;
    }
    if (n.contains('misteri') || n.contains('mystery')) {
      return t.genreMystery;
    }
    if (n.contains('drama') || n.contains('inspiratif')) {
      return t.genreDrama;
    }
    if (n.contains('edukasi') || n.contains('education')) {
      return t.genreEducation;
    }
    if (n.contains('sejarah') || n.contains('history') || n.contains('legenda')) {
      return t.genreHistory;
    }
    if (n.contains('kuliner') || n.contains('masak') || n.contains('cooking')) {
      return t.genreCulinary;
    }
    if (n.contains('slice of life') || n.contains('kehidupan')) {
      return t.genreSliceOfLife;
    }

    return name ?? '';
  }

  String _getNuanceAsset(String? name) {
    final n = name?.toLowerCase() ?? '';
    if (n.contains('superhero') || n.contains('pahlawan'))
      return 'assets/images/nuances/nuance_superhero.png';
    if (n.contains('fiksi keluarga') || n.contains('family fiction'))
      return 'assets/images/nuances/nuance_family_fiction.png';
    if (n.contains('keluarga') || n.contains('family'))
      return 'assets/images/nuances/nuance_family_fiction.png';
    if (n.contains('komedi') || n.contains('comedy') || n.contains('lucu'))
      return 'assets/images/nuances/nuance_comedy.png';
    if (n.contains('petualangan') || n.contains('adventure'))
      return 'assets/images/nuances/nuance_adventure.png';
    if (n.contains('fabel') || n.contains('animal') || n.contains('hewan') || n.contains('fable'))
      return 'assets/images/nuances/nuance_fable.png';
    if (n.contains('fantasi') || n.contains('fantasy') || n.contains('sihir'))
      return 'assets/images/nuances/nuance_fantasy.png';
    if (n.contains('misteri') || n.contains('mystery'))
      return 'assets/images/nuances/nuance_mystery.png';
    if (n.contains('drama') || n.contains('inspiratif'))
      return 'assets/images/nuances/nuance_drama.png';
    if (n.contains('edukasi') || n.contains('education'))
      return 'assets/images/nuances/nuance_education.png';
    if (n.contains('sejarah') || n.contains('history') || n.contains('legenda'))
      return 'assets/images/nuances/nuance_history.png';
    if (n.contains('kuliner') || n.contains('masak') || n.contains('cooking'))
      return 'assets/images/nuances/nuance_culinary.png';
    return 'assets/images/nuances/nuance_slice_of_life.png'; // fallback (slice of life as default)
  }

  Widget _buildSkeletonList() {
    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 60,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GenreCard extends StatelessWidget {
  const _GenreCard({
    required this.genre,
    required this.localizedName,
    required this.controller,
    required this.assetPath,
  });

  final Master genre;
  final String localizedName;
  final SetController<String> controller;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    final key = genre.validKey;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final bool isSelected = controller.isSelected(key);

        return GestureDetector(
          onTap: () => controller.toggle(key),
          child: SizedBox(
            width: 80,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                          if (isSelected)
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          assetPath,
                          fit: BoxFit.cover,
                          cacheWidth: 160, // 2x for retina displays
                          cacheHeight: 160,
                          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                            if (wasSynchronouslyLoaded) return child;
                            return AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              child: frame == null
                                  ? Container(
                                      color: AppColors.neutral10,
                                      child: const Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    )
                                  : child,
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppColors.neutral10,
                              child: const Icon(
                                PhosphorIconsBold.image,
                                color: AppColors.neutral40,
                                size: 32,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(PhosphorIconsBold.check, size: 12, color: Colors.white),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  localizedName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? AppColors.primary : AppColors.neutral70,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
