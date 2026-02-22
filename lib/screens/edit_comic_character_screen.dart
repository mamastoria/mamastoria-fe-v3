import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/models/comics/comic_attribute.dart';
import 'package:mama_story_flutter/providers/masters/master_list_provider.dart';
import 'package:mama_story_flutter/repositories/generate_comic_repository.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/error_general_text.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/loading_image_network.dart';

class EditComicCharacterScreen extends ConsumerStatefulWidget {
  const EditComicCharacterScreen({super.key, required this.comicId});

  final int comicId;

  @override
  ConsumerState<EditComicCharacterScreen> createState() => _EditComicCharacterScreenState();
}

class _EditComicCharacterScreenState extends ConsumerState<EditComicCharacterScreen> {
  String? _selectedCharacterKey;
  bool _isSaving = false;

  static const Color _background = Color(0xFFFFC8D2);
  static const double _widthFactor = 0.9;
  static const double _heightFactor = 0.65;

  Future<void> _saveCharacter(String characterKey) async {
    if (_isSaving) return;

    setState(() {
      _selectedCharacterKey = characterKey;
      _isSaving = true;
    });

    try {
      final repo = ref.read(generateComicRepositoryProvider);
      await repo.editCharacter(widget.comicId, body: EditCharacterBody(characterKey: characterKey));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Karakter berhasil disimpan'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error saving character: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan karakter: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    final tx = TextTheme.of(context);
    final media = MediaQuery.of(context);

    return Column(
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: media.size.width * _widthFactor,
            height: media.size.width * _heightFactor,
            decoration: BoxDecoration(color: _background, borderRadius: BorderRadius.circular(4)),
            child: _selectedCharacterKey != null
                ? Center(
                    child: Text(
                      'Karakter: $_selectedCharacterKey',
                      style: tx.titleMedium?.copyWith(color: Colors.black54),
                    ),
                  )
                : null,
          ),
        ),

        const Spacer(),

        // Loading indicator
        if (_isSaving)
          const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()),

        Container(
          color: cs.surface,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.padding,
            vertical: AppSpacing.friend,
          ),
          child: Column(
            spacing: AppSpacing.stranger,
            children: [
              Text("Karakter", style: tx.labelLarge),
              SizedBox(
                height: 80,
                child: Consumer(
                  builder: (context, ref, child) {
                    final asyncChars = ref.watch(masterListProvider(MasterPath.chars));

                    return asyncChars.when(
                      data: (value) => ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: value.list.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: AppSpacing.friend),
                        itemBuilder: (context, index) {
                          final item = value.list[index];
                          final isSelected = _selectedCharacterKey == item.key;

                          return GestureDetector(
                            onTap: _isSaving ? null : () => _saveCharacter(item.key ?? ''),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border: isSelected ? Border.all(color: cs.primary, width: 3) : null,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LoadingImageNetwork(item.imageUrl, height: 200),
                              ),
                            ),
                          );
                        },
                      ),
                      error: (e, st) => ErrorGeneralText(e, st),
                      loading: () => AppShimmer(
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: 12,
                          itemBuilder: (context, index) =>
                              const Skeleton(width: 50, height: 200, radius: 4),
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: AppSpacing.friend),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
