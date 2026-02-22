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

class EditComicBackgroundScreen extends ConsumerStatefulWidget {
  const EditComicBackgroundScreen({super.key, required this.comicId});

  final int comicId;

  @override
  ConsumerState<EditComicBackgroundScreen> createState() => _EditComicBackgroundScreenState();
}

class _EditComicBackgroundScreenState extends ConsumerState<EditComicBackgroundScreen> {
  final Set<int> _selectedBackgroundIds = {};
  bool _isSaving = false;
  int selectedRatioIndex = 4; // default 4:3
  Color selectedBackground = const Color(0xFFFFC8D2); // pink

  static const _aspectRatios = ["1:1", "2:3", "3:2", "3:4", "4:3", "4:5"];

  Future<void> _toggleBackground(int backgroundId) async {
    setState(() {
      if (_selectedBackgroundIds.contains(backgroundId)) {
        _selectedBackgroundIds.remove(backgroundId);
      } else {
        _selectedBackgroundIds.add(backgroundId);
      }
    });
  }

  Future<void> _saveBackgrounds() async {
    // Trigger rebuild
    if (_isSaving || _selectedBackgroundIds.isEmpty) return;

    setState(() => _isSaving = true);

    try {
      final repo = ref.read(generateComicRepositoryProvider);
      await repo.editBackgrounds(
        widget.comicId,
        body: EditBackgroundsBody(backgroundKeys: _selectedBackgroundIds.map((e) => '$e').toList()),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Latar belakang berhasil disimpan'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error saving backgrounds: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan latar belakang: $e'),
            backgroundColor: Colors.red,
          ),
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

    return Column(
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.width * 0.65,
            decoration: BoxDecoration(
              color: selectedBackground,
              borderRadius: BorderRadius.circular(4),
            ),
            child: _selectedBackgroundIds.isNotEmpty
                ? Center(
                    child: Text(
                      '${_selectedBackgroundIds.length} latar dipilih',
                      style: tx.titleMedium?.copyWith(color: Colors.black54),
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 20),

        // Aspect Ratio Selector
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black12.withValues(alpha: 0.05), blurRadius: 8)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_aspectRatios.length, (index) {
              final isSelected = index == selectedRatioIndex;
              return GestureDetector(
                onTap: () => setState(() => selectedRatioIndex = index),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? Colors.green : Colors.grey.shade400,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _aspectRatios[index],
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.green : Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const Spacer(),

        // Save button
        if (_selectedBackgroundIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _saveBackgrounds,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Simpan Latar Belakang'),
              ),
            ),
          ),
        const SizedBox(height: 8),

        Container(
          color: cs.surface,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.padding,
            vertical: AppSpacing.friend,
          ),
          child: Column(
            spacing: AppSpacing.stranger,
            children: [
              Text("Latar Belakang (pilih beberapa)", style: tx.labelLarge),
              SizedBox(
                height: 80,
                child: Consumer(
                  builder: (context, ref, child) {
                    final asyncBg = ref.watch(masterListProvider(MasterPath.bg));

                    return asyncBg.when(
                      data: (value) => ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: value.list.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: AppSpacing.friend),
                        itemBuilder: (context, index) {
                          final item = value.list[index];
                          final isSelected = _selectedBackgroundIds.contains(item.id);

                          return GestureDetector(
                            onTap: () => _toggleBackground(item.id ?? 0),
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    border: isSelected
                                        ? Border.all(color: cs.primary, width: 3)
                                        : null,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LoadingImageNetwork(item.imageUrl, height: 200),
                                  ),
                                ),
                                if (isSelected)
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: cs.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.check, size: 16, color: cs.onPrimary),
                                    ),
                                  ),
                              ],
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
