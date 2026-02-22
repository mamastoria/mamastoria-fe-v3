import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/controllers/set_controller.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/comics/comic_attribute.dart';
import 'package:mama_story_flutter/providers/comics/generate_comic_provider.dart';
import 'package:mama_story_flutter/providers/masters/master_list_provider.dart';
import 'package:mama_story_flutter/repositories/generate_comic_repository.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';

class SelectStorySettingScreen extends StatefulWidget {
  const SelectStorySettingScreen({super.key, required this.comicId});
  final int comicId;

  static final _backgroundProvider = masterListProvider(MasterPath.bg);

  @override
  State<SelectStorySettingScreen> createState() => _SelectStorySettingScreenState();
}

class _SelectStorySettingScreenState extends State<SelectStorySettingScreen> {
  static const _gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: AppSpacing.friend,
    crossAxisSpacing: AppSpacing.friend,
    childAspectRatio: 542 / 965,
  );

  final _controller = SetController<String>();

  @override
  void dispose() {
    super.dispose();

    _controller.dispose();
  }

  Future _executeNext(WidgetRef ref) async {
    if (_controller.selected.isEmpty) return;

    await GenerateComicNotifier.editMutation.run(ref, (tsx) async {
      final repo = tsx.get(generateComicRepositoryProvider);
      final notifier = tsx.get(generateComicProvider.notifier);

      await repo.editBackgrounds(
        widget.comicId,
        body: EditBackgroundsBody(backgroundKeys: _controller.selected.toList()),
      );

      await notifier.generateComic(widget.comicId);
    });

    if (!mounted) return;

    EditDraftTextRoute(comicId: widget.comicId).go(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final tx = TextTheme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.selectStorySettingTitle, style: tx.headlineLarge),
              const SizedBox(height: AppSpacing.family),
              Text(t.selectStorySettingSubtitle),

              const SizedBox(height: AppSpacing.family),

              Consumer(
                builder: (context, ref, child) {
                  final asyncMasterBackground = ref.watch(
                    SelectStorySettingScreen._backgroundProvider,
                  );

                  return Expanded(
                    child: asyncMasterBackground.when(
                      data: (backgrounds) => ListenableBuilder(
                        listenable: _controller,
                        builder: (context, child) => GridView.builder(
                          gridDelegate: _gridDelegate,
                          itemCount: backgrounds.list.length,
                          itemBuilder: (context, index) {
                            final background = backgrounds.list[index];
                            final isSelected = _controller.isSelected(background.key);

                            return GestureDetector(
                              onTap: () => _controller.toggle(background.key),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                decoration: BoxDecoration(
                                  border: isSelected
                                      ? Border.all(color: AppColors.primary, width: 2)
                                      : null,
                                  borderRadius: BorderRadius.circular(RadiusSize.md),
                                ),
                                child: LoadingImageNetwork(
                                  background.imageUrl,
                                  radius: RadiusSize.md - 2,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      loading: _buildGridSkeleton,
                      error: (e, st) => const SizedBox(),
                    ),
                  );
                },
              ),

              const SizedBox(height: AppSpacing.family),

              SizedBox(
                height: ButtonSize.lg,
                width: double.infinity,
                child: Consumer(
                  builder: (context, ref, child) {
                    final editState = ref.watch(GenerateComicNotifier.editMutation);

                    return ListenableBuilder(
                      listenable: _controller,
                      builder: (context, child) {
                        final enabled = !editState.isPending && _controller.selected.isNotEmpty;

                        return FilledButton(
                          onPressed: enabled ? () => _executeNext(ref) : null,
                          child: ButtonProgressIndicator(
                            loading: editState.isPending,
                            child: Text(t.selectStorySettingCta),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridSkeleton() {
    return GridView.builder(
      gridDelegate: _gridDelegate,
      itemCount: 12,
      itemBuilder: (context, index) => const AppShimmer(child: Skeleton()),
    );
  }
}
