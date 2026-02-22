import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/service/scroll_controller_provider.dart';
import 'package:mama_story_flutter/screens/home_screen.dart' show HomeScreen;
import 'package:mama_story_flutter/screens/notification_screen.dart';
import 'package:mama_story_flutter/widgets/molecules/app_navigation_bar.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:mama_story_flutter/providers/banners/banners_provider.dart';
import 'package:mama_story_flutter/providers/comics/comics_provider.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/providers/messages/paginated_notification_provider.dart';
import 'package:mama_story_flutter/models/comics/comics.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell, required this.state});

  final StatefulNavigationShell navigationShell;
  final GoRouterState state;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  // GlobalKeys for navigation items
  final GlobalKey _createComicKey = GlobalKey();
  final GlobalKey _topUpKey = GlobalKey();
  final GlobalKey _notificationKey = GlobalKey();
  final GlobalKey _profileKey = GlobalKey();

  TutorialCoachMark? _tutorialCoachMark;
  bool _completionDialogShown = false; // Track if completion dialog has been shown

  @override
  void initState() {
    super.initState();
    // Show coachmarks after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowCoachmarks();
    });
  }

  @override
  void dispose() {
    _tutorialCoachMark?.finish();
    super.dispose();
  }

  Future<void> _checkAndShowCoachmarks() async {
    final authNotifier = ref.read(authProvider.notifier);
    final shouldShow = await authNotifier.shouldShowNavigationCoachmarks();

    if (shouldShow && mounted) {
      // Small delay to ensure widgets are rendered
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        // Ensure that the target widgets are actually visible/attached
        if (_createComicKey.currentContext == null) return;

        _showCoachmarks();
      }
    }
  }

  void _showCoachmarks() {
    final t = AppLocalizations.of(context)!;
    final targets = [
      TargetFocus(
        identify: "createComic",
        keyTarget: _createComicKey,
        alignSkip: Alignment.topRight,
        shape: ShapeLightFocus.RRect,
        radius: 12,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.tourCreateComicTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t.tourCreateComicDesc,
                      style: const TextStyle(fontSize: 14, color: AppColors.neutral70),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () => controller.next(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(t.commonContinue),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      TargetFocus(
        identify: "topUp",
        keyTarget: _topUpKey,
        alignSkip: Alignment.topRight,
        shape: ShapeLightFocus.RRect,
        radius: 12,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.tourTopUpTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t.tourTopUpDesc,
                      style: const TextStyle(fontSize: 14, color: AppColors.neutral70),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () => controller.next(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(t.commonContinue),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      TargetFocus(
        identify: "notification",
        keyTarget: _notificationKey,
        alignSkip: Alignment.topRight,
        shape: ShapeLightFocus.RRect,
        radius: 12,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.tourNotificationTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t.tourNotificationDesc,
                      style: const TextStyle(fontSize: 14, color: AppColors.neutral70),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () => controller.next(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(t.commonContinue),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      TargetFocus(
        identify: "profile",
        keyTarget: _profileKey,
        alignSkip: Alignment.topRight,
        shape: ShapeLightFocus.RRect,
        radius: 12,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.tourProfileTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t.tourProfileDesc,
                      style: const TextStyle(fontSize: 14, color: AppColors.neutral70),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () {
                          controller.next();
                          _showCompletionDialog();
                          // Mark as shown when tutorial completes
                          ref.read(authProvider.notifier).setNavigationCoachmarksShown();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(t.commonDone),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ];

    _tutorialCoachMark = TutorialCoachMark(
      targets: targets,
      colorShadow: AppColors.foreground,
      paddingFocus: 10,
      opacityShadow: 0.8,
      hideSkip: false,
      textSkip: t.commonSkip,
      textStyleSkip: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
      onFinish: () {
        ref.read(authProvider.notifier).setNavigationCoachmarksShown();
        _showCompletionDialog();
      },
      onSkip: () {
        ref.read(authProvider.notifier).setNavigationCoachmarksShown();
        _showCompletionDialog();
        return true;
      },
    );

    _tutorialCoachMark?.show(context: context);
  }

  void _showCompletionDialog() {
    final t = AppLocalizations.of(context)!;
    // Only show dialog once per session
    if (_completionDialogShown || !mounted) return;
    _completionDialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          t.tourReadyToCreateTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        content: Text(
          t.tourReadyToCreateDesc,
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              const GenerateComicRoute().push(this.context);
            },
            child: Text(
              t.commonOkReady,
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _scrollToTop(ScrollController controller) {
    if (!controller.hasClients || controller.offset == 0) return;
    controller.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _handleTap(BuildContext context, WidgetRef ref, int navigationIndex, String location) {
    if (navigationIndex == 1) {
      const GenerateComicRoute().push(context);
      return;
    }

    if (navigationIndex == 2) {
      const TopUpRoute().push(context);
      return;
    }

    int branchIndex = navigationIndex;
    if (navigationIndex > 2) {
      branchIndex = navigationIndex - 1;
    }

    // Refresh core data for the selected branch to ensure "fresh" state
    switch (branchIndex) {
      case 0: // Home
        // Refresh specific filtered lists
        ref.invalidate(comicsProvider(query: const ComicsQuery(sortBy: ComicSortBy.popularity)));

        // Refresh the main grid (based on current user query)
        final currentQuery = ref.read(comicsQueryProvider);
        ref.invalidate(comicsProvider(query: currentQuery));

        ref.invalidate(bannersProvider);
        ref.invalidate(profileProvider);
        break;
      case 2: // Notification
        ref.invalidate(paginatedNotificationProvider);
        break;
      case 3: // Profile
        ref.invalidate(profileProvider);
        ref.invalidate(comicDraftsProvider);
        break;
    }

    if (branchIndex == widget.navigationShell.currentIndex) {
      if (location != widget.state.fullPath) return context.go(location);

      final ScrollController controller = _getScrollController(
        ref,
        widget.navigationShell.currentIndex,
      );

      return _scrollToTop(controller);
    }

    widget.navigationShell.goBranch(branchIndex);
  }

  @override
  Widget build(BuildContext context) {
    // Map branch index to visual index
    int currentIndex = widget.navigationShell.currentIndex;
    if (currentIndex >= 2) {
      currentIndex += 1;
    }

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: AppNavigationBar(
        currentIndex: currentIndex,
        onTap: (index, location) => _handleTap(context, ref, index, location),
        navItemKeys: [
          GlobalKey(), // Home - no coachmark
          _createComicKey,
          _topUpKey,
          _notificationKey,
          _profileKey,
        ],
      ),
    );
  }

  ScrollController _getScrollController(WidgetRef ref, int navigationIndex) {
    late ScrollController controller;

    switch ("$navigationIndex") {
      // HOME SCREEN
      case "0":
        controller = ref.read(HomeScreen.scrollController);
        break;

      case "2":
        controller = ref.read(NotificationScreen.scrollControllerProvider);
        break;

      default:
        controller = ref.read(scrollControllerProvider("${widget.navigationShell.currentIndex}"));
        break;
    }

    return controller;
  }
}
