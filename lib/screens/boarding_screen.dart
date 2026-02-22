import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/widgets/atoms/boarding_progress.dart';
import 'package:mama_story_flutter/widgets/molecules/boarding_item.dart';

class BoardingScreen extends StatefulWidget {
  const BoardingScreen({super.key});

  @override
  State<BoardingScreen> createState() => _BoardingScreenState();
}

class _BoardingScreenState extends State<BoardingScreen> {
  static const _duration = Duration(milliseconds: 300);
  static const _curve = Curves.easeInOut;

  double progress = 0.0;

  late PageController _pageController;

  @override
  void initState() {
    super.initState();

    _pageController = PageController();

    _pageController.addListener(_handlePageChange);
  }

  void _handlePageChange() {
    setState(() {
      progress = (_pageController.page ?? 0) / 2; // Assuming 3 pages (0, 1, 2)
    });
  }

  @override
  void dispose() {
    _pageController
      ..removeListener(_handlePageChange)
      ..dispose();

    super.dispose();
  }

  void _next() => _pageController.nextPage(duration: _duration, curve: _curve);
  void _prev() => _pageController.previousPage(duration: _duration, curve: _curve);

  void _handleNextBoardingItem({bool isLastPage = false}) =>
      isLastPage ? const LoginRoute().go(context) : _next();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final currentPage = _pageController.hasClients ? (_pageController.page ?? 0).round() + 1 : 1;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _prev();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: currentPage <= 1 ? null : _prev,
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              disabledForegroundColor: Colors.white38,
              foregroundColor: theme.colorScheme.surface,
            ),
          ),
          title: BoardingProgress(progress: progress),
          actionsPadding: const EdgeInsets.only(right: 8),
          actions: [
            SizedBox(
              width: 48,
              child: Center(
                child: Text("$currentPage/3", style: const TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        body: PageView(
          physics: const NeverScrollableScrollPhysics(),
          controller: _pageController,
          allowImplicitScrolling: false,
          children: [
            BoardingItem(
              title: t.onboardingPage1Title,
              subtitle: t.onboardingPage1Subtitle,
              imagePath: 'assets/images/boarding-1.png',
              color: AppColors.secondary,
              onNext: _handleNextBoardingItem,
            ),
            BoardingItem(
              title: t.onboardingPage2Title,
              subtitle: t.onboardingPage2Subtitle,
              imagePath: 'assets/images/boarding-2.png',
              color: AppColors.foreground,
              onNext: _handleNextBoardingItem,
            ),
            BoardingItem(
              title: t.onboardingPage3Title,
              subtitle: t.onboardingPage3Subtitle,
              imagePath: 'assets/images/boarding-3.png',
              ctaText: t.onboardingToLoginAction,
              onNext: () {
                _handleNextBoardingItem(isLastPage: true);
              },
            ),
          ],
        ),
      ),
    );
  }
}
