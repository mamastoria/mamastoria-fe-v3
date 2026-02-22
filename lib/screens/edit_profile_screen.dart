import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mama_story_flutter/core/constants/spacing.dart';
import 'package:mama_story_flutter/core/storages/profile_storage.dart';
import 'package:mama_story_flutter/models/profiles/profile.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/providers/service/api_service_mutation.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/widgets/organisms/profile_information_form.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:mama_story_flutter/l10n/app_localizations.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndUploadImage(WidgetRef ref, ProfileData profile) async {
    final t = AppLocalizations.of(context)!;
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final bytes = await image.readAsBytes();
      final formData = FormData.fromMap({
        'photo': MultipartFile.fromBytes(bytes, filename: image.name),
      });

      await _uploadImage(ref, formData);
    } catch (e) {
      _showErrorSnackbar(t.imagePickerError);
    }
  }

  Future<void> _uploadImage(WidgetRef ref, FormData data) async {
    final t = AppLocalizations.of(context)!;
    try {
      final repo = ref.read(profileRepositoryProvider);
      await apiServiceMutation.run(ref, (tsx) async {
        await repo.updatePhoto(data);
        return null;
      });
      // Clear cache so the provider fetches fresh data immediately
      await ProfileStorage.clearProfile();
      ref.invalidate(profileProvider);
      _showSuccessSnackbar(t.profilePhotoUpdated);
    } catch (e) {
      _showErrorSnackbar(
        t.imageUploadError,
      );
    }
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        content: Text(message, textAlign: TextAlign.center),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Theme.of(context).colorScheme.error,
        content: Text(message, textAlign: TextAlign.center),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      color: colorScheme.surface,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(title: Text(t.editProfileTitle)),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.friend)),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.padding),
              sliver: SliverList.list(
                children: [
                  Consumer(
                    builder: (context, ref, child) {
                      final asyncProfile = ref.watch(profileProvider);
                      return asyncProfile.maybeWhen(
                        data: (profile) => _profileImage(colorScheme, ref, profile),
                        loading: () => _profileImageSkeleton(colorScheme),
                        orElse: () => _profileImageSkeleton(colorScheme),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.outsider),
                  Consumer(
                    builder: (context, ref, child) {
                      final asyncProfile = ref.watch(profileProvider);

                      return asyncProfile.maybeWhen(
                        data: (profile) => ProfileInformationForm(profile: profile),
                        loading: ProfileInformationForm.skeleton,
                        orElse: () => const SizedBox.shrink(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileImage(ColorScheme colorScheme, WidgetRef ref, ProfileData profile) {
    const size = 64.0;
    final isPending = ref.watch(apiServiceMutation).isPending;

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.onSurfaceVariant,
            radius: size,
            backgroundImage: profile.profilePhotoPath != null
                ? NetworkImage(profile.profilePhotoPath!)
                : null,
            child: isPending
                ? const CircularProgressIndicator()
                : (profile.profilePhotoPath == null
                      ? Icon(
                          PhosphorIconsRegular.user,
                          size: size,
                          color: colorScheme.onInverseSurface,
                        )
                      : null),
          ),

          Positioned(
            bottom: -12,
            right: 0,
            child: IconButton(
              onPressed: isPending ? null : () => _pickAndUploadImage(ref, profile),
              icon: const Icon(PhosphorIconsRegular.camera),
              style: FilledButton.styleFrom(
                foregroundColor: colorScheme.surface,
                backgroundColor: colorScheme.primary,
                disabledBackgroundColor: colorScheme.onSurface.withOpacity(0.12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileImageSkeleton(ColorScheme colorScheme) {
    const size = 64.0;

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.onSurfaceVariant,
            radius: size,
            child: Icon(PhosphorIconsRegular.user, size: size, color: colorScheme.onInverseSurface),
          ),
        ],
      ),
    );
  }
}
