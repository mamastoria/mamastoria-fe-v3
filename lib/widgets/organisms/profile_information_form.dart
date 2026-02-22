import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:mama_story_flutter/core/constants/font_size.dart';
import 'package:mama_story_flutter/core/constants/sizes.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/extensions/form_builder_fields_extension.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';
import 'package:mama_story_flutter/models/services/validation_error_response.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/providers/service/api_service_mutation.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/app_shimmer.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/atoms/skeleton.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class ProfileInformationForm extends StatefulWidget {
  const ProfileInformationForm({super.key, required this.profile});

  final ProfileData profile;
  static Widget skeleton() => const _ProfileInformationFormSkeleton();

  @override
  State<ProfileInformationForm> createState() => _ProfileInformationFormState();
}

class _ProfileInformationFormState extends State<ProfileInformationForm> {
  final _formKey = GlobalKey<FormBuilderState>();

  Future<void> _submit(WidgetRef ref) async {
    final isValid = _formKey.currentState?.saveAndValidate();
    if (isValid != true) return;

    final fState = _formKey.currentState!;

    try {
      final profile = ProfileData.fromJson(fState.value);
      await _doUpdateProfile(ref, profile);
      _showSuccessSnackbar();
    } on ValidationErrorResponse catch (e) {
      fState.fields.validateErrorByResponseData(e.data);
    }
  }

  void _showSuccessSnackbar() {
    final t = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary60,
        content: Text(t.profileInfoUpdated, textAlign: TextAlign.center),
      ),
    );
  }

  FutureOr<BaseResponse?> _doUpdateProfile(WidgetRef ref, ProfileData profile) =>
      apiServiceMutation.run(ref, (tsx) async {
        final repo = ref.read(profileRepositoryProvider);
        final response = await repo.updateProfile(profile);
        ref.invalidate(profileProvider);

        return response;
      });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final t = AppLocalizations.of(context)!;

    return FormBuilder(
      key: _formKey,
      initialValue: widget.profile.toJson(),
      autovalidateMode: AutovalidateMode.onUnfocus,
      child: Column(
        spacing: AppSpacing.neighbor,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.profileInfoTitle, style: textTheme.titleLarge),
          FormBuilderTextField(
            name: ProfileDataJsonKeys.fullName,
            enabled: false,
            decoration: InputDecoration(
              labelText: t.commonFullName,
              hintText: t.commonEnterFullName,
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(5),
            ]),
            keyboardType: TextInputType.name,
          ),

          FormBuilderTextField(
            name: ProfileDataJsonKeys.email,
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.email(),
            ]),
            decoration: InputDecoration(labelText: t.commonEmail, hintText: t.commonEnterEmail),
            keyboardType: TextInputType.emailAddress,
          ),

          FormBuilderTextField(
            name: ProfileDataJsonKeys.phoneNumber,
            enabled: false,
            decoration: InputDecoration(labelText: t.commonPhoneNumber, hintText: "-"),
            keyboardType: TextInputType.phone,
          ),

          Consumer(
            builder: (context, ref, child) {
              final MutationState(:isPending) = ref.watch(apiServiceMutation);

              return FilledButton(
                onPressed: isPending ? null : () => _submit(ref),
                child: ButtonProgressIndicator(
                  loading: isPending,
                  size: FontSize.sm,
                  child: Text(t.commonSave),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileInformationFormSkeleton extends StatelessWidget {
  const _ProfileInformationFormSkeleton();

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.neighbor,
        children: [
          Skeleton(height: FontSize.lg, width: 140, radius: RadiusSize.sm),
          Skeleton(width: double.infinity, height: ButtonSize.lg),
          Skeleton(width: double.infinity, height: ButtonSize.lg),
          Skeleton(width: double.infinity, height: ButtonSize.lg),
          Skeleton(width: 100, height: ButtonSize.base),
        ],
      ),
    );
  }
}
