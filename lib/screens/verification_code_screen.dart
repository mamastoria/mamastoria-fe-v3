import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/authentication/verification_code.dart';
import 'package:mama_story_flutter/providers/authentication/verification_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/atoms/otp_input.dart';
import 'package:mama_story_flutter/models/services/dio_option.dart';
import 'package:mama_story_flutter/providers/messages/scaffold_messenger_provider.dart';

class VerificationCodeScreen extends StatefulWidget {
  const VerificationCodeScreen({super.key});

  @override
  State<VerificationCodeScreen> createState() => _VerificationCodeScreenState();
}

class _VerificationCodeScreenState extends State<VerificationCodeScreen> {
  String _verificationCode = '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final item = VerifyRoute.fromState(GoRouterState.of(context)).$extra;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.verificationTitle),
        titleTextStyle: theme.textTheme.headlineSmall?.copyWith(color: AppColors.foreground),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: AppSpacing.neighbor,
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: t.verificationOtpSent,
                  style: theme.textTheme.bodySmall,
                  children: <TextSpan>[
                    TextSpan(
                      text:
                          ' ${item.phoneNumber != null ? '+${item.phoneNumber}' : item.email ?? ''}.\\n',
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: AppColors.primary80,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(text: t.verificationEnterCode),
                  ],
                ),
              ),
              OtpInput(
                onChanged: (value) {
                  setState(() {
                    _verificationCode = value;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.neighbor),
              _VerifyCodeButton(verificationCode: _verificationCode),
              const _ResendCode(),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerifyCodeButton extends ConsumerWidget {
  const _VerifyCodeButton({required this.verificationCode});

  final String verificationCode;

  void _onVerifyPressed(BuildContext context, WidgetRef ref) async {
    final item = VerifyRoute.fromState(GoRouterState.of(context)).$extra;

    if (verificationCode.isEmpty) return;

    try {
      await _doVerifyCode(ref, item);

      if (!context.mounted) return;
      final uri = Uri.parse(item.redirectUrl);
      final newUri = uri.replace(
        queryParameters: {...uri.queryParameters, 'token': verificationCode},
      );

      context.go(
        newUri.toString(),
        extra: {'phoneNumber': item.phoneNumber ?? '', 'token': verificationCode},
      );
    } catch (e) {
      if (!context.mounted) return;
      final t = AppLocalizations.of(context)!;
      final messenger = ref.read(scaffoldMessengerProvider.notifier);
      messenger.show(t.verificationOtpError, type: SnackBarType.error);
    }
  }

  Future<void> _doVerifyCode(WidgetRef ref, VerifyItem item) async {
    await VerificationNotifier.verifyCodeMutation.run(ref, (ctx) {
      final notifier = ctx.get(verificationProvider.notifier);

      return notifier.verifyCode(
        VerifyCodeBody(
          phoneNumber: item.phoneNumber,
          email: item.email,
          verificationCode: verificationCode,
        ),
        url: item.verifyUrl,
        extra: const ExtraDioOption(allowErrorSnack: false).toJson(),
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    final mutation = ref.watch(VerificationNotifier.verifyCodeMutation);
    final canVerify = verificationCode.length == 6 && !mutation.isPending;

    return SizedBox(
      height: 48,
      width: double.infinity,
      child: FilledButton(
        onPressed: canVerify ? () => _onVerifyPressed(context, ref) : null,
        child: ButtonProgressIndicator(
          loading: mutation.isPending,
          child: Text(
            t.commonVerify,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: FontSize.base),
          ),
        ),
      ),
    );
  }
}

class _ResendCode extends ConsumerStatefulWidget {
  const _ResendCode();

  @override
  ConsumerState<_ResendCode> createState() => _ResendCodeState();
}

class _ResendCodeState extends ConsumerState<_ResendCode> {
  Timer? _countdownTimer;
  int _remainingSeconds = 0;

  static const int _baseCooldownSeconds = 30;

  @override
  void initState() {
    super.initState();

    _startCooldown(_baseCooldownSeconds);
  }

  @override
  void dispose() {
    super.dispose();

    _countdownTimer?.cancel();
  }

  void _startCooldown(int seconds) {
    _countdownTimer?.cancel();
    setState(() {
      _remainingSeconds = seconds;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _remainingSeconds--;
          if (_remainingSeconds <= 0) {
            timer.cancel();
            _remainingSeconds = 0;
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _onResendPressed() async {
    final item = VerifyRoute.fromState(GoRouterState.of(context)).$extra;

    await _doSendCode(
      SendVerificationCodeBody(phoneNumber: item.phoneNumber, email: item.email),
      url: item.resendUrl,
    );

    _startCooldown(_baseCooldownSeconds);
  }

  Future<void> _doSendCode(SendVerificationCodeBody body, {required String url}) =>
      VerificationNotifier.sendVerificationCodeMutation.run(ref, (tsx) {
        final notifier = tsx.get(verificationProvider.notifier);
        return notifier.sendCode(body, url: url);
      });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final mutation = ref.watch(VerificationNotifier.sendVerificationCodeMutation);

    final canResend = !mutation.isPending && _remainingSeconds <= 0;

    return GestureDetector(
      onTap: canResend ? _onResendPressed : null,
      child: RichText(
        text: TextSpan(
          text: t.verificationNotReceived,
          style: theme.textTheme.bodyMedium!.copyWith(color: AppColors.neutral),
          children: <TextSpan>[
            TextSpan(
              text: canResend
                  ? t.commonResend
                  : mutation.isPending
                  ? t.commonSending
                  : t.commonSeconds(_remainingSeconds),
              style: theme.textTheme.bodyMedium!.copyWith(
                color: AppColors.foreground,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
