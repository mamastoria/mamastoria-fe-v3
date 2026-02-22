import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';

import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/apply_fields_errors.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/comics/comic_publish.dart';
import 'package:mama_story_flutter/models/services/validation_error_response.dart';
import 'package:mama_story_flutter/providers/comics/review_comic_draft_provider.dart';
import 'package:mama_story_flutter/repositories/draft_repository.dart';
import 'package:mama_story_flutter/widgets/atoms/button_progress_indicator.dart';
import 'package:mama_story_flutter/widgets/molecules/comic_draft_sliver_list.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class PublishComicScreen extends StatefulWidget {
  const PublishComicScreen({super.key, required this.comicId, required this.comic});

  final int comicId;
  final ComicDraft comic;

  @override
  State<PublishComicScreen> createState() => _PublishComicScreenState();
}

class _PublishComicScreenState extends State<PublishComicScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  Future _submit(WidgetRef ref) async {
    final isValid = _formKey.currentState?.saveAndValidate();
    if (isValid != true) return;

    final state = _formKey.currentState!;

    try {
      final body = ComicPublishBody.fromJson(state.value);

      await _doPublish(ref, body);
      await ComicDraftSliverList.refresh(ref);

      if (!mounted) return;
      const CreateComicRoute().go(context);
    } on DioException catch (e) {
      final errors = ValidationErrorResponse.fromJson(e.response?.data);
      if (errors.data.isNotEmpty) applyFieldsErrors(state.fields, errors.data);
    }
  }

  Future _doPublish(WidgetRef ref, ComicPublishBody body) => draftPanelsMutation.run(
    ref,
    (tsx) => tsx.get(draftRepositoryProvider).publish(widget.comicId, body),
  );

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final t = AppLocalizations.of(context)!;
        return PopScope(
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) {
              // Refresh data when user goes back
              await ComicDraftSliverList.refresh(ref);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              elevation: 1,
              title: Text(t.commonPublish),
              centerTitle: true,
              leading: IconButton(
                onPressed: () async {
                  await ComicDraftSliverList.refresh(ref);
                  if (context.mounted) context.pop();
                },
                icon: const Icon(PhosphorIconsBold.x),
              ),
              surfaceTintColor: Colors.transparent,
              shadowColor: Colors.black,
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsetsGeometry.only(
                  left: AppSpacing.padding,
                  right: AppSpacing.padding,
                  top: AppSpacing.outsider,
                ),
                child: SizedBox.expand(
                  child: SingleChildScrollView(
                    child: FormBuilder(
                      key: _formKey,
                      initialValue: {ComicPublishBodyJsonKeys.title: widget.comic.title},
                      child: Column(
                        spacing: AppSpacing.stranger,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FormBuilderTextField(
                            name: ComicPublishBodyJsonKeys.title,
                            decoration: InputDecoration(
                              labelText: t.commonTitle,
                              hintText: t.hintComicTitle,
                            ),
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                              FormBuilderValidators.minLength(8),
                            ]),
                          ),
                          FormBuilderTextField(
                            name: ComicPublishBodyJsonKeys.description,
                            decoration: InputDecoration(
                              labelText: t.commonSynopsis,
                              hintText: t.hintComicDescription,
                            ),
                            maxLines: 6,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                              FormBuilderValidators.minLength(20),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsetsGeometry.symmetric(horizontal: AppSpacing.padding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => const HomeRoute().go(context),
                      icon: const Icon(PhosphorIconsRegular.house, size: 24),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    ),
                    Expanded(
                      child: Consumer(
                        builder: (context, ref, child) {
                          final MutationState(:isPending) = ref.watch(draftPanelsMutation);
                          return FilledButton(
                            onPressed: isPending ? null : () => _submit(ref),
                            child: ButtonProgressIndicator(
                              loading: isPending,
                              child: Text(t.commonPublish),
                            ),
                          );
                        },
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        await ComicDraftSliverList.refresh(ref);
                        if (context.mounted) Navigator.pop(context);
                      },
                      icon: const Icon(PhosphorIconsRegular.arrowRight, size: 24),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
