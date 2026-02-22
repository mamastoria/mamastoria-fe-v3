import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ErrorScreen extends StatefulWidget {
  final String? title;
  final String? message;
  final Future<void> Function() onRetry;

  const ErrorScreen({super.key, this.title, this.message, required this.onRetry});

  @override
  State<ErrorScreen> createState() => _ErrorScreenState();
}

class _ErrorScreenState extends State<ErrorScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shakeAnimation;
  late ValueNotifier<bool> _isLoadingNotifier;

  @override
  void initState() {
    super.initState();
    _isLoadingNotifier = ValueNotifier(false);
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    _shakeAnimation = Tween<double>(
      begin: -4,
      end: 4,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticIn));
  }

  @override
  void dispose() {
    super.dispose();

    _controller.dispose();
    _isLoadingNotifier.dispose();
  }

  Future handleRefresh() async {
    _isLoadingNotifier.value = true;
    try {
      await widget.onRetry();
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: AppColors.surface,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _shakeAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(_shakeAnimation.value, 0),
                      child: child,
                    );
                  },
                  child: Container(
                    height: 120,
                    width: 120,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondary10,
                    ),
                    child: const Center(
                      child: Icon(Icons.error_rounded, color: AppColors.secondary, size: 70),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  widget.title ?? t.errorGeneralTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.neutral70,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.message ?? t.errorGeneralMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.neutral50,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 40),
                ValueListenableBuilder(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, loading, child) {
                    return FilledButton.icon(
                      onPressed: loading ? null : handleRefresh,
                      icon: loading
                          ? SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                color: theme.colorScheme.surface,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.refresh_rounded),
                      iconAlignment: IconAlignment.end,
                      label: Text(t.commonRetry),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
