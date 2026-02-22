import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class PasswordField extends StatefulWidget {
  final String name;
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  const PasswordField({
    super.key,
    required this.name,
    this.label,
    this.hint,
    this.validator,
    this.controller,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return FormBuilderTextField(
      controller: widget.controller,
      name: widget.name,
      obscureText: !_isPasswordVisible,
      decoration: InputDecoration(
        labelText: widget.label ?? t.formPasswordLabel,
        hintText: widget.hint ?? t.formPasswordHint,
        prefixIcon: const Icon(Icons.lock),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
        ),
      ),
      validator: widget.validator,
    );
  }
}
