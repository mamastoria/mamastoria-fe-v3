import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/comics/comic_attribute.dart';
import 'package:mama_story_flutter/providers/comics/generate_comic_provider.dart';
import 'package:mama_story_flutter/providers/masters/master_list_provider.dart';
import 'package:mama_story_flutter/repositories/generate_comic_repository.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/atoms/character_image.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';

class SelectCharacterScreen extends StatefulWidget {
  static final _characterProvider = masterListProvider(MasterPath.chars);

  const SelectCharacterScreen({super.key, required this.comicId});
  final int comicId;

  @override
  State<SelectCharacterScreen> createState() => _SelectCharacterScreenState();
}

class _SelectCharacterScreenState extends State<SelectCharacterScreen> {
  static const _gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,
    mainAxisSpacing: AppSpacing.friend,
    crossAxisSpacing: AppSpacing.friend,
    childAspectRatio: CharacterImage.ratio,
  );

  final _characterKeyNotifier = ValueNotifier<String?>(null);

  Future _executeNext(WidgetRef ref) async {
    await GenerateComicNotifier.editMutation.run(ref, (tsx) async {
      final repo = tsx.get(generateComicRepositoryProvider);
      await repo.editCharacter(
        widget.comicId,
        body: EditCharacterBody(characterKey: _characterKeyNotifier.value!),
      );
    });

    if (!mounted) return;

    SelectStorySettingRoute(comicId: widget.comicId).push(context);
  }

  @override
  void dispose() {
    super.dispose();

    _characterKeyNotifier.dispose();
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
              Text(t.selectCharacterTitle, style: tx.headlineLarge),
              const SizedBox(height: AppSpacing.family),
              Text(t.selectCharacterSubtitle),

              const SizedBox(height: AppSpacing.family),

              Consumer(
                builder: (context, ref, child) {
                  final asyncMasterCharacters = ref.watch(SelectCharacterScreen._characterProvider);

                  return Expanded(
                    child: asyncMasterCharacters.when(
                      data: (characters) => ValueListenableBuilder(
                        valueListenable: _characterKeyNotifier,
                        builder: (context, selectedCharacter, child) {
                          return GridView.builder(
                            gridDelegate: _gridDelegate,
                            itemCount: characters.list.length,
                            itemBuilder: (context, index) {
                              final character = characters.list[index];
                              final isSelected = selectedCharacter == character.key;

                              return GestureDetector(
                                onTap: () =>
                                    _characterKeyNotifier.value = isSelected ? null : character.key,
                                child: CharacterImage(isSelected: isSelected, character: character),
                              );
                            },
                          );
                        },
                      ),
                      loading: _skeletonGrid,
                      error: (e, st) => const SizedBox(),
                    ),
                  );
                },
              ),

              const SizedBox(height: AppSpacing.family),

              Consumer(
                builder: (context, ref, child) {
                  final editState = ref.watch(GenerateComicNotifier.editMutation);

                  return SizedBox(
                    height: ButtonSize.lg,
                    width: double.infinity,
                    child: ValueListenableBuilder(
                      valueListenable: _characterKeyNotifier,
                      builder: (context, selectedCharacter, child) {
                        final enabled = !editState.isPending && selectedCharacter != null;

                        return FilledButton(
                          onPressed: enabled ? () => _executeNext(ref) : null,
                          child: ButtonProgressIndicator(
                            loading: editState.isPending,
                            child: Text(t.commonNext),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _skeletonGrid() => GridView.builder(
    gridDelegate: _gridDelegate,
    itemCount: 20,
    itemBuilder: (context, index) => const AppShimmer(child: Skeleton()),
  );
}
