import 'dart:async' show StreamSubscription, Timer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/button_theme_extension.dart';
import 'package:mama_story_flutter/core/extensions/router_context_extension.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/models/services/job_status.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ProcessingDraftScreen extends ConsumerStatefulWidget {
  final int comicId;
  final bool waitForRendering;

  const ProcessingDraftScreen({super.key, required this.comicId, this.waitForRendering = false});

  @override
  ConsumerState<ProcessingDraftScreen> createState() => _ProcessingDraftScreenState();
}

class _ProcessingDraftScreenState extends ConsumerState<ProcessingDraftScreen> {
  late final StreamSubscription<RemoteMessage> sub;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();

    sub = FirebaseMessaging.onMessage.listen(_onMessageListener);

    // Safety Polling: Refresh status every 5 seconds in case FCM fails
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      ref.invalidate(comicDraftProvider(widget.comicId));
    });
  }

  void _onMessageListener(RemoteMessage msg) {
    final data = msg.data;
    if (data.isEmpty) return;

    try {
      final notification = NotificationData.fromJson(data);
      if (notification.comicId != widget.comicId) return;

      return switch (notification.status) {
        NotificationStatus.success => ref.refresh(comicDraftProvider(widget.comicId)),
        _ => null,
      };
    } catch (e) {}
  }

  @override
  void dispose() {
    sub.cancel();
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          style: Theme.of(context).filledButtonStyles.neutral,
          onPressed: context.safePop,
          icon: const PhosphorIcon(PhosphorIconsBold.caretLeft),
        ),
      ),
      body: SizedBox.expand(
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                child: Text(
                  t.processingDraftTitle,
                  textAlign: TextAlign.center,
                  style: TextTheme.of(
                    context,
                  ).headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding * 1.5),
                child: Text(
                  t.processingDraftSubtext,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.neutral50, fontSize: 14, height: 1.5),
                ),
              ),
              const SizedBox(height: AppSpacing.neighbor),
              // Animated Lottie asset
              Lottie.asset(
                "assets/animations/lotties/hourglass.json",
                width: 240,
                height: 240,
                fit: BoxFit.contain,
                repeat: true,
              ),
              const SizedBox(height: AppSpacing.neighbor),

              _Redirector(widget.comicId, waitForRendering: widget.waitForRendering),
              const Spacer(),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
                child: SizedBox(
                  width: double.infinity,
                  height: ButtonSize.lg,
                  child: OutlinedButton.icon(
                    onPressed: () => const CreateComicRoute().go(context),
                    style: Theme.of(context).outlinedButtonStyles.neutral,
                    icon: const Icon(PhosphorIconsRegular.arrowUUpLeft),
                    iconAlignment: IconAlignment.end,
                    label: Text(t.commonBack),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Redirector extends ConsumerWidget {
  const _Redirector(this.comicId, {this.waitForRendering = false});
  final int comicId;
  final bool waitForRendering;

  ComicDraftProvider get _provider => comicDraftProvider(comicId);

  void _handlePanel(BuildContext context, ComicDraft panel) {
    debugPrint(
      'PROCESSING_REDIRECT comic=${panel.comicId} status=${panel.status} hasSummary=${panel.summary?.isNotEmpty == true} hasPanels=${panel.panels?.isNotEmpty == true} isReadyToGenerate=${panel.isReadyToGenerate}',
    );
    final hasSummary = panel.summary?.isNotEmpty == true;
    final panels = panel.panels ?? [];
    final hasPanels = panels.isNotEmpty;
    final hasImages = panels.any((p) => (p.imageUrl ?? "").isNotEmpty);
    final readyForEdit =
        panel.isDone == true ||
        panel.status == JobStatus.scriptReady ||
        panel.status == JobStatus.storyGenerated ||
        panel.isReadyToGenerate == true;
    if (hasImages) {
      ReviewDraftRoute(comicId: comicId).pushReplacement(context);
      return;
    }
    if (hasSummary || hasPanels) {
      EditDraftTextRoute(comicId: comicId, $extra: panel).pushReplacement(context);
      return;
    }

    if (readyForEdit) {
      EditDraftTextRoute(comicId: comicId, $extra: panel).pushReplacement(context);
      return;
    }

    // Always check status to determine route
    switch (panel.status) {
      case JobStatus.pending:
      case JobStatus.processing:
      case JobStatus.queued:
      case JobStatus.processingIdea:
      case JobStatus.rendering:
      case JobStatus.generatingScript:
        // Do nothing, keep processing
        break;

      case JobStatus.idle:
        IdleDraftRoute(comicId: comicId).pushReplacement(context);
        break;

      case JobStatus.completed:
        ReviewDraftRoute(comicId: comicId).pushReplacement(context);
        break;

      case JobStatus.scriptReady:
      case JobStatus.storyGenerated:
        // SCRIPT_READY always goes to EditDraftTextRoute to generate images
        // Even if waitForRendering is true, if we are stuck at SCRIPT_READY it means we need to trigger generation
        EditDraftTextRoute(comicId: comicId, $extra: panel).pushReplacement(context);
        break;

      default:
        // rendering, generatingScript -> Do nothing, keep waiting
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(
      _provider,
      (prev, next) => next.whenData((panel) {
        if (panel != null) {
          _handlePanel(context, panel);
        }
      }),
    );

    final current = ref.read(_provider);
    if (current.hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final draft = current.requireValue;
        if (draft != null) {
          _handlePanel(context, draft);
        }
      });
    }

    return const SizedBox.shrink();
  }
}




