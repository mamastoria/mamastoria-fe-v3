import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';

import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/comics/comic_export.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ExportComicScreen extends StatefulWidget {
  const ExportComicScreen({super.key});

  static const List<Master> _formats = [
    Master(
      name: 'PDF',
      key: ComicExportKeys.pdf,
      description: "Simpan komik dalam format PDF, cocok untuk dicetak atau dibaca offline",
    ),
    Master(
      name: 'MP4',
      key: ComicExportKeys.mp4,
      description: "Ubah komikmu jadi video animasi singkat dengan transisi halaman dan musik",
    ),
  ];

  @override
  State<ExportComicScreen> createState() => _ExportComicScreenState();
}

class _ExportComicScreenState extends State<ExportComicScreen> {
  late ValueNotifier<String?> _activeFormatKeyNotifier;

  @override
  void initState() {
    super.initState();

    _activeFormatKeyNotifier = ValueNotifier(null);
  }

  @override
  void dispose() {
    super.dispose();

    _activeFormatKeyNotifier.dispose();
  }

  void _doDownload({required String exportKey, required ComicExportData exportData}) async {
    final fileUrl = switch (exportKey) {
      ComicExportKeys.pdf => exportData.pdfUrl,
      ComicExportKeys.mp4 => exportData.videoUrl,
      _ => null,
    };

    if (fileUrl == null) return;

    if (!mounted) return;
    FileDownloadRoute($extra: fileUrl).pushReplacement(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = ColorScheme.of(context);
    final tx = TextTheme.of(context);
    final route = ExportComicRoute.fromState(GoRouterState.of(context));

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Text("Export Komik"),
        centerTitle: true,
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(PhosphorIconsBold.x)),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsGeometry.only(
            left: AppSpacing.padding,
            right: AppSpacing.padding,
            top: AppSpacing.outsider,
          ),
          child: SizedBox.expand(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Pilih Format", style: tx.titleLarge),
                  const SizedBox(height: AppSpacing.friend),

                  ValueListenableBuilder(
                    valueListenable: _activeFormatKeyNotifier,
                    builder: (context, activeKey, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.friend,
                        children: ExportComicScreen._formats.map((format) {
                          final isActive = format.key == activeKey;

                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            splashColor: AppColors.primary10,
                            highlightColor: AppColors.primary20,
                            onTap: () => _activeFormatKeyNotifier.value = format.key,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              padding: const EdgeInsets.all(AppSpacing.padding),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isActive ? AppColors.primary : AppColors.foreground10,
                                  width: isActive ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                spacing: AppSpacing.family / 2,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${format.name}",
                                    style: tx.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                                  ),
                                  Text(
                                    "${format.description}",
                                    style: tx.bodySmall?.copyWith(color: AppColors.neutral70),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsetsGeometry.symmetric(horizontal: AppSpacing.padding),
          child: Row(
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
                child: ValueListenableBuilder(
                  valueListenable: _activeFormatKeyNotifier,
                  builder: (context, key, child) {
                    return FilledButton(
                      onPressed: key == null
                          ? null
                          : () => _doDownload(exportKey: key, exportData: route.$extra),
                      child: const ButtonProgressIndicator(
                        loading: false,
                        child: Text("Export Komik"),
                      ),
                    );
                  },
                ),
              ),
              // Next Icon (Right)
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(PhosphorIconsRegular.arrowRight, size: 24),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
