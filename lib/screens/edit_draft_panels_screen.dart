import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/providers/comics/generate_comic_provider.dart';
import 'package:mama_story_flutter/providers/comics/review_comic_draft_provider.dart';

import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Screen untuk mengedit draft panels sebelum generate gambar
class EditDraftPanelsScreen extends ConsumerStatefulWidget {
  const EditDraftPanelsScreen({super.key, required this.comicId});

  final int comicId;

  @override
  ConsumerState<EditDraftPanelsScreen> createState() => _EditDraftPanelsScreenState();
}

class _EditDraftPanelsScreenState extends ConsumerState<EditDraftPanelsScreen> {
  bool _isGenerating = false;
  bool _hasTriggeredGeneration = false;

  @override
  void initState() {
    super.initState();

    // Sync initial lock based on current draft status to avoid duplicate triggers.
    final initialStatus = ref.read(comicDraftProvider(widget.comicId)).asData?.value?.status;
    _hasTriggeredGeneration = _isProcessingStatus(initialStatus);

    ref.listen(comicDraftProvider(widget.comicId), (previous, next) {
      final status = next.asData?.value?.status;
      final processing = _isProcessingStatus(status);
      if (mounted && _hasTriggeredGeneration != processing) {
        setState(() => _hasTriggeredGeneration = processing);
      }
    });
  }

  bool _isProcessingStatus(JobStatus? status) {
    return status == JobStatus.pending ||
        status == JobStatus.processing ||
        status == JobStatus.generatingScript ||
        status == JobStatus.processingIdea ||
        status == JobStatus.rendering ||
        status == JobStatus.queued;
  }

  Future<void> _generateComic() async {
    if (_isGenerating || _hasTriggeredGeneration) return;

    setState(() {
      _isGenerating = true;
      _hasTriggeredGeneration = true;
    });

    try {
      final notifier = ref.read(generateComicProvider.notifier);
      await notifier.generateComic(widget.comicId);

      if (!mounted) return;
      // Redirect directly to Home after starting generation
      const HomeRoute().go(context);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final data = e.response?.data.toString() ?? '';

      if (statusCode == 409 ||
          data.contains("already being processed") ||
          data.contains("sedang berjalan")) {
        // Already processing - redirect Home
        if (mounted) {
          const HomeRoute().go(context);
        }
      } else {
        if (mounted) {
          final msg = e.response?.data?['message'] ?? e.message ?? 'Unknown Error';
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $msg'), backgroundColor: Colors.red));
        }
      }
    } catch (e) {
      debugPrint("Generate error: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final draft = ref.watch(comicDraftProvider(widget.comicId)).asData?.value;
    final disableGenerate =
        _isGenerating || _hasTriggeredGeneration || _isProcessingStatus(draft?.status);
    final asyncPanels = ref.watch(draftPanelsProvider(widget.comicId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Draft'),
        centerTitle: true,
        backgroundColor: colorScheme.surface,
      ),
      body: asyncPanels.when(
        data: (data) => _buildPanelsList(data, textTheme, colorScheme),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(PhosphorIconsBold.warning, size: 48, color: Colors.orange),
              const SizedBox(height: 16),
              Text('Gagal memuat draft: $e'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.refresh(draftPanelsProvider(widget.comicId)),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.padding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Review draft di atas. Jika sudah sesuai, klik tombol di bawah untuk generate gambar komik.',
                style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.friend),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Home Icon (Left)
                  IconButton(
                    onPressed: () => const HomeRoute().go(context),
                    icon: const Icon(PhosphorIconsRegular.house, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  // Main Button
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: disableGenerate ? null : _generateComic,
                      icon: disableGenerate
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(PhosphorIconsBold.sparkle),
                      label: Text(disableGenerate ? 'Generating...' : 'Generate Komik'),
                    ),
                  ),
                  // Next Icon (Right)
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(PhosphorIconsRegular.arrowRight, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPanelsList(ComicPanels data, TextTheme textTheme, ColorScheme colorScheme) {
    final panels = data.panels ?? [];

    if (panels.isEmpty) {
      return const Center(child: Text('Tidak ada panel draft. Silakan buat cerita baru.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.padding),
      itemCount: panels.length,
      itemBuilder: (context, index) {
        final panel = panels[index];
        return _PanelCard(panel: panel, index: index, comicId: widget.comicId);
      },
    );
  }
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.panel, required this.index, required this.comicId});

  final ComicPanel panel;
  final int index;
  final int comicId;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.friend),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.friend),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Panel ${index + 1}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Halaman ${panel.pageNumber ?? 1}',
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.friend),

            // Description
            if (panel.description != null && panel.description!.isNotEmpty) ...[
              Text('Deskripsi:', style: textTheme.labelSmall?.copyWith(color: colorScheme.outline)),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(panel.description!, style: textTheme.bodyMedium),
              ),
              const SizedBox(height: AppSpacing.friend),
            ],

            // Narration
            if (panel.narration != null && panel.narration!.isNotEmpty) ...[
              Text('Narasi:', style: textTheme.labelSmall?.copyWith(color: colorScheme.outline)),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colorScheme.tertiary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(PhosphorIconsRegular.quotes, size: 16, color: colorScheme.tertiary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        panel.narration!,
                        style: textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.friend),
            ],

            // Dialogues
            if (panel.dialogue != null && (panel.dialogue as List).isNotEmpty) ...[
              Text('Dialog:', style: textTheme.labelSmall?.copyWith(color: colorScheme.outline)),
              const SizedBox(height: 4),
              ...((panel.dialogue as List).map((d) {
                final character = d['character'] ?? d['name'] ?? 'Unknown';
                final text = d['text'] ?? d['dialog'] ?? '';
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colorScheme.secondary.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        character,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(text, style: textTheme.bodyMedium),
                    ],
                  ),
                );
              })),
            ],

            // Edit button (TODO: implement panel edit)
            // OutlinedButton.icon(
            //   onPressed: () => _editPanel(context),
            //   icon: const Icon(PhosphorIconsRegular.pencil, size: 16),
            //   label: const Text('Edit Panel'),
            // ),
          ],
        ),
      ),
    );
  }
}
