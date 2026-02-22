import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:mama_story_flutter/core/extensions/form_builder_fields_extension.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/models/authentication/verification_code.dart';
import 'package:mama_story_flutter/models/services/validation_error_response.dart';
import 'package:mama_story_flutter/providers/authentication/verification_provider.dart';
import 'package:mama_story_flutter/repositories/auth_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';

class ForgotPasswordForm extends ConsumerStatefulWidget {
  const ForgotPasswordForm({super.key});

  @override
  ConsumerState<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends ConsumerState<ForgotPasswordForm> {
  final _formKey = GlobalKey<FormBuilderState>();
  static const sendUrl = '/password/send-reset-token';
  
  bool? _emailExists;
  bool _isCheckingEmail = false;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _checkEmailExistence(String email) async {
    if (email.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      setState(() {
        _emailExists = null;
        _isCheckingEmail = false;
      });
      return;
    }

    setState(() {
      _isCheckingEmail = true;
      _emailExists = null;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      final response = await repo.checkEmail({'email': email});
      if (mounted) {
        setState(() {
          _emailExists = response['exists'] ?? false;
          _isCheckingEmail = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCheckingEmail = false;
        });
      }
    }
  }

  Future _submit() async {
    final isValid = _formKey.currentState?.saveAndValidate();
    if (isValid != true) return null;

    final email = _formKey.currentState!.value['email'] as String;

    try {
      await _doSendCode(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kode reset telah dikirim ke email Anda'),
            backgroundColor: Colors.green,
          ),
        );
        _navigateToVerify(email);
      }
    } on DioException catch (e) {
      if (mounted) {
        final errorMessage = e.response?.data['detail'] ?? 'Gagal mengirim kode reset';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage), backgroundColor: Colors.red));
      }
      final errors = ValidationErrorResponse.fromJson(e.response?.data);
      _formKey.currentState?.fields.validateErrorByResponseData(errors.data);
    }
  }

  void _navigateToVerify(String email) {
    if (!mounted) return;

    VerifyRoute(
      $extra: VerifyItem(
        email: email,
        resendUrl: sendUrl,
        verifyUrl: '/password/verify-reset-token',
        redirectUrl: ChangePasswordRoute(email: email).location,
      ),
    ).push(context);
  }

  Future<void> _doSendCode(String email) async {
    await VerificationNotifier.sendVerificationCodeMutation.run(ref, (tsx) {
      final notifier = tsx.get(verificationProvider.notifier);
      return notifier.sendCode(SendVerificationCodeBody(email: email), url: sendUrl);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sendState = ref.watch(VerificationNotifier.sendVerificationCodeMutation);

    return Consumer(
      builder: (context, ref, child) {
        return FormBuilder(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUnfocus,
          enabled: !sendState.isPending,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FormBuilderTextField(
                name: 'email',
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'Masukkan email Anda',
                  prefixIcon: const Icon(Icons.email_outlined),
                  errorText: _emailExists == false ? 'Email tidak ditemukan' : null,
                  suffixIcon: _isCheckingEmail 
                    ? const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
                ),
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) {
                  if (_debounce?.isActive ?? false) _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 500), () {
                    if (value != null) {
                      _checkEmailExistence(value);
                    }
                  });
                },
                validator: FormBuilderValidators.compose([
                  FormBuilderValidators.required(errorText: 'Email wajib diisi'),
                  FormBuilderValidators.email(errorText: 'Format email tidak valid'),
                ]),
              ),

              SizedBox(
                height: 48,
                width: double.infinity,
                child: FilledButton(
                  onPressed: (sendState.isPending || _isCheckingEmail || _emailExists == false) 
                      ? null 
                      : _submit,
                  child: ButtonProgressIndicator(
                    loading: sendState.isPending,
                    child: const Text('Kirim Kode Reset'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
