import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/apply_fields_errors.dart';
import 'package:mama_story_flutter/core/utils/form_validators.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';
import 'package:mama_story_flutter/models/authentication/change_password.dart';
import 'package:mama_story_flutter/models/services/validation_error_response.dart';
import 'package:mama_story_flutter/providers/authentication/change_password_mutation.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/atoms/password_field.dart';

class ChangePasswordForm extends StatefulWidget {
  const ChangePasswordForm({super.key, required this.email, this.resetToken});

  final String email;
  final String? resetToken;

  @override
  State<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<ChangePasswordForm> {
  final _formKey = GlobalKey<FormBuilderState>();

  void showError({String? message}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message ?? AppLocalizations.of(context)!.errorGeneral),
        backgroundColor: Colors.red,
      ),
    );
  }

  void showSuccess(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.green));
  }

  void navigateToLogin() => const LoginRoute().go(context);

  Future _submit(WidgetRef ref) async {
    final isValid = _formKey.currentState?.saveAndValidate();
    if (isValid != true) return null;

    final fState = _formKey.currentState!;

    // Use token from widget if available, otherwise check form (fallback)
    final resetToken = widget.resetToken ?? fState.value['reset_token'] as String?;

    if (resetToken == null || resetToken.isEmpty) {
      showError(message: 'Kode reset tidak valid. Silakan ulangi proses reset password.');
      return;
    }

    final body = ChangePasswordBody.fromJson(
      fState.value,
    ).copyWith(email: widget.email, resetToken: resetToken);

    try {
      await doChangePassword(ref, body: body);
      if (mounted) {
        showSuccess('Password berhasil direset! Silakan login dengan password baru Anda.');
        await Future.delayed(const Duration(seconds: 2));
        navigateToLogin();
      }
    } on DioException catch (err) {
      final errorMessage = err.response?.data['detail'] ?? 'Gagal mereset password';
      showError(message: errorMessage);

      final e = ValidationErrorResponse.fromJson(err.response?.data);

      if (e.data.isNotEmpty) {
        applyFieldsErrors(fState.fields, e.data);
      }

      rethrow;
    } catch (e) {
      showError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return FormBuilder(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUnfocus,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        spacing: AppSpacing.friend,
        children: [
          PasswordField(
            name: ChangePasswordBodyJsonKeys.newPassword,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(8),
            ]),
          ),

          PasswordField(
            name: ChangePasswordBodyJsonKeys.newPasswordConfirmation,
            label: '${t.commonConfirm} ${t.formPasswordLabel}',
            hint: t.formConfirmPasswordHint,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(8),
              (val) => FormValidators.matchWithField(
                val,
                fields: _formKey.currentState?.fields,
                field: ChangePasswordBodyJsonKeys.newPassword,
                errorText: t.formConfirmPasswordErrorUnmatch,
              ),
            ]),
          ),

          const Spacer(),

          SizedBox(
            height: 48,
            width: double.infinity,
            child: Consumer(
              builder: (context, ref, child) {
                final changeState = ref.watch(changePasswordMutation);

                return FilledButton(
                  onPressed: changeState.isPending
                      ? null
                      : () {
                          _submit(ref);
                        },
                  child: ButtonProgressIndicator(
                    loading: changeState.isPending,
                    child: Text(t.changePasswordCta),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
