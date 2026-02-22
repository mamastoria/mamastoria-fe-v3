import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/providers/comics/comic_export_provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ProcessingVideoScreen extends ConsumerStatefulWidget {
  const ProcessingVideoScreen({super.key, required this.comicId});

  final int comicId;

  @override
  ConsumerState<ProcessingVideoScreen> createState() => _ProcessingVideoScreenState();
}

class _ProcessingVideoScreenState extends ConsumerState<ProcessingVideoScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Animation for the icon (Pulse effect)
    _controller = AnimationController(duration: const Duration(seconds: 1), vsync: this)
      ..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Poll every 5 seconds to check if video is ready
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      // Refresh the provider. This will trigger the route to rebuild.
      // If data is ready, the route will switch to PreviewAnimationScreen.
      ref.invalidate(comicExportProvider(widget.comicId));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const PhosphorIcon(
                  PhosphorIconsFill.filmStrip,
                  size: 64,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.stranger),
            const Text(
              "Sedang Meracik Videomu...",
              style: TextStyle(
                color: Colors.white,
                fontSize: FontSize.lg,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.family),
            const Text(
              "Mohon tunggu sebentar, kami sedang\nmenyatukan panel komik menjadi video seru!",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: FontSize.md),
            ),
            const SizedBox(height: AppSpacing.outsider),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
