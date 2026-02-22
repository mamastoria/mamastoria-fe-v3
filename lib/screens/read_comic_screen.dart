import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/providers/comics/comic_detail_provider.dart';
import 'package:mama_story_flutter/providers/comics/comic_panels_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_panel_overlay.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';

import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ReadComicScreen extends ConsumerStatefulWidget {
  const ReadComicScreen({super.key, required this.comicId});

  final int comicId;

  @override
  ConsumerState<ReadComicScreen> createState() => _ReviewDraftScreenState();
}

class _ReviewDraftScreenState extends ConsumerState<ReadComicScreen> {
  late ValueNotifier<bool> _isScrolledNotifer;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _isScrolledNotifer = ValueNotifier(false);
    _scrollController = ScrollController();

    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    super.dispose();

    _isScrolledNotifer.dispose();
    _scrollController.dispose();
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;

    const height = kToolbarHeight;

    if (_scrollController.offset > height && !_isScrolledNotifer.value) {
      _isScrolledNotifer.value = true;
    } else if (_scrollController.offset <= height && _isScrolledNotifer.value) {
      _isScrolledNotifer.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = ColorScheme.of(context);
    final t = AppLocalizations.of(context)!;

    final asyncComic = ref.watch(comicDetailProvider(widget.comicId));
    final asyncPanels = ref.watch(comicPanelsProvider(widget.comicId));
    final showWatermark = ref.watch(authProvider).value?.user?.watermark ?? true;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          ValueListenableBuilder(
            valueListenable: _isScrolledNotifer,
            builder: (context, isScrolled, child) {
              return SliverAppBar(
                floating: true,
                snap: true,
                elevation: 0,
                leading: IconButton(
                  style: theme.filledButtonStyles.light,
                  onPressed: () => context.pop(),
                  icon: const PhosphorIcon(PhosphorIconsBold.caretLeft),
                ),

                backgroundColor: Colors.transparent,
                title: Text(
                  asyncComic.value?.title ?? t.commonUntitled,
                  style: TextStyle(color: cs.surface),
                ),
                flexibleSpace: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      color: isScrolled ? Colors.black38 : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            },
          ),
          asyncPanels.when(
            data: (panels) {
              if (panels.isEmpty) {
                return SliverToBoxAdapter(
                  child: Center(
                    child: Padding(padding: const EdgeInsets.all(20.0), child: Text(t.panelEmpty)),
                  ),
                );
              }
              return SliverList.separated(
                itemCount: panels.length,
                itemBuilder: (context, index) {
                  final panel = panels[index];
                  return ComicPanelWithOverlay(panel: panel, showWatermark: showWatermark);
                },
                separatorBuilder: (context, index) => const SizedBox(height: 12),
              );
            },
            loading: () => SliverList.builder(
              itemCount: 5,
              itemBuilder: (context, index) => const Skeleton(height: 200, width: double.infinity),
            ),
            error: (e, st) =>
                SliverToBoxAdapter(child: Center(child: Text(t.panelLoadError(e.toString())))),
          ),
        ],
      ),
    );
  }
}
