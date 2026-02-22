import 'package:flutter/material.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/authentication/auth.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';

class GoogleButton extends ConsumerStatefulWidget {
  final String text;
  const GoogleButton({super.key, this.text = ''});

  @override
  ConsumerState<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends ConsumerState<GoogleButton> {
  void _handlePressed() async {
    try {
      await ref.read(authProvider.notifier).loginWithGoogle();
    } catch (e) {
      debugPrint('Google Sign-In error caught in button: $e');

      // Don't show error snackbar if user cancelled login
      final errorStr = e.toString().replaceAll('Exception: ', '');
      if (errorStr.contains('Login dibatalkan') ||
          errorStr.contains('cancelled') ||
          errorStr.contains('dibatalkan')) {
        debugPrint('ℹ️ User cancelled login - not showing error snackbar');
        return;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorStr),
            backgroundColor: AppColors.secondary,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _navigateToHome() async {
    final authNotifier = ref.read(authProvider.notifier);
    final shouldShow = await authNotifier.shouldShowPostLoginOnboarding();

    if (mounted) {
      if (shouldShow) {
        const PostLoginOnboardingRoute().go(context);
      } else {
        const HomeRoute().go(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Auth>>(authProvider, (previous, next) {
      // Navigate only when transitioning from unauthenticated -> authenticated
      final prevToken = previous?.value?.accessToken ?? '';
      final nextToken = next.value?.accessToken ?? '';
      if (!next.isLoading && nextToken.isNotEmpty && prevToken.isEmpty && mounted) {
        debugPrint('🟢 Google Sign-In success - navigating to home');
        _navigateToHome();
      }
    });

    final cs = ColorScheme.of(context);
    final MutationState(:isPending) = ref.watch(AuthNotifier.googleMutation);

    return SizedBox(
      height: 48,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isPending ? null : _handlePressed,
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown, // prevent overflow on narrow layouts
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.family,
            children: [
              ButtonProgressIndicator(
                loading: isPending,
                color: cs.secondary,
                child: SvgPicture.asset('assets/icons/google.svg'),
              ),
              Text(
                widget.text,
                style: const TextStyle(color: AppColors.neutral, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
