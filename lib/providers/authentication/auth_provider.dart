import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:mama_story_flutter/core/storages/profile_storage.dart';
import 'package:mama_story_flutter/core/storages/token_storage.dart';
import 'package:mama_story_flutter/core/utils/json_converters.dart';
import 'package:mama_story_flutter/models/authentication/auth.dart';
import 'package:mama_story_flutter/models/authentication/login.dart';
import 'package:mama_story_flutter/models/services/validation_error_response.dart';
import 'package:mama_story_flutter/models/services/base_response.dart';

import 'package:mama_story_flutter/providers/authentication/logout_provider.dart';
import 'package:mama_story_flutter/services/firebase_auth_service.dart';

import 'package:mama_story_flutter/repositories/auth_repository.dart';
import 'package:mama_story_flutter/repositories/commission_repository.dart';
import 'package:mama_story_flutter/repositories/notification_repository.dart';
import 'package:mama_story_flutter/repositories/profile_repository.dart';
import 'package:mama_story_flutter/repositories/payment_transaction_repository.dart';
import 'package:mama_story_flutter/repositories/subscription_repository.dart';
import 'package:mama_story_flutter/providers/profiles/profile_provider.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier with WidgetsBindingObserver {
  static final googleMutation = Mutation();

  @override
  Future<Auth> build() async {
    // Listen for logout triggers from interceptor
    ref.listen(logoutControllerProvider, (_, count) {
      if (count > 0) logout();
    });

    // Register lifecycle observer to refresh credits when app is resumed
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));

    try {
      final auth = await TokenStorage.getAuth();

      if (auth == null) {
        return const Auth();
      }

      // If we have an access token, fetch latest profile to sync credits in background
      if (auth.accessToken != null && auth.accessToken!.isNotEmpty) {
        // We call refreshUserProfile but pass the 'auth' we just got because 'state' isn't set yet
        _refreshProfileInternal(initialAuth: auth);
        return auth;
      }

      // No access token but have refresh token - try to refresh
      if (auth.refreshToken != null && auth.refreshToken!.isNotEmpty) {
        try {
          final refreshedAuth = await _refresh(auth.refreshToken!, currentUser: auth.user);
          // Refresh successful
          return refreshedAuth;
        } on DioException catch (e) {
          if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
            // Refresh failed (401/403), clearing auth
            await _clear();
            return const Auth();
          }
          return auth;
        } catch (e) {
          debugPrint('Error refreshing token: $e');
          return auth;
        }
      }

      return const Auth();
    } catch (e) {
      // Error occurred in build
      return const Auth();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshUserProfile();
    }
  }

  Future<void> login(LoginBody body) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(authRepositoryProvider);
      BaseResponse<Auth> authResponse;

      // Try normal login first
      try {
        authResponse = await repo.login(body);
      } on DioException catch (e) {
        // If normal login fails and API returns 422/401, try dev login as fallback (development only)
        if (kDebugMode &&
            (e.response?.statusCode == 422 ||
                e.response?.statusCode == 401 ||
                e.type == DioExceptionType.connectionTimeout)) {
          debugPrint('⚠️ [DEV MODE] Normal login failed, trying dev login endpoint...');
          authResponse = await repo.devLogin({
            'identifier': body.phoneNumber,
            'password': body.password,
          });
        } else {
          rethrow;
        }
      }

      final authData = authResponse.data;
      if (authData == null) {
        throw Exception('Auth data is null');
      }
      final authWithExpiry = authData.copyWith(
        expiresAt: DateTime.now().add(const Duration(seconds: 3600)),
      );
      await TokenStorage.setAuth(authWithExpiry);
      state = AsyncValue.data(authWithExpiry);
      // Immediately refresh profile to ensure User object is fully hydrated
      await refreshUserProfile();
    } on DioException catch (e, st) {
      final validationError = ValidationErrorResponse.fromJson(e.response?.data);
      state = AsyncError(validationError, st);
      throw validationError;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> loginWithGoogle() => googleMutation.run(ref, (tsx) async {
    try {
      debugPrint('🔵 ============ FIREBASE SIGN-IN START ============');
      debugPrint('🔵 Platform: $defaultTargetPlatform');
      debugPrint('🔵 Time: ${DateTime.now()}');

      // Use Firebase Auth for sign-in (no timeout - let user control popup)
      final userCredential = await FirebaseAuthService.signInWithGoogle();

      if (userCredential == null) {
        debugPrint('ℹ️ Firebase Sign-In cancelled by user - silently returning');
        // User cancelled popup - don't throw error, just return silently
        return;
      }

      debugPrint('🟢 Firebase Sign-In successful');
      debugPrint('🟢 User: ${userCredential.user?.email}');

      // Get Firebase ID token
      debugPrint('🔵 Getting Firebase ID token...');
      final idToken = await userCredential.user?.getIdToken().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('🔴 TIMEOUT: Getting ID token took more than 10 seconds');
          throw Exception('Gagal mendapatkan token. Silakan coba lagi');
        },
      );

      if (idToken == null) {
        debugPrint('🔴 CRITICAL: No ID token received from Firebase');
        throw Exception('Gagal mendapatkan token autentikasi');
      }

      debugPrint('🔵 ID Token obtained: ✓ (${idToken.substring(0, 20)}...)');
      debugPrint('🔵 Sending token to backend...');

      // Send Firebase ID token to backend
      final repo = ref.read(authRepositoryProvider);
      BaseResponse<Auth> authResponse;

      final locale = ref.read(localeProvider);
      try {
        authResponse = await repo
            .googleCallback({'id_token': idToken, 'language': locale.value?.languageCode})
            .timeout(
              const Duration(seconds: 15),
              onTimeout: () {
                debugPrint('🔴 TIMEOUT: Backend API call took more than 15 seconds');
                throw Exception('Server tidak merespons. Silakan coba lagi');
              },
            );
      } on DioException catch (e) {
        // If backend verification fails (no internet/Firebase), try dev endpoint
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.connectionError ||
            e.response?.statusCode == 401 ||
            e.response?.statusCode == 500) {
          debugPrint('⚠️  Normal Google login failed, trying dev endpoint...');
          try {
            // Try dev endpoint as fallback
            authResponse = await repo.devGoogleCallback({
              'id_token': idToken,
              'language': locale.value?.languageCode,
            });
            debugPrint('✅ Dev endpoint fallback successful');
          } catch (devError) {
            debugPrint('🔴 Dev endpoint also failed: $devError');
            rethrow;
          }
        } else {
          rethrow;
        }
      }

      debugPrint('🟢 Backend response received successfully');

      final auth = authResponse.data;
      if (auth == null) {
        throw Exception('Auth data is null');
      }
      final authWithExpiry = auth.copyWith(
        expiresAt: DateTime.now().add(const Duration(seconds: 3600)),
      );

      debugPrint('🔵 Updating FCM token...');
      try {
        await updateFcmToken(authWithExpiry).timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            debugPrint('⚠️  FCM token update timeout (non-critical)');
          },
        );
        debugPrint('🟢 FCM token updated successfully');
      } catch (e) {
        debugPrint('⚠️  FCM token update failed (non-critical): $e');
      }

      debugPrint('🔵 Saving auth to storage...');
      await TokenStorage.setAuth(authWithExpiry);
      debugPrint('🟢 Auth saved to storage');

      // Do NOT auto-skip onboarding here; let router show PostLoginOnboarding

      state = AsyncValue.data(authWithExpiry);
      debugPrint('🟢 State updated');

      debugPrint('🔵 Refreshing user profile...');
      try {
        await refreshUserProfile().timeout(
          const Duration(seconds: 8),
          onTimeout: () {
            debugPrint('⚠️  refreshUserProfile timeout (non-critical)');
            // swallow timeout; keep navigation flow
            return;
          },
        );
        debugPrint('🟢 User profile refreshed');
      } catch (e) {
        debugPrint('⚠️  refreshUserProfile failed (non-critical): $e');
      }

      debugPrint('🟢 ============ FIREBASE SIGN-IN SUCCESS ============');
    } on DioException catch (e, st) {
      debugPrint('🔴 ============ FIREBASE SIGN-IN FAILED (DioException) ============');
      debugPrint('🔴 Status Code: ${e.response?.statusCode}');
      debugPrint('🔴 Message: ${e.message}');

      String errorMessage = 'Gagal login dengan Google';
      if (e.response?.statusCode == 401) {
        errorMessage = 'Email tidak terdaftar atau tidak diizinkan';
      } else if (e.response?.statusCode == 500) {
        errorMessage = 'Terjadi kesalahan di server. Silakan coba lagi';
      } else if (e.message?.contains('network') == true ||
          e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Tidak ada koneksi internet';
      }

      state = AsyncValue.error(errorMessage, st);
      throw Exception(errorMessage);
    } catch (e, st) {
      debugPrint('🔴 ============ FIREBASE SIGN-IN FAILED (General) ============');
      debugPrint('🔴 Error: $e');

      String errorMessage = 'Terjadi kesalahan: ${e.toString()}';

      if (e is PlatformException) {
        debugPrint('🔴 Platform Exception Details:');
        debugPrint('   Code: ${e.code}');
        debugPrint('   Message: ${e.message}');
        debugPrint('   Details: ${e.details}');
        // Show specific error to user for debugging
        errorMessage = 'Google Sign-In Error: [${e.code}] ${e.message}';
      } else if (e.toString().contains('PlatformException')) {
        errorMessage = 'Google Sign-In Error (Raw): $e';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Tidak ada koneksi internet';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'Koneksi timeout. Silakan coba lagi';
      } else if (e.toString().contains('SIGN_IN_FAILED')) {
        errorMessage = 'Login gagal (SIGN_IN_FAILED). Cek koneksi atau konfigurasi.';
      } else if (e.toString().contains('Login dibatalkan') || e.toString().contains('cancelled')) {
        // User cancelled - don't show error
        debugPrint('ℹ️ Sign-in cancelled by user, not showing error');
        return;
      }

      state = AsyncValue.error(errorMessage, st);
      throw Exception(errorMessage);
    }
  });

  Future<void> updateFcmToken(Auth auth) async {
    final repo = ref.read(authRepositoryProvider);
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      final accessToken = auth.accessToken;
      if (fcmToken == null || accessToken == null) return;
      await repo.updateFcmToken(
        fcmToken: fcmToken,
        bearerToken: const BearerTokenConverter().toJson(accessToken),
      );
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
    }
  }

  Future<void> logout() async {
    if (state.value == null || state.value!.accessToken == null) return;
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.logout(
        body: state.requireValue,
        token: const BearerTokenConverter().toJson(state.requireValue.accessToken!),
      );
    } catch (e) {
      debugPrint('Error logging out: $e');
    } finally {
      await _clear();
      state = const AsyncValue.data(Auth());
    }
  }

  Future<void> deleteAccount() async {
    if (state.value == null || state.value!.accessToken == null) return;
    try {
      final repo = ref.read(profileRepositoryProvider);
      await repo.deleteAccount();

      await _clear();
      state = const AsyncValue.data(Auth());
    } catch (e) {
      debugPrint('Error deleting account: $e');
      rethrow;
    }
  }

  Future<void> updateCredit({
    required double amount,
    required String description,
    required ProfileRepository repo,
    String type = 'subtract',
    bool skipReferralCheck = false,
  }) async {
    final currentUser = state.value?.user ?? (await TokenStorage.getAuth())?.user;
    final currentToken = state.value?.accessToken ?? (await TokenStorage.getAuth())?.accessToken;

    if (currentUser == null || currentToken == null) return;

    final currentCredit = currentUser.kredit ?? 0.0;
    if (type == 'subtract' && currentCredit < amount) {
      throw Exception("Insufficient credit");
    }

    double newCredit = currentCredit;
    if (type == 'subtract') {
      newCredit -= amount;
    } else if (type == 'add') {
      newCredit += amount;
    }

    try {
      if (type == 'add' && currentUser.idUsers != null && !skipReferralCheck) {
        await _checkAndProcessReferralBonus(currentUser.idUsers!, currentUser.fullName ?? 'User');
      }

      // Use the appropriate endpoint based on type
      if (type == 'add') {
        if (currentUser.idUsers == null) throw Exception("User ID required for adding credit");
        await repo.addCredit({
          'amount': amount,
          'description': description,
        }, userId: currentUser.idUsers!);
      } else if (type == 'subtract') {
        await repo.subtractCredit({'amount': amount, 'description': description});
      }

      final updatedUser = currentUser.copyWith(kredit: newCredit);
      final updatedAuth =
          state.value?.copyWith(user: updatedUser) ??
          Auth(user: updatedUser, accessToken: currentToken);

      state = AsyncValue.data(updatedAuth);
      await TokenStorage.setAuth(updatedAuth);

      // Also update ProfileStorage to sync credit across different providers
      final cachedProfile = await ProfileStorage.getProfile();
      if (cachedProfile != null) {
        final updatedProfile = cachedProfile.copyWith(kredit: newCredit);
        await ProfileStorage.setProfile(updatedProfile);
      }

      // Invalidate profileProvider to force refresh in profile screen
      ref.invalidate(profileProvider);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _checkAndProcessReferralBonus(int userId, String userFullName) async {
    try {
      final subscriptionRepo = ref.read(subscriptionRepositoryProvider);
      final notificationRepo = ref.read(notificationRepositoryProvider);
      final commissionRepo = ref.read(commissionRepositoryProvider);

      final bonusData = await subscriptionRepo.checkReferralBonus(userId: userId);

      if (bonusData.data == true && bonusData.referrerId != null) {
        final referrerId = bonusData.referrerId!;

        // 1. Create Notification
        await notificationRepo.create({
          'user_id': referrerId,
          "type": "info",
          'title':
              'Hore, kamu mendapat komisi 10 token, teman referalmu melakukan Top Up pertama kalinya',
          'message': 'Referal mu $userFullName berhasil melakukan Top Up pertama kalinya',
          'data': '',
        });

        // 2. Create Commission
        await commissionRepo.create({
          'id_user': referrerId,
          'kredit': 10.0,
          'type': 'topup_success',
          'keterangan':
              'kamu mendapat komisi 10 token, teman referalmu melakukan Top Up pertama kalinya',
        });

        // create payment_transaction
        final paymentTransactionRepo = ref.read(paymentTransactionRepositoryProvider);
        await paymentTransactionRepo.create({
          "user_id": referrerId,
          "type_transaction": "commission",
          "amount": 10.0,
          "status": "success",
        });
      }
    } catch (e) {
      debugPrint('Error processing referral bonus: $e');
    }
  }

  Future<Auth> _refresh(String refreshToken, {User? currentUser}) async {
    final repo = ref.read(authRepositoryProvider);
    final response = await repo.refresh({'refresh_token': refreshToken});
    final newAuth = response.data;
    if (newAuth == null) {
      throw Exception('Auth response is null');
    }
    if ((newAuth.user == null || newAuth.user?.idUsers == null) && currentUser != null) {
      return newAuth.copyWith(user: currentUser);
    }
    await TokenStorage.setAuth(newAuth);
    return newAuth;
  }

  // Internal helper to allow refresh during build()
  Future<void> _refreshProfileInternal({Auth? initialAuth}) async {
    await Future.delayed(Duration.zero); // Ensure we don't block build
    await refreshUserProfile(initialAuth: initialAuth);
  }

  Future<void> refreshUserProfile({Auth? initialAuth}) async {
    // 1. Get current auth from state OR passed initial OR Storage
    Auth? currentAuth = initialAuth ?? state.value;
    if (currentAuth == null || currentAuth.accessToken == null) {
      currentAuth = await TokenStorage.getAuth();
    }

    if (currentAuth?.accessToken == null) {
      return;
    }

    final repo = ref.read(profileRepositoryProvider);
    try {
      final response = await repo.getProfile();
      final profile = response.data;
      if (profile == null) return;

      // 2. Hydrate User object from ProfileData response
      // Even if currentAuth.user is null, we build it from scratch
      final currentUser = currentAuth!.user ?? const User();
      final updatedUser = currentUser.copyWith(
        idUsers: profile.idUsers ?? currentUser.idUsers,
        fullName: profile.fullName ?? currentUser.fullName,
        username: profile.username ?? currentUser.username,
        email: profile.email ?? currentUser.email,
        phoneNumber: profile.phoneNumber ?? currentUser.phoneNumber,
        kredit: profile.kredit ?? currentUser.kredit,
        isVerified: profile.isVerified ?? currentUser.isVerified,
        watermark: profile.watermark,
        isPremium: profile.isPremium,
        premiumUsesRemaining: profile.premiumUsesRemaining,
        premiumActivatedAt: profile.premiumActivatedAt,
        sponsorWatermarkId: profile.sponsorWatermarkId,
      );

      final updatedAuth = currentAuth.copyWith(
        user: updatedUser,
        accessToken: currentAuth.accessToken,
      );

      // 3. Update State and persistence
      state = AsyncValue.data(updatedAuth);
      await TokenStorage.setAuth(updatedAuth);
      await ProfileStorage.setProfile(profile);
    } catch (e) {
      // If we get 401/403 here, we should probably logout
      if (e is DioException && (e.response?.statusCode == 401 || e.response?.statusCode == 403)) {
        // Profile sync failed with 401/403. User session might be invalid.
      }
    }
  }

  Future<bool> shouldShowPostLoginOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getBool('has_seen_post_onboarding') ?? false) == false;
  }

  Future<void> setPostLoginOnboardingShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_post_onboarding', true);
    // Invalidate the provider to trigger a refresh in the router
    ref.invalidate(shouldShowOnboardingProvider);
  }

  Future<bool> shouldShowNavigationCoachmarks() async {
    final prefs = await SharedPreferences.getInstance();

    // Ensure Post-Login Onboarding is considered "seen" (marked true) before showing coachmarks.
    // Use explicit check: if it's not strictly true, don't show coachmarks yet.
    final hasSeenOnboarding = prefs.getBool('has_seen_post_onboarding') ?? false;
    if (!hasSeenOnboarding) return false;

    return (prefs.getBool('has_seen_navigation_coachmarks') ?? false) == false;
  }

  Future<void> setNavigationCoachmarksShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_navigation_coachmarks', true);
  }

  Future<void> _clear() async {
    await TokenStorage.clearAuth();
    await ProfileStorage.clearProfile();

    // Clear onboarding and coachmarks flags so they reappear on next login
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('has_seen_post_onboarding');
    await prefs.remove('has_seen_navigation_coachmarks');

    // Invalidate onboarding provider so it re-evaluates on next login
    ref.invalidate(shouldShowOnboardingProvider);
  }
}

@Riverpod(keepAlive: true)
Future<Authenticated> isAuthenticated(Ref ref) async {
  final authAsync = ref.watch(authProvider);
  final auth = authAsync.value;
  RemoteMessage? message;
  try {
    message = await FirebaseMessaging.instance.getInitialMessage().timeout(
      const Duration(seconds: 3),
    );
  } catch (e) {
    debugPrint('Error getting initial message: $e');
  }
  return Authenticated(
    isAuthenticated: auth?.accessToken != null && auth!.accessToken!.isNotEmpty,
    message: message,
  );
}

@Riverpod(keepAlive: true)
Future<bool> shouldShowOnboarding(Ref ref) async {
  return ref.read(authProvider.notifier).shouldShowPostLoginOnboarding();
}
