import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/comics/comic_attribute.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/comics/comic_panels.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/providers/comics/generate_comic_provider.dart';
import 'package:mama_story_flutter/providers/comics/review_comic_draft_provider.dart';
import 'package:mama_story_flutter/repositories/generate_comic_repository.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/services/credit_service.dart';
import 'dart:async';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

part 'edit_draft_text_screen.g.dart';

// Provider for filtering outstanding drafts
@riverpod
Future<List<ComicDraftCompact>> outstandingDrafts(Ref ref) async {
  final draftsState = await ref.watch(comicDraftsProvider.future);
  final allDrafts = draftsState.list;

  // Filter drafts that are PENDING, PROCESSING, or SCRIPT_READY
  final outstanding = allDrafts
      .where(
        (draft) =>
            draft.status == JobStatus.pending ||
            draft.status == JobStatus.processing ||
            draft.status == JobStatus.scriptReady ||
            draft.status == JobStatus.generatingScript ||
            draft.status == JobStatus.processingIdea ||
            draft.status == JobStatus.rendering,
      )
      .toList();

  // Sort by comicId descending (newest first)
  outstanding.sort((a, b) => (b.comicId ?? 0).compareTo(a.comicId ?? 0));

  return outstanding;
}

/// Screen untuk edit draft sebelum generate - menampilkan summary dan panels
class EditDraftTextScreen extends ConsumerStatefulWidget {
  const EditDraftTextScreen({super.key, required this.comicId, this.summary});

  final int comicId;
  final String? summary;

  @override
  ConsumerState<EditDraftTextScreen> createState() => _EditDraftTextScreenState();
}

class _EditDraftTextScreenState extends ConsumerState<EditDraftTextScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TextEditingController _summaryController;
  late TabController _tabController;
  bool _isGenerating = false;
  bool _hasTriggeredGeneration = false;
  bool _hasRefunded = false;
  bool _isDialogShown = false; // Add this flag
  bool _isRefreshing = false; // Prevent overlapping refresh calls
  Timer? _progressTimer;
  int _elapsedSeconds = 0;
  static const int _maxPollingDuration = 180; // 3 minutes max polling
  int _pollingAttempts = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 2, vsync: this);

    String initialText = widget.summary ?? '';
    if (initialText.isEmpty) {
      final draft = ref.read(comicDraftProvider(widget.comicId)).asData?.value;
      if (draft?.summary?.isNotEmpty == true) {
        initialText = draft!.summary!;
      }
    }

    _summaryController = TextEditingController(text: initialText);
    // Listen to changes to enable/disable button based on content edits
    _summaryController.addListener(() {
      if (mounted) setState(() {});
    });

    // Lock the generate button if this draft is already being processed to avoid double triggers.
    final initialDraft = ref.read(comicDraftProvider(widget.comicId)).asData?.value;
    final initialStatus = initialDraft?.status;
    _hasTriggeredGeneration = _isProcessingStatus(initialStatus);

    // Check if draft is still PENDING - if so, show progress dialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowProgressDialog();
      _startPollingIfNeeded();
    });
  }

  void _checkAndShowProgressDialog() {
    final draft = ref.read(comicDraftProvider(widget.comicId)).asData?.value;
    if (draft == null) return;

    final panelsCount = draft.panels?.length ?? 0;

    // Check if genuinely finished (18 panels)
    if (panelsCount == 18) {
      _stopPolling();
      _hideLoadingDialog();
      return;
    }

    // We treat SCRIPT_READY as processing if panels are not yet 18
    final isProcessingStatus =
        draft.status == JobStatus.pending ||
        draft.status == JobStatus.processing ||
        draft.status == JobStatus.generatingScript ||
        draft.status == JobStatus.processingIdea ||
        draft.status == JobStatus.rendering;

    if (panelsCount != 18 && isProcessingStatus) {
      // Loading dialog disabled
      // _showLoadingDialog();
    } else if (draft.status == JobStatus.scriptFailed ||
        draft.status == JobStatus.failed ||
        draft.status == JobStatus.renderFailed ||
        draft.status == JobStatus.cancelled ||
        draft.status == JobStatus.partiallyFailed) {
      _hideLoadingDialog();
    }
  }

  void _startPollingIfNeeded() {
    if (_progressTimer != null) return;

    _elapsedSeconds = 0;
    _pollingAttempts = 0;

    _progressTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (!mounted) {
        _stopPolling();
        return;
      }

      // Skip if already refreshing to prevent overlapping requests
      if (_isRefreshing) {
        debugPrint("⏭️ Skipping poll - refresh already in progress");
        return;
      }

      _elapsedSeconds += 10;
      _pollingAttempts++;

      // Stop polling after max duration to prevent infinite loops
      if (_elapsedSeconds >= _maxPollingDuration) {
        debugPrint("⚠️ Polling stopped: reached max duration (${_maxPollingDuration}s)");
        _stopPolling();
        return;
      }

      try {
        _isRefreshing = true;
        // Refresh draft provider only to check status
        await ref.refresh(comicDraftProvider(widget.comicId).future);
      } catch (e) {
        debugPrint("Polling error: $e");
      } finally {
        _isRefreshing = false;
      }
    });
  }

  void _stopPolling() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  void _showLoadingDialog() {
    if (_isDialogShown) return;
    _isDialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _LoadingProgressDialog(
          loadingMessage: AppLocalizations.of(context)!.editDraftLoadingMessage,
        );
      },
    ).then((_) {
      // If dialog is dismissed by any other means, sync state
      if (mounted) {
        _isDialogShown = false;
      }
    });
  }

  void _hideLoadingDialog() {
    if (_isDialogShown && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      _isDialogShown = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only respond to lifecycle changes if this screen is currently active
    final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? false;
    if (!isCurrentRoute) return;

    if (state == AppLifecycleState.resumed) {
      debugPrint("App Resumed: Refreshing draft data...");
      // Gently refresh data when app comes to foreground
      // Use refresh instead of invalidate to avoid cancelling in-flight requests
      Future.microtask(() {
        if (mounted) {
          ref.refresh(comicDraftProvider(widget.comicId).future);
          _startPollingIfNeeded();
          _checkAndShowProgressDialog();
        }
      });
    } else if (state == AppLifecycleState.paused) {
      debugPrint("App Paused: Stopping polling...");
      _stopPolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _summaryController.dispose();
    _tabController.dispose();
    _stopPolling();
    _hideLoadingDialog();
    super.dispose();
  }

  bool _isRecovering = false; // Add state variable

  Future<void> _recoverJob() async {
    if (_isRecovering || _isGenerating) return; // Prevent double clicks

    setState(() {
      _isRecovering = true;
      _isGenerating = true;
      _hasTriggeredGeneration = true;
      _hasRefunded = true; // Prevent refund loop during recovery attempt
    });

    try {
      debugPrint("Attempting to recover failed job with complete panels...");
      final repo = ref.read(generateComicRepositoryProvider);
      await repo.recoverFailedJob(widget.comicId);

      // Deduct credit for recovery (since it was refunded on failure)
      final creditCost = CreditService.getCreditRequirement('create_comic');
      await ref
          .read(authProvider.notifier)
          .updateCredit(
            amount: creditCost,
            description: 'Recover Comic Generation (ID: ${widget.comicId})',
            repo: ref.read(profileRepositoryProvider),
            type: 'subtract',
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Recovering complete comic..."),
            backgroundColor: Colors.blue,
          ),
        );
      }

      // Resume polling to check if status updates to completed
      _startPollingIfNeeded();
    } catch (e) {
      debugPrint("Recovery failed: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Recovery failed: $e"), backgroundColor: Colors.red));
        // Reset flags on immediate failure so user can try again
        setState(() {
          _hasTriggeredGeneration = false;
          _isGenerating = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRecovering = false;
        });
      }
    }
  }

  Future<void> _generateComic() async {
    if (_isGenerating || _hasTriggeredGeneration) return;

    setState(() {
      _isGenerating = true;
      _hasTriggeredGeneration = true;
      _hasRefunded = false;
    });

    // Loading dialog disabled
    // _showLoadingDialog(); // Show dialog immediately
    _startPollingIfNeeded(); // Start polling for script ready status

    try {
      // Save summary first if changed
      final text = _summaryController.text;
      if (text.isNotEmpty && text != (widget.summary ?? '')) {
        final repo = ref.read(generateComicRepositoryProvider);
        await repo.editDraftText(widget.comicId, body: EditDraftTextBody(summary: text));
      }

      // Trigger generation in background (fire-and-forget)
      final comicId = widget.comicId;
      ref
          .read(generateComicProvider.notifier)
          .generateComic(comicId)
          .then((_) {
            debugPrint("Generate comic completed for ID: $comicId");
          })
          .catchError((e) {
            debugPrint("Generate comic error for ID: $comicId - $e");
            _stopPolling();
          });

      // Show brief notification only
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.msgComicGeneratingWait),
          duration: const Duration(seconds: 2),
        ),
      );

      // Redirect user back to Home after triggering generation
      const HomeRoute().go(context);
    } catch (e) {
      debugPrint("Error in _generateComic: $e");
      _stopPolling();
      if (mounted) {
        final errorMsg = e.toString();
        final isSensitiveContent =
            errorMsg.contains("sensitive content") || errorMsg.contains("violates policy");

        // We use msgFailedToSave for generic errors, but show specific message for policy violations
        final displayMessage = isSensitiveContent
            ? AppLocalizations.of(context)!.editDraftScriptFailed
            : AppLocalizations.of(context)!.msgFailedToSave(errorMsg);

        if (mounted) {
          setState(() => _hasTriggeredGeneration = false);
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(displayMessage), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    // Listen for status changes and show progress dialog if needed
    ref.listen(comicDraftProvider(widget.comicId), (previous, next) {
      next.whenData((draft) {
        if (draft == null) return;

        final prevDraft = previous?.asData?.value;
        final panelsCount = draft.panels?.length ?? 0;
        final prevPanelsCount = prevDraft?.panels?.length ?? 0;

        // 1. Check for success transition
        final isCurrentlyReady = draft.status == JobStatus.scriptReady || panelsCount == 18;
        final wasReady = prevDraft?.status == JobStatus.scriptReady || prevPanelsCount == 18;

        if (isCurrentlyReady) {
          _stopPolling();
          _hideLoadingDialog();

          if (mounted && _hasTriggeredGeneration) {
            setState(() => _hasTriggeredGeneration = false);
          }

          if (!wasReady && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.msgStoryGeneratedSuccess),
                backgroundColor: Colors.green,
              ),
            );

            if (draft.summary?.isNotEmpty == true) {
              _summaryController.text = draft.summary!;
            }
            ref.invalidate(draftPanelsProvider(widget.comicId));
            _tabController.animateTo(1);
          }
          return;
        }

        // 2. Check for failure transition
        final isFailure =
            draft.status == JobStatus.scriptFailed ||
            draft.status == JobStatus.failed ||
            draft.status == JobStatus.renderFailed ||
            draft.status == JobStatus.cancelled ||
            draft.status == JobStatus.partiallyFailed;

        if (isFailure && (previous?.asData?.value?.status != draft.status)) {
          // Check for Recovery Condition: Failed but has 18 panels
          if (panelsCount == 18) {
            _recoverJob();
            return;
          }

          _stopPolling();
          _hideLoadingDialog();

          // Fix: Only refund if this SPECIFIC screen instance triggered the generation.
          // This prevents double refunds if the user reopens a failed draft or if the listener fires multiple times.
          if (mounted && _hasTriggeredGeneration && !_hasRefunded) {
            setState(() {
              _hasTriggeredGeneration = false;
              _hasRefunded = true;
            });

            // Calculate refund amount
            final refundValue = CreditService.getCreditRequirement('create_comic');

            // Extract specific error from meta if available
            String errorReason = "Gagal generate story idea";
            if (draft.meta != null && draft.meta!['error'] != null) {
              final rawError = draft.meta!['error'].toString();
              // Clean up error message for display
              // Use Regex to capture meaningful message if it's a JSON error structure
              final RegExp regExp = RegExp(r'"message":\s*"(.*?)"');
              final match = regExp.firstMatch(rawError);
              if (match != null) {
                errorReason = match.group(1) ?? rawError;
              } else {
                // Fallback: truncate if too long
                errorReason = rawError.length > 100 ? "${rawError.substring(0, 100)}..." : rawError;
              }
            }

            // Refund tokens
            // Using skipReferralCheck: true to prevent system from treating this as a Top Up
            ref
                .read(authProvider.notifier)
                .updateCredit(
                  amount: refundValue,
                  description: 'Refund Comic Generation (ID: ${widget.comicId}) - Failed',
                  repo: ref.read(profileRepositoryProvider),
                  type: 'add',
                  skipReferralCheck: true,
                )
                .then((_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "$errorReason. ${CreditService.formatCredit(refundValue)} tokens refunded.",
                        ),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 6), // Longer duration to read error
                      ),
                    );
                  }
                })
                .catchError((e) {
                  debugPrint("Refund failed: $e");
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(errorReason), backgroundColor: Colors.red),
                    );
                  }
                });
          } else if (mounted) {
            // If not triggered by us (e.g. just opened a failed draft), just show error without refunding again
            // Check if we haven't shown this error recently to avoid spam (optional, but good UX)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Gagal generate story idea"), backgroundColor: Colors.red),
            );
          }

          return;
        }

        // 3. Handle processing state updates
        final isProcessing = _isProcessingStatus(draft.status);
        if (mounted && _hasTriggeredGeneration != isProcessing) {
          setState(() => _hasTriggeredGeneration = isProcessing);
        }

        if (panelsCount != 18 && isProcessing && !_isGenerating) {
          // Loading dialog disabled
          // if (!_isDialogShown) {
          //   _showLoadingDialog();
          // }
          _startPollingIfNeeded();
        }

        if (draft.summary?.isNotEmpty == true && _summaryController.text != draft.summary) {
          _summaryController.text = draft.summary!;
        }
      });
    });

    // Watch draft status for real-time updates
    final draftAsync = ref.watch(comicDraftProvider(widget.comicId));

    return draftAsync.when(
      data: (draft) {
        if (draft == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context)!.editDraftComicNumber(widget.comicId)),
            ),
            body: Center(child: Text(AppLocalizations.of(context)!.commonDataNotFound)),
          );
        }
        return _buildScaffold(context, colorScheme, draft);
      },
      loading: () => Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.editDraftComicNumber(widget.comicId)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.editDraftComicNumber(widget.comicId)),
        ),
        body: Center(
          child: Text(AppLocalizations.of(context)!.commonErrorLoading(error.toString())),
        ),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context, ColorScheme colorScheme, ComicDraft draft) {
    // Sync controller with draft summary if controller is empty and draft has summary
    // This handles the case where data loads after initState but ref.listen doesn't align or missed it
    if (draft.summary?.isNotEmpty == true && _summaryController.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _summaryController.text.isEmpty && draft.summary!.isNotEmpty) {
          _summaryController.text = draft.summary!;
        }
      });
    }

    final panelsCount = draft.panels?.length ?? 0;
    final isProcessing =
        panelsCount != 18 && // Use panels count as primary indicator for processing view
        // removed !hasSummary check so processing view shows even if summary exists
        (draft.status == JobStatus.pending ||
            draft.status == JobStatus.processing ||
            draft.status == JobStatus.generatingScript ||
            draft.status == JobStatus.processingIdea ||
            draft.status == JobStatus.rendering);

    // Also update this variable to ensure button unlocks
    // Fix: If script is fully ready (SCRIPT_READY/18 panels), allow generation regardless of stale _hasTriggeredGeneration state
    // This allows the user to click proceed even if the state got stuck previously.
    final isScriptReady = draft.status == JobStatus.scriptReady || panelsCount >= 9;

    // Auto switch to panels tab if this is the first time it becomes ready
    if (isScriptReady && _tabController.index == 0 && !_hasTriggeredGeneration) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _tabController.index == 0) {
          _tabController.animateTo(1);
        }
      });
    }

    // Fix: If script FAILED, disable button until user changes the text.
    // This prevents spamming logic that leads to constant failures (e.g. sensitive content).
    final isScriptFailed =
        draft.status == JobStatus.scriptFailed ||
        draft.status == JobStatus.failed ||
        draft.status == JobStatus.partiallyFailed;

    final hasContentChanged = _summaryController.text.trim() != (draft.summary?.trim() ?? '');

    // We allow generation if the script is ready, OR if it failed and content changed,
    // OR if we want to force regenerate (even if rendering).

    // --- RECOVERY LOGIC ---
    // If status is FAILED but we actually have 18 panels, we should allow recovery manually
    // BUT only if we haven't already triggered implied generation/recovery
    final canRecover = (isScriptFailed) && panelsCount == 18 && !_hasTriggeredGeneration;

    final disableGenerate =
        (draft.status == JobStatus.rendering) ||
        (!canRecover &&
            (_isGenerating ||
                (isProcessing && !hasContentChanged && !isScriptReady) ||
                (isScriptFailed && !hasContentChanged)));

    // Only lock button if genuinely processing, but if SCRIPT_READY and we have content (summary), we should allow generating
    // Wait, if 18 panels are NOT there, we shouldn't allow generating?
    // The previous logic locked it. Let's keep it locked if "isProcessing" is true.

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(PhosphorIconsRegular.arrowLeft, color: colorScheme.onSurface),
          onPressed: () {
            debugPrint("Navigating to My Comics");
            const CreateComicRoute().go(context);
          },
        ),
        centerTitle: true,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.editDraftTitle(draft.comicId ?? widget.comicId)),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: () {
                ref.invalidate(comicDraftProvider(widget.comicId));
                ref.invalidate(draftPanelsProvider(widget.comicId));
                if (mounted) setState(() => _hasTriggeredGeneration = false);
                _startPollingIfNeeded();
              },
              icon: const Icon(PhosphorIconsRegular.arrowClockwise, size: 16),
              label: Text(AppLocalizations.of(context)!.editDraftRefresh),
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        actions: [
          // Draft selector dropdown
          _buildDraftSelector(context, colorScheme),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              text: AppLocalizations.of(context)!.editDraftSummary,
              icon: const Icon(PhosphorIconsRegular.textT, size: 18),
            ),
            Tab(
              text: AppLocalizations.of(context)!.editDraftPanels,
              icon: const Icon(PhosphorIconsRegular.gridFour, size: 18),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildBackendStatusBar(colorScheme, draft.status, isProcessing),
          // Processing indicator banner
          if (isProcessing)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                border: Border(bottom: BorderSide(color: colorScheme.primary, width: 2)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // Tampilkan pesan dinamis berdasarkan status
                          (draft.status == JobStatus.rendering || draft.status == JobStatus.queued)
                              ? AppLocalizations.of(context)!.editDraftAiGenerating
                              : AppLocalizations.of(context)!.editDraftAiCreating,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)!.editDraftDontClose,
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onPrimaryContainer.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Summary
                _buildSummaryTab(),
                // Tab 2: Panels
                _buildPanelsTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.padding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => const HomeRoute().go(context),
                icon: const Icon(PhosphorIconsRegular.house, size: 24),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: (disableGenerate || _isRecovering)
                      ? null
                      : (canRecover ? _recoverJob : _generateComic),
                  icon: (disableGenerate || _isRecovering)
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(canRecover ? PhosphorIconsBold.firstAid : PhosphorIconsBold.sparkle),
                  label: Text(
                    _isRecovering
                        ? "Recovering..."
                        : (disableGenerate
                              ? AppLocalizations.of(context)!.editDraftGenerating
                              : (canRecover
                                    ? "Recover Comic"
                                    : AppLocalizations.of(context)!.editDraftGenerateComic)),
                  ),
                  style: canRecover ? FilledButton.styleFrom(backgroundColor: Colors.green) : null,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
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

  Widget _buildSummaryTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.editDraftSummaryTitle,
            style: TextTheme.of(context).titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.editDraftSummarySubtitle,
            style: TextTheme.of(context).bodySmall?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TextField(
              controller: _summaryController,
              maxLines: null,
              expands: false, // Changed from true to prevent layout issues in scrollable/tab views
              minLines: 10, // Give it some initial height
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.formTellIdeaHint,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.all(16),
                filled: true,
                fillColor: Colors.grey.withOpacity(0.05),
              ),
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              onChanged: (val) {
                // Re-trigger build to update generate button state
                setState(() {});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelsTab() {
    final asyncPanels = ref.watch(draftPanelsProvider(widget.comicId));
    final draft = ref.watch(comicDraftProvider(widget.comicId)).asData?.value;

    return asyncPanels.when(
      data: (data) {
        final dataPanels = data.panels ?? const [];
        final draftPanels = draft?.panels ?? const [];
        if (dataPanels.isEmpty && draftPanels.isNotEmpty) {
          return _buildPanelsList(ComicPanels(panels: draftPanels));
        }
        return _buildPanelsList(data);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(PhosphorIconsBold.warning, size: 48, color: Colors.orange),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.commonFailedLoadPanels(e.toString())),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.refresh(draftPanelsProvider(widget.comicId)),
              child: Text(AppLocalizations.of(context)!.commonRetry),
            ),
          ],
        ),
      ),
    );
  }

  bool _isProcessingStatus(JobStatus? status) {
    return status == JobStatus.pending ||
        status == JobStatus.processing ||
        status == JobStatus.generatingScript ||
        status == JobStatus.processingIdea ||
        status == JobStatus.rendering ||
        status == JobStatus.queued;
  }

  Widget _buildBackendStatusBar(ColorScheme colorScheme, JobStatus? status, bool showSpinner) {
    final statusLabel = _statusLabel(context, status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        border: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: Row(
        children: [
          if (showSpinner)
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(colorScheme.primary),
              ),
            ),
          if (showSpinner) const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context)!.editDraftStatusLabel(statusLabel),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(BuildContext context, JobStatus? status) {
    final l10n = AppLocalizations.of(context)!;
    return switch (status) {
      JobStatus.pending => l10n.statusLabelPending,
      JobStatus.processing => l10n.statusLabelProcessing,
      JobStatus.generatingScript => l10n.statusLabelGeneratingScript,
      JobStatus.processingIdea => l10n.statusLabelProcessingIdea,
      JobStatus.scriptReady => l10n.statusLabelScriptReady,
      JobStatus.rendering => l10n.statusLabelRendering,
      JobStatus.completed => l10n.statusLabelCompleted,
      JobStatus.failed => l10n.statusLabelFailed,
      JobStatus.scriptFailed => l10n.statusLabelScriptFailed,
      JobStatus.renderFailed => l10n.statusLabelRenderFailed,
      JobStatus.queued => l10n.statusLabelQueued,
      JobStatus.idle => l10n.statusLabelIdle,
      JobStatus.published => l10n.statusLabelPublished,
      JobStatus.partiallyFailed => l10n.statusLabelPartiallyFailed,
      JobStatus.storyGenerated => l10n.statusLabelStoryGenerated,
      JobStatus.cancelled => l10n.statusLabelCancelled,
      _ => l10n.statusLabelUnknown,
    };
  }

  Widget _buildPanelsList(ComicPanels data) {
    final panels = data.panels ?? [];
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    if (panels.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(PhosphorIconsRegular.gridFour, size: 64, color: colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.editDraftNoPanels,
              style: textTheme.titleMedium?.copyWith(color: colorScheme.outline),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.editDraftPanelsWillAppear,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.padding),
      itemCount: panels.length,
      itemBuilder: (context, index) {
        final panel = panels[index];
        return _PanelCard(
          panel: panel,
          index: index,
          comicId: widget.comicId,
          colorScheme: colorScheme,
          textTheme: textTheme,
        );
      },
    );
  }

  Widget _buildDraftSelector(BuildContext context, ColorScheme colorScheme) {
    final outstandingAsync = ref.watch(outstandingDraftsProvider);

    return outstandingAsync.when(
      data: (drafts) {
        if (drafts.isEmpty) return const SizedBox.shrink();

        return PopupMenuButton<int>(
          icon: Badge(
            label: Text('${drafts.length}'),
            child: const Icon(PhosphorIconsRegular.list),
          ),
          tooltip: AppLocalizations.of(context)!.editDraftSelectOutstanding,
          itemBuilder: (context) => drafts.map((draft) {
            final isCurrentDraft = draft.comicId == widget.comicId;
            final statusText = _getStatusText(context, draft.status);

            return PopupMenuItem<int>(
              value: draft.comicId,
              enabled: !isCurrentDraft,
              child: Row(
                children: [
                  Icon(
                    isCurrentDraft ? PhosphorIconsBold.checkCircle : PhosphorIconsRegular.circle,
                    size: 16,
                    color: isCurrentDraft ? colorScheme.primary : colorScheme.outline,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          draft.title ??
                              AppLocalizations.of(
                                context,
                              )!.editDraftComicNumber(draft.comicId ?? 0),
                          style: TextStyle(
                            fontWeight: isCurrentDraft ? FontWeight.bold : FontWeight.normal,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          statusText,
                          style: TextStyle(fontSize: 11, color: colorScheme.outline),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onSelected: (comicId) {
            // Navigate to selected draft
            EditDraftTextRoute(comicId: comicId).go(context);
          },
        );
      },
      loading: () =>
          const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  String _getStatusText(BuildContext context, JobStatus? status) {
    final l10n = AppLocalizations.of(context)!;
    return switch (status) {
      JobStatus.pending => l10n.statusTextPending,
      JobStatus.processing => l10n.statusTextProcessing,
      JobStatus.generatingScript => l10n.statusTextGeneratingScript,
      JobStatus.scriptReady => l10n.statusTextScriptReady,
      JobStatus.rendering => l10n.statusTextRendering,
      _ => l10n.statusTextDraft,
    };
  }
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({
    required this.panel,
    required this.index,
    required this.comicId,
    required this.colorScheme,
    required this.textTheme,
  });

  final ComicPanel panel;
  final int index;
  final int comicId;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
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
                    AppLocalizations.of(context)!.commonPanelNumber(index + 1),
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  AppLocalizations.of(context)!.commonPageNumber(panel.pageNumber ?? 1),
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.friend),

            // Description
            if (panel.description != null && panel.description!.isNotEmpty) ...[
              _buildSection(
                AppLocalizations.of(context)!.commonDescription,
                panel.description!,
                colorScheme.surfaceContainerHighest,
                null,
              ),
              const SizedBox(height: AppSpacing.stranger),
            ],

            // Narration
            if (panel.narration != null && panel.narration!.isNotEmpty) ...[
              _buildSection(
                AppLocalizations.of(context)!.commonNarration,
                panel.narration!,
                colorScheme.tertiaryContainer.withValues(alpha: 0.5),
                PhosphorIconsRegular.quotes,
                isItalic: true,
              ),
              const SizedBox(height: AppSpacing.stranger),
            ],

            // Dialogues
            if (panel.dialogue != null && (panel.dialogue as List).isNotEmpty) ...[
              Text(
                '${AppLocalizations.of(context)!.commonDialogLabel}:',
                style: textTheme.labelSmall?.copyWith(color: colorScheme.outline),
              ),
              const SizedBox(height: 4),
              ...((panel.dialogue as List).map((d) {
                var character = AppLocalizations.of(context)!.commonCharacterLabel;
                var text = '';

                if (d is String) {
                  if (d.contains(':')) {
                    final parts = d.split(':');
                    character = parts[0].trim();
                    text = parts.sublist(1).join(':').trim();
                  } else {
                    text = d;
                  }
                } else if (d is Map) {
                  character =
                      d['character'] ??
                      d['name'] ??
                      AppLocalizations.of(context)!.commonCharacterLabel;
                  text = d['text'] ?? d['dialog'] ?? '';
                }
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(PhosphorIconsRegular.user, size: 14, color: colorScheme.secondary),
                          const SizedBox(width: 4),
                          Text(
                            character,
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(text, style: textTheme.bodyMedium),
                    ],
                  ),
                );
              })),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    String label,
    String content,
    Color bgColor,
    IconData? icon, {
    bool isItalic = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label:', style: textTheme.labelSmall?.copyWith(color: colorScheme.outline)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: colorScheme.tertiary),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  content,
                  style: textTheme.bodyMedium?.copyWith(
                    fontStyle: isItalic ? FontStyle.italic : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Progress Dialog Widget with animated progress bar
class _LoadingProgressDialog extends StatefulWidget {
  final String loadingMessage;

  const _LoadingProgressDialog({required this.loadingMessage});

  @override
  State<_LoadingProgressDialog> createState() => _LoadingProgressDialogState();
}

class _LoadingProgressDialogState extends State<_LoadingProgressDialog> {
  double _progress = 0.0;
  Timer? _timer;
  static const int _totalDurationSeconds = 90; // 1.5 minutes

  @override
  void initState() {
    super.initState();
    _startProgressAnimation();
  }

  void _startProgressAnimation() {
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _progress += 0.1 / _totalDurationSeconds;
        if (_progress >= 1.0) {
          _progress = 1.0;
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(24),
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
            children: [
              // Progress Bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 12,
                      child: LinearProgressIndicator(
                        value: _progress,
                        backgroundColor: Colors.grey[200],
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF66BB6A)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(_progress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                widget.loadingMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
