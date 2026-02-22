import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';

import 'package:mama_story_flutter/core/controllers/set_controller.dart';
import 'package:mama_story_flutter/core/router/routes.dart';

import 'package:mama_story_flutter/models/comics/comic_story_summary.dart';
import 'package:mama_story_flutter/repositories/generate_comic_repository.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';

import 'package:mama_story_flutter/widgets/molecules/comic_style_selector.dart';
import 'package:mama_story_flutter/widgets/molecules/story_idea_record_button.dart';
import 'package:mama_story_flutter/widgets/molecules/nuances_selector.dart';
import 'package:mama_story_flutter/providers/masters/master_list_provider.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:mama_story_flutter/models/masters/master.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class GenerateComicScreen extends StatefulWidget {
  const GenerateComicScreen({super.key, this.comicId});

  final int? comicId;

  @override
  State<GenerateComicScreen> createState() => _GenerateComicScreenState();
}

class _GenerateComicScreenState extends State<GenerateComicScreen> {
  final _ideaController = TextEditingController();
  final _pageCountController = TextEditingController();
  final _nuanceController = SetController<String>();
  final _styleNotifier = ValueNotifier<String?>(null);
  bool _isLoading = false;

  late Listenable _nextButtonListenable;

  @override
  void initState() {
    super.initState();

    _nextButtonListenable = Listenable.merge([
      _ideaController,
      _pageCountController,
      _nuanceController,
      _styleNotifier,
    ]);

    _pageCountController.text = "18";
  }

  @override
  void dispose() {
    super.dispose();

    _pageCountController.dispose();
    _nuanceController.dispose();
    _styleNotifier.dispose();
    _ideaController.dispose();
  }

  bool get isValid =>
      _ideaController.text.trim().length >= 10 &&
      (_pageCountController.text.isNotEmpty && int.tryParse(_pageCountController.text)! > 0) &&
      _nuanceController.selected.isNotEmpty &&
      _styleNotifier.value != null;

  Future<void> _executeGenerateIdea(WidgetRef ref) async {
    if (_isLoading) return;

    // Check credit token first
    final authState = ref.read(authProvider);
    final currentCredit = authState.value?.user?.kredit ?? 0.0;
    final cost = CreditService.getCreditRequirement('create_comic');

    if (currentCredit < cost) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Kredit token tidak cukup. Anda memerlukan minimal '
            '${CreditService.formatCredit(cost)} token untuk membuat komik.',
          ),
          backgroundColor: AppColors.secondary,
        ),
      );

      // Redirect to top-up page after showing message
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      const TopUpRoute().push(context);
      return;
    }

    final idea = _ideaController.text.trim();

    // Validate story idea minimum length (API requirement: min 10 characters)
    if (idea.length < 10) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ide cerita harus minimal 10 karakter'),
          backgroundColor: AppColors.secondary,
        ),
      );
      return;
    }

    // Set loading state
    setState(() => _isLoading = true);

    try {
      final repo = ref.read(generateComicRepositoryProvider);

      // Resolve IDs from Keys
      final stylesList = ref.read(masterListProvider(MasterPath.styles)).value?.list ?? [];
      final genresList = ref.read(masterListProvider(MasterPath.genres)).value?.list ?? [];

      int? styleId;
      if (_styleNotifier.value != null) {
        final selectedStyle = stylesList.firstWhere(
          (e) => e.validKey == _styleNotifier.value,
          orElse: () => const Master(),
        );
        styleId = selectedStyle.id;
      }

      final List<int> genreIds = [];
      for (final key in _nuanceController.selected) {
        final genre = genresList.firstWhere((e) => e.validKey == key, orElse: () => const Master());
        if (genre.id != null) {
          genreIds.add(genre.id!);
        }
      }

      final body = ComicStorySummaryBody(
        storyIdea: idea,
        styleId: styleId,
        genreIds: genreIds,
        pageCount: int.tryParse(_pageCountController.text),
      );

      // Create story idea
      final comic = await repo.createIdea(body: body);
      debugPrint("createIdea response: ${comic.toJson((v) => v.toJson())}");

      final comicId = comic.data!.id;

      if (comicId == null) {
        throw Exception('Comic ID is null after story-idea creation');
      }

      final profileRepo = ref.read(profileRepositoryProvider);
      await ref
          .read(authProvider.notifier)
          .updateCredit(
            amount: cost,
            description: 'Buat draft cerita (ID: $comicId)',
            repo: profileRepo,
            type: 'subtract',
          );

      // Navigate to edit draft screen (tips will be shown there)
      if (!mounted) return;
      EditDraftTextRoute(comicId: comicId).go(context);
    } catch (e) {
      debugPrint("Error in _executeGenerateIdea: $e");

      if (!mounted) return;

      final errorMsg = e.toString();
      final isSensitiveContent =
          errorMsg.contains("sensitive content") || errorMsg.contains("violates policy");

      final displayMessage = isSensitiveContent
          ? AppLocalizations.of(context)!.editDraftScriptFailed
          : 'Gagal membuat komik: $errorMsg';

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(displayMessage), backgroundColor: AppColors.secondary));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: false,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(PhosphorIconsRegular.arrowLeft, color: AppColors.neutral70, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          t.generateComicAppBarTitle,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.neutral70,
          ),
        ),
        centerTitle: true,
      ),
      body: AbsorbPointer(
        absorbing: _isLoading,
        child: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/images/n_bg_clean.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.primary10, AppColors.primary5, Colors.white],
                    ),
                  ),
                ),
              ),
            ),

            // Main Content
            SafeArea(
              child: Column(
                children: [
                  // Form Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        // spacing: 20, // This is not a standard Column property. Assuming it's a custom Column or needs to be replaced with SizedBox.
                        children: [
                          // Step 1: Story Input
                          _buildStepCard(
                            stepNumber: 1,
                            title: t.generateComicTitle,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.neutral20, width: 1),
                                  ),
                                  child: TextField(
                                    controller: _ideaController,
                                    style: textTheme.bodyMedium?.copyWith(height: 1.5),
                                    decoration: InputDecoration(
                                      filled: false,
                                      border: InputBorder.none,
                                      hintText: t.hintStoryIdea,
                                      hintStyle: textTheme.bodyMedium?.copyWith(
                                        color: AppColors.neutral40,
                                        fontSize: 14,
                                      ),
                                      contentPadding: const EdgeInsets.all(16),
                                    ),
                                    maxLines: 5,
                                    minLines: 4,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        t.hintStoryIdeaTip,
                                        style: TextStyle(
                                          color: AppColors.neutral50,
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    StoryIdeaRecordButton(
                                      onDoneRecorded: (data) {
                                        if (data.storyIdeaText.isNotEmpty) {
                                          final text = _ideaController.text;
                                          _ideaController.text = text.isEmpty
                                              ? data.storyIdeaText
                                              : "$text ${data.storyIdeaText}";
                                        }
                                      },
                                      size: 32,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16), // Reduced spacing
                          // Step 2: Style Selection
                          _buildStepCard(
                            stepNumber: 2,
                            title: t.commonSelectStyle,
                            child: SizedBox(
                              height: 160, // Increased height to fit content
                              child: ComicStyleSelector(notifier: _styleNotifier),
                            ),
                          ),
                          const SizedBox(height: 16), // Reduced spacing
                          // Step 3: Nuance Selection
                          _buildStepCard(
                            stepNumber: 3,
                            title: t.commonSelectGenre,
                            child: SizedBox(
                              height: 160, // Increased height to fit content
                              child: NuancesSelector(controller: _nuanceController),
                            ),
                          ),

                          const SizedBox(height: 80), // Reduced space for button
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Navigation Buttons
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  24,
                  24,
                  24,
                  8 + MediaQuery.of(context).padding.bottom + 12,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.0),
                      Colors.white.withOpacity(0.8),
                      Colors.white,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
                child: Consumer(
                  builder: (context, ref, child) {
                    return ListenableBuilder(
                      listenable: _nextButtonListenable,
                      builder: (context, value) {
                        final enabled = isValid && !_isLoading;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Navigation + Main Button Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Home Icon Button (left)
                                IconButton(
                                  onPressed: () => const HomeRoute().go(context),
                                  icon: Icon(
                                    PhosphorIconsRegular.house,
                                    size: 24,
                                    color: AppColors.primary,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                ),

                                // Main Create Button
                                Expanded(
                                  child: FilledButton(
                                    onPressed: enabled ? () => _executeGenerateIdea(ref) : null,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      disabledBackgroundColor: AppColors.neutral30,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                        horizontal: 24,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: enabled ? 6 : 0,
                                      shadowColor: AppColors.primary.withOpacity(0.4),
                                    ),
                                    child: _isLoading
                                        ? const SizedBox(
                                            height: 22,
                                            width: 22,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(PhosphorIconsBold.palette, size: 20),
                                              const SizedBox(width: 8),
                                              Flexible(
                                                child: Text(
                                                  t.commonCreateComicNow,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: 0.3,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),

                                // Next Icon Button (right)
                                IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: Icon(
                                    PhosphorIconsRegular.arrowRight,
                                    size: 24,
                                    color: AppColors.primary,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard({required int stepNumber, required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12), // Reduced padding for more compact card
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    "$stepNumber",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
