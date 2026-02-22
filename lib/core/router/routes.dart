import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/router/shells/app_shell.dart';
import 'package:mama_story_flutter/screens/payment_history_screen.dart';
import 'package:mama_story_flutter/screens/commission_screen.dart';
import 'package:mama_story_flutter/screens/withdrawal_screen.dart' show WithdrawalScreen;
import 'package:mama_story_flutter/core/router/shells/editor_comic_shell.dart';
import 'package:mama_story_flutter/models/authentication/verification_code.dart';
import 'package:mama_story_flutter/models/comics/comic_detail.dart';
import 'package:mama_story_flutter/models/comics/comic_drafts.dart';
import 'package:mama_story_flutter/models/comics/comic_export.dart';
import 'package:mama_story_flutter/providers/comics/comic_drafts_provider.dart';
import 'package:mama_story_flutter/providers/comics/comic_export_provider.dart';
import 'package:mama_story_flutter/repositories/master_repository.dart';
import 'package:mama_story_flutter/screens/assets_library_screen.dart';
import 'package:mama_story_flutter/screens/adventure_fantasy_comics_screen.dart';
import 'package:mama_story_flutter/screens/boarding_screen.dart';
import 'package:mama_story_flutter/screens/change_password_screen.dart';
import 'package:mama_story_flutter/screens/comedy_lifestyle_comics_screen.dart';
import 'package:mama_story_flutter/screens/comic_detail_screen.dart';
import 'package:mama_story_flutter/screens/create_comic_screen.dart';
import 'package:mama_story_flutter/screens/drama_inspiration_comics_screen.dart';
import 'package:mama_story_flutter/screens/edit_comic_background_screen.dart';
import 'package:mama_story_flutter/screens/edit_comic_character_screen.dart';
import 'package:mama_story_flutter/screens/edit_comic_dialog_screen.dart';
import 'package:mama_story_flutter/screens/edit_comic_music_screen.dart';
import 'package:mama_story_flutter/screens/edit_draft_text_screen.dart';
import 'package:mama_story_flutter/screens/edit_profile_screen.dart';
import 'package:mama_story_flutter/screens/error_screen.dart';
import 'package:mama_story_flutter/screens/export_comic_screen.dart';
import 'package:mama_story_flutter/screens/family_kids_comics_screen.dart';
import 'package:mama_story_flutter/screens/file_download_screen.dart';
import 'package:mama_story_flutter/screens/forgot_password_screen.dart';
import 'package:mama_story_flutter/screens/generate_comic_screen.dart';
import 'package:mama_story_flutter/screens/get_premium_screen.dart';
import 'package:mama_story_flutter/screens/home_screen.dart';
import 'package:mama_story_flutter/screens/initial_language_screen.dart';
import 'package:mama_story_flutter/screens/language_screen.dart';
import 'package:mama_story_flutter/screens/loading_screen.dart';
import 'package:mama_story_flutter/screens/login_screen.dart';
import 'package:mama_story_flutter/screens/notification_screen.dart';
import 'package:mama_story_flutter/screens/performance_screen.dart';
import 'package:mama_story_flutter/screens/preview_animation_screen.dart';
import 'package:mama_story_flutter/screens/processing_draft_screen.dart';
import 'package:mama_story_flutter/screens/profile_screen.dart';
import 'package:mama_story_flutter/screens/publish_comic_screen.dart';
import 'package:mama_story_flutter/screens/read_comic_screen.dart';
import 'package:mama_story_flutter/screens/processing_video_screen.dart';
import 'package:mama_story_flutter/core/exceptions/comic_export_exception.dart';
import 'package:mama_story_flutter/screens/register_screen.dart';
import 'package:mama_story_flutter/screens/review_draft_screen.dart';
import 'package:mama_story_flutter/screens/select_character_screen.dart';
import 'package:mama_story_flutter/screens/select_story_setting.dart';
import 'package:mama_story_flutter/screens/splash_screen.dart';
import 'package:mama_story_flutter/screens/verification_code_screen.dart';
import 'package:mama_story_flutter/screens/referral_screen.dart';
import 'package:mama_story_flutter/screens/top_up_screen.dart';
import 'package:mama_story_flutter/screens/post_login_onboarding_screen.dart';
import 'package:mama_story_flutter/screens/follow_list_screen.dart';
import 'package:mama_story_flutter/screens/account_deleted_screen.dart';
import 'package:mama_story_flutter/screens/public_comic_detail_screen.dart';

part 'routes.g.dart';

@TypedStatefulShellRoute<AppShellRoute>(
  branches: [
    TypedStatefulShellBranch<HomeBranch>(
      routes: [
        TypedGoRoute<HomeRoute>(path: '/'),

        TypedGoRoute<FamilyKidsComicsRoute>(path: '/category/family-kids'),
        TypedGoRoute<AdventureFantasyComicsRoute>(path: '/category/adventure-fantasy'),
        TypedGoRoute<ComedyLifestyleComicsRoute>(path: '/category/comedy-lifestyle'),
        TypedGoRoute<DramaInspirationComicsRoute>(path: '/category/drama-inspiration'),
      ],
    ),
    TypedStatefulShellBranch<CreateComicBranch>(
      routes: [TypedGoRoute<CreateComicRoute>(path: '/create')],
    ),
    TypedStatefulShellBranch<NotificationBranch>(
      routes: [TypedGoRoute<NotificationRoute>(path: '/notification')],
    ),
    TypedStatefulShellBranch<ProfileBranch>(
      routes: [
        TypedGoRoute<ProfileRoute>(path: '/profile'),
        TypedGoRoute<EditProfileRoute>(path: '/edit-profile'),
        TypedGoRoute<PerformanceRoute>(path: '/performance'),

        TypedGoRoute<LanguageRoute>(path: '/change-language'),
        TypedGoRoute<PaymentHistoryRoute>(path: '/payment-history'),
        TypedGoRoute<CommissionRoute>(path: '/commissions'),
        TypedGoRoute<WithdrawalRoute>(path: '/withdrawals'),
        TypedGoRoute<OrganizationRoute>(path: '/organization'),
        TypedGoRoute<ReferralRoute>(path: '/referrals'),
        TypedGoRoute<FollowListRoute>(path: '/profile/follows/:userId'),
      ],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AppShell(navigationShell: navigationShell, state: state);
  }
}

class HomeBranch extends StatefulShellBranchData {
  const HomeBranch();
}

class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const HomeScreen();
  }
}

@TypedGoRoute<ComicDetailRoute>(
  path: '/comic/:comicId',
  routes: [TypedGoRoute<ComicWatchRoute>(path: 'watch')],
)
class ComicDetailRoute extends GoRouteData with $ComicDetailRoute {
  const ComicDetailRoute({required this.comicId});

  final int comicId;
  factory ComicDetailRoute.fromState(GoRouterState state) => $ComicDetailRoute._fromState(state);

  @override
  Widget build(BuildContext context, GoRouterState state) => ComicDetailScreen(comicId: comicId);
}

class ComicWatchRoute extends GoRouteData with $ComicWatchRoute {
  const ComicWatchRoute({required this.comicId});

  final int comicId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return Consumer(
      builder: (context, ref, child) {
        final provider = comicExportProvider(comicId);
        final exportData = ref.watch(provider);

        return exportData.when(
          data: (value) => PreviewAnimationScreen(
            videoData: PreviewVideoData(
              videoUrl: value.videoUrl!,
              title: value.title,
              comicId: value.comicId,
            ),
          ),
          error: (e, st) {
            // Check if error is related to processing
            if (e is ComicExportException || e.toString().contains('Media sedang diproses')) {
              return ProcessingVideoScreen(comicId: comicId);
            }

            return ErrorScreen(
              title: 'Media Belum Siap',
              message: 'Mohon Coba Lagi Beberapa saat',
              onRetry: () => ref.refresh(provider.future),
            );
          },
          loading: () => const LoadingScreen(),
        );
      },
    );
  }
}

/// Category Routes - Menampilkan komik berdasarkan 4 kategori genre
class FamilyKidsComicsRoute extends GoRouteData with $FamilyKidsComicsRoute {
  const FamilyKidsComicsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const FamilyKidsComicsScreen();
}

class AdventureFantasyComicsRoute extends GoRouteData with $AdventureFantasyComicsRoute {
  const AdventureFantasyComicsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const AdventureFantasyComicsScreen();
}

class ComedyLifestyleComicsRoute extends GoRouteData with $ComedyLifestyleComicsRoute {
  const ComedyLifestyleComicsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ComedyLifestyleComicsScreen();
}

class DramaInspirationComicsRoute extends GoRouteData with $DramaInspirationComicsRoute {
  const DramaInspirationComicsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const DramaInspirationComicsScreen();
}

class CreateComicBranch extends StatefulShellBranchData {
  const CreateComicBranch();
}

class CreateComicRoute extends GoRouteData with $CreateComicRoute {
  const CreateComicRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const CreateComicScreen();
}

@TypedGoRoute<BackgroundLibraryRoute>(path: '/backgrounds')
class BackgroundLibraryRoute extends GoRouteData with $BackgroundLibraryRoute {
  const BackgroundLibraryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AssetsLibraryScreen(label: "Latar Belakang", path: MasterPath.bg);
}

@TypedGoRoute<CharacterLibraryRoute>(path: '/characters')
class CharacterLibraryRoute extends GoRouteData with $CharacterLibraryRoute {
  const CharacterLibraryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AssetsLibraryScreen(label: "Karakter", path: MasterPath.chars);
}

//==========COMIC==========
@TypedGoRoute<GenerateComicRoute>(path: '/generate-comic')
class GenerateComicRoute extends GoRouteData with $GenerateComicRoute {
  const GenerateComicRoute({this.comicId});

  final int? comicId;

  @override
  Widget build(BuildContext context, GoRouterState state) => GenerateComicScreen(comicId: comicId);
}

@TypedGoRoute<IdleDraftRoute>(path: '/idle-draft/:comicId')
class IdleDraftRoute extends GoRouteData with $IdleDraftRoute {
  const IdleDraftRoute({required this.comicId});

  final int comicId;

  void _handleRedirect(BuildContext context, ComicDraft draft) {
    if (!context.mounted) return;

    return EditDraftTextRoute(comicId: comicId, $extra: draft).pushReplacement(context);
  }

  @override
  Widget build(BuildContext context, GoRouterState state) => Consumer(
    builder: (context, ref, child) {
      final provider = comicDraftProvider(comicId);
      final asyncDraft = ref.watch(provider);

      ref.listen(provider, (prev, next) {
        next.whenData((draft) {
          if (draft != null) {
            _handleRedirect(context, draft);
          }
        });
      });

      return asyncDraft.when(
        data: (draft) => const LoadingScreen(),
        error: (e, st) =>
            ErrorScreen(onRetry: () => ref.refresh(comicDraftProvider(comicId).future)),
        loading: () => const LoadingScreen(),
      );
    },
  );
}

@TypedGoRoute<ProcessingDraftRoute>(path: '/processing-draft/:comicId')
class ProcessingDraftRoute extends GoRouteData with $ProcessingDraftRoute {
  const ProcessingDraftRoute({required this.comicId, this.waitForRendering = false});

  final int comicId;

  /// If true, wait for rendering to complete (don't redirect to EditDraft on scriptReady)
  final bool waitForRendering;

  @override
  Widget build(context, state) =>
      ProcessingDraftScreen(comicId: comicId, waitForRendering: waitForRendering);
}

@TypedGoRoute<DraftRoute>(
  path: '/draft/:comicId',
  routes: [
    TypedGoRoute<EditDraftTextRoute>(path: 'edit-text'),
    TypedGoRoute<SelectCharacterRoute>(path: 'select-character'),
    TypedGoRoute<SelectStorySettingRoute>(path: 'select-background'),
    TypedGoRoute<ReviewDraftRoute>(path: 'review'),
    TypedGoRoute<PreviewAnimationRoute>(path: 'preview-animation'),

    TypedStatefulShellRoute<EditorComicShellRoute>(
      branches: [
        TypedStatefulShellBranch<DialogBranch>(
          routes: [TypedGoRoute<EditComicDialogRoute>(path: 'edit/dialog')],
        ),
        TypedStatefulShellBranch<CharacterBranch>(
          routes: [TypedGoRoute<EditComicCharacterRoute>(path: 'edit/character')],
        ),
        TypedStatefulShellBranch<MusicBranch>(
          routes: [TypedGoRoute<EditComicMusicRoute>(path: 'edit/music')],
        ),
        TypedStatefulShellBranch<BackgroundBranch>(
          routes: [TypedGoRoute<EditComicBackgroundRoute>(path: 'edit/background')],
        ),
      ],
    ),

    TypedGoRoute<ExportComicRoute>(path: 'export'),
    TypedGoRoute<PublishComicRoute>(path: 'publish'),
  ],
)
class DraftRoute extends GoRouteData with $DraftRoute {
  const DraftRoute({required this.comicId});

  final int comicId;
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      EditDraftTextRoute(comicId: comicId).build(context, state);
}

class ReviewDraftRoute extends GoRouteData with $ReviewDraftRoute {
  const ReviewDraftRoute({required this.comicId});

  final int comicId;

  @override
  Widget build(context, state) => ReviewDraftScreen(comicId: comicId);
}

class PreviewAnimationRoute extends GoRouteData with $PreviewAnimationRoute {
  const PreviewAnimationRoute({required this.comicId});

  final int comicId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return Consumer(
      builder: (context, ref, child) {
        final provider = comicExportProvider(comicId);
        final exportData = ref.watch(provider);

        return exportData.when(
          data: (value) => PreviewAnimationScreen(
            videoData: PreviewVideoData(
              videoUrl: value.videoUrl!,
              title: value.title,
              comicId: value.comicId,
            ),
          ),
          error: (e, st) {
            // Check if error is related to processing
            if (e is ComicExportException || e.toString().contains('Media sedang diproses')) {
              return ProcessingVideoScreen(comicId: comicId);
            }

            return ErrorScreen(
              title: 'Media Belum Siap',
              message: 'Mohon Coba Lagi Beberapa saat',
              onRetry: () => ref.refresh(provider.future),
            );
          },
          loading: () => const LoadingScreen(),
        );
      },
    );
  }
}

class EditDraftTextRoute extends GoRouteData with $EditDraftTextRoute {
  const EditDraftTextRoute({required this.comicId, this.$extra});

  final int comicId;
  final ComicDraft? $extra;

  @override
  Widget build(context, state) => EditDraftTextScreen(comicId: comicId, summary: $extra?.summary);
}

class SelectCharacterRoute extends GoRouteData with $SelectCharacterRoute {
  const SelectCharacterRoute({required this.comicId});

  final int comicId;

  @override
  Widget build(context, state) => SelectCharacterScreen(comicId: comicId);
}

class SelectStorySettingRoute extends GoRouteData with $SelectStorySettingRoute {
  const SelectStorySettingRoute({required this.comicId});

  final int comicId;

  @override
  Widget build(context, state) => SelectStorySettingScreen(comicId: comicId);
}

class DialogBranch extends StatefulShellBranchData {
  const DialogBranch();
}

class CharacterBranch extends StatefulShellBranchData {
  const CharacterBranch();
}

class MusicBranch extends StatefulShellBranchData {
  const MusicBranch();
}

class BackgroundBranch extends StatefulShellBranchData {
  const BackgroundBranch();
}

class EditorComicShellRoute extends StatefulShellRouteData {
  const EditorComicShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return EditorComicShell(
      navigationShell: navigationShell,
      comicId: int.tryParse(state.pathParameters['comicId']!)!,
    );
  }
}

class EditComicBackgroundRoute extends GoRouteData with $EditComicBackgroundRoute {
  const EditComicBackgroundRoute({required this.comicId});

  final int comicId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      EditComicBackgroundScreen(comicId: comicId);
}

class EditComicMusicRoute extends GoRouteData with $EditComicMusicRoute {
  const EditComicMusicRoute({required this.comicId});
  final int comicId;

  @override
  Widget build(BuildContext context, GoRouterState state) => const EditComicMusicScreen();
}

class EditComicCharacterRoute extends GoRouteData with $EditComicCharacterRoute {
  const EditComicCharacterRoute({required this.comicId});
  final int comicId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      EditComicCharacterScreen(comicId: comicId);
}

class EditComicDialogRoute extends GoRouteData with $EditComicDialogRoute {
  const EditComicDialogRoute({required this.comicId});
  final int comicId;

  @override
  Widget build(BuildContext context, GoRouterState state) => const EditComicDialogScreen();
}

class ExportComicRoute extends GoRouteData with $ExportComicRoute {
  const ExportComicRoute({required this.comicId, required this.$extra});

  final int comicId;
  final ComicExportData $extra;

  factory ExportComicRoute.fromState(GoRouterState state) => $ExportComicRoute._fromState(state);

  @override
  Widget build(BuildContext context, GoRouterState state) => const ExportComicScreen();
}

class PublishComicRoute extends GoRouteData with $PublishComicRoute {
  const PublishComicRoute({required this.comicId, required this.$extra});

  final int comicId;
  final ComicDraft $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PublishComicScreen(comicId: comicId, comic: $extra);
}

@TypedGoRoute<ReadComicRoute>(path: '/comic/:comicId/read')
class ReadComicRoute extends GoRouteData with $ReadComicRoute {
  const ReadComicRoute({required this.comicId});

  final int comicId;

  @override
  Widget build(BuildContext context, GoRouterState state) => ReadComicScreen(comicId: comicId);
}

//==========END_COMIC==========

class NotificationBranch extends StatefulShellBranchData {
  const NotificationBranch();
}

class NotificationRoute extends GoRouteData with $NotificationRoute {
  const NotificationRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const NotificationScreen();
}

//==========PROFILE==========
class ProfileBranch extends StatefulShellBranchData {
  const ProfileBranch();
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ProfileScreen();
}

class EditProfileRoute extends GoRouteData with $EditProfileRoute {
  const EditProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const EditProfileScreen();
}

class PerformanceRoute extends GoRouteData with $PerformanceRoute {
  const PerformanceRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const PerformanceScreen();
}

class LanguageRoute extends GoRouteData with $LanguageRoute {
  const LanguageRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const LanguageScreen();
}

class PaymentHistoryRoute extends GoRouteData with $PaymentHistoryRoute {
  const PaymentHistoryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const PaymentHistoryScreen();
}

class CommissionRoute extends GoRouteData with $CommissionRoute {
  const CommissionRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const CommissionScreen();
}

class WithdrawalRoute extends GoRouteData with $WithdrawalRoute {
  const WithdrawalRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const WithdrawalScreen();
}

class OrganizationRoute extends GoRouteData with $OrganizationRoute {
  const OrganizationRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const Scaffold(body: Center(child: Text('Organization Screen')));
}

class ReferralRoute extends GoRouteData with $ReferralRoute {
  const ReferralRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const ReferralScreen();
}

class FollowListRoute extends GoRouteData with $FollowListRoute {
  const FollowListRoute({required this.userId, this.initialTab = 0});
  final int userId;
  final int initialTab; // 0: Followers, 1: Following

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      FollowListScreen(userId: userId, initialTab: initialTab);
}

//==========END PROFILE==========

// Initial Language Selection Route (shown before boarding for first-time users)
@TypedGoRoute<InitialLanguageRoute>(path: '/initial-language')
class InitialLanguageRoute extends GoRouteData with $InitialLanguageRoute {
  const InitialLanguageRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const InitialLanguageScreen();
  }
}

@TypedGoRoute<SplashRoute>(path: '/splash')
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const SplashScreen();
  }
}

// Public Comic Detail Route (no auth required)
@TypedGoRoute<PublicComicRoute>(path: '/public/comic/:comicId')
class PublicComicRoute extends GoRouteData with $PublicComicRoute {
  const PublicComicRoute({required this.comicId});

  final int comicId;

  factory PublicComicRoute.fromState(GoRouterState state) => $PublicComicRoute._fromState(state);

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return PublicComicDetailScreen(comicId: comicId);
  }
}

//==========AUTH==========
@TypedGoRoute<BoardingRoute>(
  path: '/boarding',
  routes: [
    TypedGoRoute<LoginRoute>(path: 'login'),
    TypedGoRoute<ForgotPasswordRoute>(
      path: 'forgot-password',
      routes: [TypedGoRoute<ChangePasswordRoute>(path: 'change-password')],
    ),
    TypedGoRoute<RegisterRoute>(path: 'register'),
    TypedGoRoute<VerifyRoute>(path: 'verify-code'),
  ],
)
class BoardingRoute extends GoRouteData with $BoardingRoute {
  const BoardingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const BoardingScreen();
  }
}

class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const LoginScreen();
  }
}

class ForgotPasswordRoute extends GoRouteData with $ForgotPasswordRoute {
  const ForgotPasswordRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ForgotPasswordScreen();
  }
}

class ChangePasswordRoute extends GoRouteData with $ChangePasswordRoute {
  const ChangePasswordRoute({required this.email});

  final String email;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final extra = state.extra as Map<String, dynamic>?;
    final token = extra?['token'] as String? ?? state.uri.queryParameters['token'];
    return ChangePasswordScreen(email: email, resetToken: token);
  }
}

class RegisterRoute extends GoRouteData with $RegisterRoute {
  const RegisterRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const RegisterScreen();
  }
}

class VerifyRoute extends GoRouteData with $VerifyRoute {
  const VerifyRoute({required this.$extra});

  final VerifyItem $extra;

  factory VerifyRoute.fromState(GoRouterState state) => $VerifyRoute._fromState(state);

  @override
  Widget build(BuildContext context, GoRouterState state) => const VerificationCodeScreen();
}

//==========END_AUTH==========

@TypedGoRoute<GetPremiumRoute>(path: '/get-premium')
class GetPremiumRoute extends GoRouteData with $GetPremiumRoute {
  const GetPremiumRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const GetPremiumScreen();
  }
}

@TypedGoRoute<FileDownloadRoute>(path: '/download-single-file')
class FileDownloadRoute extends GoRouteData with $FileDownloadRoute {
  const FileDownloadRoute({required this.$extra});

  final String $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) => FileDownloadScreen(fileUrl: $extra);
}

@TypedGoRoute<TopUpRoute>(path: '/top-up')
class TopUpRoute extends GoRouteData with $TopUpRoute {
  const TopUpRoute({this.selectedPackageId});

  final int? selectedPackageId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      TopUpScreen(selectedPackageId: selectedPackageId);
}

@TypedGoRoute<PostLoginOnboardingRoute>(path: '/post-onboarding')
class PostLoginOnboardingRoute extends GoRouteData with $PostLoginOnboardingRoute {
  const PostLoginOnboardingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const PostLoginOnboardingScreen();
}

@TypedGoRoute<PreviewVideoRoute>(path: '/preview-video')
class PreviewVideoRoute extends GoRouteData with $PreviewVideoRoute {
  const PreviewVideoRoute({required this.$extra});

  final PreviewVideoData $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PreviewAnimationScreen(videoData: $extra);
}

@TypedGoRoute<AccountDeletedRoute>(path: '/account-deleted')
class AccountDeletedRoute extends GoRouteData with $AccountDeletedRoute {
  const AccountDeletedRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AccountDeletedScreen();
}
