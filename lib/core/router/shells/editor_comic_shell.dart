import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/navigation/nav_item.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/screens/error_screen.dart';
import 'package:mama_story_flutter/screens/loading_screen.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class EditorComicShell extends ConsumerWidget {
  const EditorComicShell({super.key, required this.navigationShell, required this.comicId});

  final int comicId;
  final StatefulNavigationShell navigationShell;

  static final _navs = [
    const NavItem(icon: PhosphorIconsFill.chatsTeardrop, color: AppColors.foreground60),
    const NavItem(icon: PhosphorIconsBold.ghost, color: AppColors.secondary60),
    const NavItem(icon: PhosphorIconsFill.musicNotes, color: AppColors.quarternary),
    const NavItem(icon: PhosphorIconsFill.mountains, color: AppColors.primary60),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = ColorScheme.of(context);

    final asyncDrafts = ref.watch(comicDraftProvider(comicId));

    return asyncDrafts.when(
      data: (value) => Scaffold(
        backgroundColor: const Color(0xFFEAEEFF),
        appBar: AppBar(
          backgroundColor: cs.surface,
          foregroundColor: cs.onSurface,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(PhosphorIconsBold.x),
            onPressed: () => const CreateComicRoute().go(context),
          ),
          actions: [
            IconButton(icon: const Icon(Icons.view_timeline_outlined), onPressed: () {}),
            const IconButton(icon: Icon(PhosphorIconsBold.export), onPressed: null),
          ],
        ),

        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(child: navigationShell),
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: Container(
          color: cs.surface,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ..._navs.asMap().entries.map(
                    (nav) => IconButton(
                      onPressed: () => navigationShell.goBranch(nav.key),
                      color: nav.key == navigationShell.currentIndex
                          ? nav.value.color
                          : AppColors.neutral30,
                      icon: Icon(nav.value.icon),
                      iconSize: 32,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    color: AppColors.primary60,
                    style: theme.filledButtonStyles.primary,
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      error: (e, st) => ErrorScreen(onRetry: () => ref.refresh(comicDraftProvider(comicId).future)),
      loading: () => const LoadingScreen(),
    );
  }
}
