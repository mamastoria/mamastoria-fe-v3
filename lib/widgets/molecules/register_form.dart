import 'dart:async'; // No-op to check lints
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/apply_fields_errors.dart';
import 'package:mama_story_flutter/core/utils/form_validators.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/authentication/register.dart';
import 'package:mama_story_flutter/models/authentication/verification_code.dart';
import 'package:mama_story_flutter/models/services/validation_error_response.dart';
import 'package:mama_story_flutter/providers/authentication/register_provider.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/atoms/password_field.dart';

class RegisterForm extends ConsumerStatefulWidget {
  const RegisterForm({super.key});

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  final _formKey = GlobalKey<FormBuilderState>();
  Timer? _debounce;
  final _referralFocusNode = FocusNode();

  @override
  void dispose() {
    _debounce?.cancel();
    _referralFocusNode.dispose();
    super.dispose();
  }

  void _onReferralChanged(String? value) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (value == null || value.isEmpty) {
        RegisterNotifier.validateReferralMutation.reset(ref);
        return;
      }

      // Basic format check before API call
      if (value.length < 4 || value.length > 20 || !RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
        return;
      }

      try {
        await RegisterNotifier.validateReferralMutation.run(ref, (ctx) async {
          final notifier = ref.read(registerProvider.notifier);
          return await notifier.validateReferralCode(value);
        });
      } catch (e) {
        // Error is handled by mutation state
      }
    });
  }

  Future _submit() async {
    final t = AppLocalizations.of(context)!;
    final isValid = _formKey.currentState?.saveAndValidate();
    if (isValid != true) return null;

    final fields = _formKey.currentState!.fields;

    final locale = ref.read(localeProvider);
    final body = RegisterBody.fromJson(_formKey.currentState!.value).copyWith(
      language: locale.value?.languageCode,
    );

    try {
      // Step 1: Register user
      final data = await _doRegister(body);

      if (!mounted) return;

      // Submit Referral if code exists
      if (body.referralCode != null && body.referralCode!.isNotEmpty && data.userId != null) {
        try {
          await RegisterNotifier.mutation.run(ref, (ctx) async {
            final notifier = ref.read(registerProvider.notifier);
            await notifier.submitReferral(userId: data.userId!, referralCode: body.referralCode!);
            return data;
          });
        } catch (e) {
          // ignore
        }
      }

      // Step 2: Send OTP to email
      try {
        await _sendOTP(body.email);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.commonVerificationCodeSent),
              backgroundColor: Colors.green,
            ),
          );

          // Step 3: Navigate to verification screen
          _navigateToVerification(body.email);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(t.commonRegistrationSuccessOtpFailed(e.toString().replaceAll('Exception: ', ''))),
              backgroundColor: Colors.orange,
            ),
          );
          // Still navigate to login if OTP send fails
          _navigateToLogin();
        }
      }
    } on ValidationErrorResponse catch (e) {
      if (e.data.isNotEmpty) {
        applyFieldsErrors(fields, e.data);
      }

      if (e.message.isNotEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppColors.secondary));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.commonRegistrationFailedWithMessage(e.toString().replaceAll('Exception: ', ''))),
          backgroundColor: AppColors.secondary,
        ),
      );
    }
  }

  Future<void> _sendOTP(String email) async {
    await RegisterNotifier.sendOTPMutation.run(ref, (ctx) async {
      final notifier = ctx.get(registerProvider.notifier);
      return notifier.sendOTP(email);
    });
  }

  void _navigateToVerification(String email) {
    if (!mounted) return;

    VerifyRoute(
      $extra: VerifyItem(
        email: email,
        resendUrl: '/api/v1/users/send-otp',
        verifyUrl: '/api/v1/users/check-verification-code',
        redirectUrl: const LoginRoute().location,
      ),
    ).push(context);
  }

  void _navigateToLogin() {
    if (!mounted) return;

    final t = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t.commonRegistrationSuccessLoginPending),
        backgroundColor: AppColors.primary,
      ),
    );
    const LoginRoute().go(context);
  }

  Future<RegisterData> _doRegister(RegisterBody body) async {
    return await RegisterNotifier.mutation.run(
      ref,
      (ctx) async => ctx.get(registerProvider.notifier).register(body),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final state = ref.watch(RegisterNotifier.mutation);
    final sendOTPState = ref.watch(RegisterNotifier.sendOTPMutation);
    final referralState = ref.watch(RegisterNotifier.validateReferralMutation);

    final isReferralLoading = referralState is MutationPending;
    final isReferralInvalid = referralState is MutationError;
    final isReferralValid = referralState is MutationSuccess;

    ref.listen(RegisterNotifier.validateReferralMutation, (previous, next) {
      // Trigger validation for referral code field to show/hide error immediately when state changes
      if (next is MutationError || next is MutationSuccess || next is MutationPending) {
        Future.microtask(() {
          _formKey.currentState?.fields[RegisterBodyJsonKeys.referralCode]?.validate();
        });
      }
    });

    return FormBuilder(
      key: _formKey,
      enabled: !state.isPending && !sendOTPState.isPending,
      autovalidateMode: AutovalidateMode.onUnfocus,
      child: Column(
        spacing: AppSpacing.neighbor,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormBuilderTextField(
            name: RegisterBodyJsonKeys.fullName,
            decoration: InputDecoration(
              labelText: t.formFullNameLabel,
              hintText: t.formInputHint(t.formFullNameLabel.toLowerCase()),
              prefixIcon: const Icon(Icons.person),
            ),
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(errorText: t.formFullNameRequired),
              FormBuilderValidators.minLength(3, errorText: t.formFullNameMinLength),
              FormBuilderValidators.maxLength(50, errorText: t.formFullNameMaxLength),
              (value) {
                if (value == null || value.isEmpty) return null;
                // Only allow letters, spaces, and common name characters
                if (!RegExp(r"^[a-zA-Z\s.',-]+$").hasMatch(value)) {
                  return t.formFullNameInvalid;
                }
                return null;
              },
            ]),
          ),

          FormBuilderTextField(
            name: RegisterBodyJsonKeys.email,
            decoration: InputDecoration(
              labelText: t.formEmailLabel,
              hintText: t.hintEmailExample,
              prefixIcon: const Icon(Icons.email),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(errorText: t.formEmailRequired),
              FormBuilderValidators.email(errorText: t.formEmailInvalid),
              FormBuilderValidators.maxLength(100, errorText: t.formEmailMaxLength),
              (value) {
                if (value == null || value.isEmpty) return null;
                // Additional email validation
                final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                if (!emailRegex.hasMatch(value)) {
                  return t.formEmailInvalid;
                }
                return null;
              },
            ]),
          ),

          PasswordField(
            name: RegisterBodyJsonKeys.password,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(errorText: t.formPasswordRequired),
              FormBuilderValidators.minLength(8, errorText: t.formPasswordMinLength),
              FormBuilderValidators.maxLength(50, errorText: t.formPasswordMaxLength),
              (value) {
                if (value == null || value.isEmpty) return null;
                // Check if password contains at least one letter and one number
                if (!RegExp(r'[a-zA-Z]').hasMatch(value)) {
                  return t.formPasswordRequiresLetter;
                }
                if (!RegExp(r'[0-9]').hasMatch(value)) {
                  return t.formPasswordRequiresNumber;
                }
                return null;
              },
            ]),
          ),

          PasswordField(
            name: RegisterBodyJsonKeys.passwordConfirmation,
            label: '${t.commonConfirm} ${t.formPasswordLabel}',
            hint: t.formConfirmPasswordHint,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(errorText: t.formPasswordConfirmationRequired),
              FormBuilderValidators.minLength(8, errorText: t.formPasswordConfirmationMinLength),
              FormBuilderValidators.maxLength(50, errorText: t.formPasswordConfirmationMaxLength),
              (val) => FormValidators.matchWithField(
                val,
                fields: _formKey.currentState?.fields,
                field: RegisterBodyJsonKeys.password,
                errorText: t.formConfirmPasswordErrorUnmatch,
              ),
            ]),
          ),

          Column(
            mainAxisSize: MainAxisSize.max,
            spacing: 4,
            children: [
              FormBuilderTextField(
                name: RegisterBodyJsonKeys.phoneNumber,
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
            ],
          ),

          FormBuilderTextField(
            name: RegisterBodyJsonKeys.referralCode,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            focusNode: _referralFocusNode,
            decoration: InputDecoration(
              labelText: t.formReferralCodeLabel,
              hintText: t.formInputHint(t.formReferralCodeLabel.toLowerCase()),
              prefixIcon: const Icon(Icons.card_giftcard),
              suffixIcon: isReferralLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : isReferralValid
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : isReferralInvalid
                  ? const Icon(Icons.error, color: Colors.red)
                  : null,
            ),
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.characters,
            onChanged: _onReferralChanged,
            validator: FormBuilderValidators.compose([
              // Referral code is optional, so no required validator
              (value) {
                if (value == null || value.isEmpty) return null;
                // If provided, validate format (alphanumeric, 4-20 characters)
                if (value.length < 4) {
                  return t.formReferralCodeMinLength;
                }
                if (value.length > 20) {
                  return t.formReferralCodeMaxLength;
                }
                if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
                  return t.formReferralCodeInvalid;
                }

                if (referralState is MutationError) {
                  return (referralState as MutationError).error.toString().replaceAll(
                    'Exception: ',
                    '',
                  );
                }

                return null;
              },
            ]),
          ),
          FilledButton(
            onPressed:
                (state.isPending ||
                    sendOTPState.isPending ||
                    isReferralLoading ||
                    (isReferralInvalid &&
                        (_formKey.currentState?.fields[RegisterBodyJsonKeys.referralCode]?.value ??
                                '')
                            .isNotEmpty))
                ? null
                : _submit,
            style: FilledButton.styleFrom(fixedSize: const Size.fromHeight(48)),
            child: ButtonProgressIndicator(
              loading: state.isPending || sendOTPState.isPending,
              child: Text(t.commonSignup, style: const TextStyle(fontSize: FontSize.base)),
            ),
          ),
        ],
      ),
    );
  }
}
