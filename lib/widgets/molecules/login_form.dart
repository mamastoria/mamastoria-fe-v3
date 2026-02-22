import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/error_codes.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/apply_fields_errors.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/authentication/login.dart';
import 'package:mama_story_flutter/models/authentication/verification_code.dart';
import 'package:mama_story_flutter/models/services/validation_error_response.dart';
import 'package:mama_story_flutter/providers/authentication/auth_mutation.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/atoms/password_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormBuilderState>();

  Future<void> _navigateToHome(WidgetRef ref) async {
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

  void _showUnverifiedDialog({required String phoneNumber}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final t = AppLocalizations.of(context)!;

        void close() => Navigator.of(context).pop();

        return AlertDialog.adaptive(
          title: Text(t.popupAccountNotVerifiedTitle),
          content: Text(t.popupAccountNotVerifiedSubtext),
          actions: [
            TextButton(
              onPressed: () {
                VerifyRoute(
                  $extra: VerifyItem(
                    phoneNumber: phoneNumber,
                    resendUrl: '/resend-verification',
                    verifyUrl: '/verify',
                    redirectUrl: const LoginRoute().location,
                  ),
                ).push(context);

                close();
              },
              child: Text(t.commonVerify),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit(WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final isValid = _formKey.currentState?.saveAndValidate();
    if (isValid != true) return;

    final fState = _formKey.currentState!;
    final body = LoginBody.fromJson(fState.value);

    try {
      await doLogin(ref, body);
      if (mounted) await _navigateToHome(ref);
    } catch (e) {
      if (!mounted) return;

      // Handle Validation Error
      if (e is ValidationErrorResponse) {
        if (e.code == ErrorCodes.accountNotVerified) {
          _showUnverifiedDialog(phoneNumber: body.phoneNumber!);
          return;
        } else if (e.data.isNotEmpty) {
          applyFieldsErrors(fState.fields, e.data);
          return;
        } else if (e.message.isNotEmpty) {
          String userFriendlyMessage = e.message;

          if (e.message.toLowerCase().contains('username atau password salah') ||
              e.message.toLowerCase().contains('invalid credentials') ||
              e.message.toLowerCase().contains('unauthorized')) {
            userFriendlyMessage =
                '${t.errorLoginInvalidTitle}\n\n'
                '${t.errorTipTitle}\n'
                '• ${t.errorLoginTip1}\n'
                '• ${t.errorLoginTip2}\n'
                '• ${t.errorLoginTip3}';
          } else if (e.message.toLowerCase().contains('network') ||
              e.message.toLowerCase().contains('connection')) {
            userFriendlyMessage =
                t.errorCannotConnectServer;
          } else if (e.message.toLowerCase().contains('server') ||
              e.message.toLowerCase().contains('500') ||
              e.message.toLowerCase().contains('503')) {
            userFriendlyMessage =
                t.errorServerMessage;
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(userFriendlyMessage),
                backgroundColor: AppColors.secondary,
                duration: const Duration(seconds: 5),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
      }

      // Handle Generic Error (Fallback)
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      String userFriendlyMessage;

      if (errorMessage.toLowerCase().contains('username atau password salah') ||
          errorMessage.toLowerCase().contains('invalid credentials') ||
          errorMessage.toLowerCase().contains('unauthorized')) {
        userFriendlyMessage =
            '${t.errorLoginInvalidTitle}\n\n'
            '${t.errorTipTitle}\n'
            '• ${t.errorLoginTip1}\n'
            '• ${t.errorLoginTip2}\n'
            '• ${t.errorLoginTip3}';
      } else if (errorMessage.toLowerCase().contains('network') ||
          errorMessage.toLowerCase().contains('connection') ||
          errorMessage.toLowerCase().contains('socket')) {
        userFriendlyMessage =
            t.errorCannotConnectServer;
      } else if (errorMessage.toLowerCase().contains('timeout')) {
        userFriendlyMessage =
            t.errorConnectionTimeout;
      } else if (errorMessage.toLowerCase().contains('server') ||
          errorMessage.toLowerCase().contains('500') ||
          errorMessage.toLowerCase().contains('503')) {
        userFriendlyMessage =
            t.errorServerMessage;
      } else {
        userFriendlyMessage =
            t.errorLoginGeneric(errorMessage);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userFriendlyMessage),
          backgroundColor: AppColors.secondary,
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Consumer(
      builder: (context, ref, child) {
        final mState = ref.watch(loginMutation);

        return FormBuilder(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUnfocus,
          enabled: !mState.isPending,
          child: Column(
            spacing: 16, // Reduced from AppSpacing.stranger (usually 24 or 32)
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormBuilderTextField(
                name: LoginBodyJsonKeys.phoneNumber,
                decoration: InputDecoration(
                  labelText: t.formPhoneNumberLabel,
                  hintText: t.hintPhoneExample,
                  prefixIcon: const Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(errorText: t.formPhoneNumberRequired),
                  FormBuilderValidators.minLength(10, errorText: t.formPhoneNumberMinLength),
                  FormBuilderValidators.maxLength(15, errorText: t.formPhoneNumberMaxLength),
                  (value) {
                    if (value == null || value.isEmpty) return null;
                    // Remove all non-digit characters
                    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
                    // Check if it's a valid Indonesian phone number
                    if (!RegExp(r'^(08|628|\+628)[0-9]{8,12}$').hasMatch(digitsOnly)) {
                      return t.formPhoneNumberInvalid;
                    }
                    return null;
                  },
                ]),
              ),

              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.family,
                children: [
                  PasswordField(
                    name: LoginBodyJsonKeys.password,
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(errorText: t.formPasswordRequired),
                      FormBuilderValidators.minLength(
                        8,
                        errorText: t.formPasswordMinLength,
                      ),
                      FormBuilderValidators.maxLength(
                        50,
                        errorText: t.formPasswordMaxLength,
                      ),
                    ]),
                  ),
                  GestureDetector(
                    onTap: () {
                      const ForgotPasswordRoute().push(context);
                    },
                    child: Text(
                      t.commonForgotPassword,
                      style: const TextStyle(
                        color: AppColors.primary80,
                        fontWeight: FontWeight.bold,
                        fontSize: FontSize.sm,
                      ),
                    ),
                  ),
                ],
              ),
              Consumer(
                builder: (context, ref, child) {
                  final MutationState(:isPending) = ref.watch(AuthNotifier.googleMutation);

                  return FilledButton(
                    onPressed: mState.isPending || isPending ? null : () => _submit(ref),
                    style: FilledButton.styleFrom(fixedSize: const Size.fromHeight(48)),
                    child: ButtonProgressIndicator(
                      loading: mState.isPending,
                      child: Text(t.commonLogin, style: const TextStyle(fontSize: FontSize.base)),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
