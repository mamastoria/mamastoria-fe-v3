import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mama_story_flutter/core/router/routes.dart';
import 'package:mama_story_flutter/core/utils/notification_util.dart';
import 'package:mama_story_flutter/models/authentication/auth.dart';
import 'package:mama_story_flutter/models/messages/notifications.dart';
import 'package:mama_story_flutter/providers/authentication/auth_provider.dart';
import 'package:mama_story_flutter/providers/localization/locale_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router_config_provider.g.dart';

@Riverpod(keepAlive: true)
class RouterConfigNotifier extends _$RouterConfigNotifier {
  @override
  GoRouter build() {
    final routerKey = GlobalKey<NavigatorState>(debugLabel: 'routerKey');
    final authNotifier = ValueNotifier<AsyncValue<Authenticated>>(const AsyncLoading());
    final messageNotifier = ValueNotifier<AsyncValue<RemoteMessage?>>(const AsyncLoading());
    final onboardingNotifier = ValueNotifier<AsyncValue<bool>>(const AsyncLoading());
    final languageSelectionNotifier = ValueNotifier<AsyncValue<bool>>(const AsyncLoading());

    ref.listen(
      isAuthenticatedProvider,
      (prev, next) => next.whenData((auth) {
        // Separatin because if i combine it, it will gonna cause loop redirection
        messageNotifier.value = AsyncData(auth.message);
        authNotifier.value = AsyncData(auth);
      }),
      fireImmediately: true,
    );

    ref.listen(
      shouldShowOnboardingProvider,
      (prev, next) => onboardingNotifier.value = next,
      fireImmediately: true,
    );

    ref.listen(
      needsInitialLanguageSelectionProvider,
      (prev, next) => languageSelectionNotifier.value = next,
      fireImmediately: true,
    );

    final router = GoRouter(
      navigatorKey: routerKey,
      refreshListenable: Listenable.merge([authNotifier, onboardingNotifier, languageSelectionNotifier]),
      initialLocation: const SplashRoute().location,
      routes: $appRoutes,
      redirect: (context, state) {
        // Allow public routes and login without authentication
        final fullPath = state.fullPath;
        final isPublicRoute = fullPath?.startsWith('/public/') ?? false;
        final isLoginRoute = fullPath == '/boarding/login';
        final isInitialLanguageRoute = fullPath == '/initial-language';
        print(
          'DEBUG ROUTER: fullPath=$fullPath, matchedLocation=${state.matchedLocation}, uri.path=${state.uri.path}, isPublicRoute=$isPublicRoute, isLoginRoute=$isLoginRoute',
        );
        if (isPublicRoute || isLoginRoute) {
          print('DEBUG ROUTER: Allowing public/login route access');
          return null;
        }

        final isAuth = authNotifier.value;
        final isOnboardingStatus = onboardingNotifier.value;
        final needsLanguageSelection = languageSelectionNotifier.value;

        final fallbackRoute = const BoardingRoute().location;
        final onboardingRoute = const PostLoginOnboardingRoute().location;
        final initialLanguageRoute = const InitialLanguageRoute().location;

        // Check if user needs to select language first (for unauthenticated users)
        final isBoarding = state.uri.path.startsWith(fallbackRoute);
        final isSplash = state.uri.path == const SplashRoute().location;

        // Handle unauthenticated users - check language selection first
        final isAuthenticated = isAuth.value?.isAuthenticated ?? false;
        if (!isAuthenticated) {
          // If on initial language screen, allow it
          if (isInitialLanguageRoute) {
            return null;
          }
          
          // Check if language selection is needed
          if (needsLanguageSelection.hasValue && needsLanguageSelection.value == true) {
            // If not on language screen, redirect to it
            if (!isInitialLanguageRoute) {
              return initialLanguageRoute;
            }
            return null;
          }
          
          // If language is selected and on splash, go to boarding
          if (isSplash) {
            return fallbackRoute;
          }
        }

        if (isBoarding) {
          final shouldRedirect = isAuth.value?.isAuthenticated ?? false;
          if (shouldRedirect) {
            // Check for onboarding requirement first
            if (isOnboardingStatus.hasValue && isOnboardingStatus.value == true) {
              return onboardingRoute;
            }
            // If onboarding status is strictly false (loaded and not needed), go Home
            if (isOnboardingStatus.hasValue && isOnboardingStatus.value == false) {
              return const HomeRoute().location;
            }
            // If onboarding status is loading/unknown, go to Splash to wait
            return const SplashRoute().location;
          }
          return null;
        }

        if (isAuth.isLoading || !isAuth.hasValue) {
          // No auth info yet → stay on splash
          return const SplashRoute().location;
        }

        // Immediately prioritize onboarding when authenticated
        if (isAuthenticated) {
          // If onboarding state is not ready, wait on splash
          if (isOnboardingStatus.isLoading || !isOnboardingStatus.hasValue) {
            return const SplashRoute().location;
          }
          // If onboarding required, always redirect there first
          if (isOnboardingStatus.value == true && state.uri.path != const PostLoginOnboardingRoute().location) {
            return const PostLoginOnboardingRoute().location;
          }
        }

        if (isSplash) {
          if (isAuthenticated) {
            if (isOnboardingStatus.hasValue && isOnboardingStatus.value == true) {
              return onboardingRoute;
            }
            return const HomeRoute().location;
          }
          return fallbackRoute;
        }

        if (!isAuthenticated) {
          return fallbackRoute;
        }

        // Post-login Onboarding check
        if (isAuthenticated && isOnboardingStatus.hasValue && isOnboardingStatus.value == true) {
          if (state.uri.path != onboardingRoute) {
            return onboardingRoute;
          }
          return null; // Already on onboarding
        }

        // If we are on onboarding but shouldn't be (e.g. just finished it), go home
        if (state.uri.path == onboardingRoute && (isOnboardingStatus.value == false)) {
          return const HomeRoute().location;
        }

        final message = messageNotifier.value;
        final isHasMessage = message.value != null && !message.isLoading && message.hasValue;
        if (isHasMessage && message.value!.data.isNotEmpty) {
          messageNotifier.value = const AsyncData(null);

          final notification = NotificationData.fromJson(message.value!.data);
          final notifTarget = NotificationUtil(notification).getTarget()?.location;
          return notifTarget;
        }

        return null;
      },
    );

    ref.onDispose(router.dispose);
    ref.onDispose(authNotifier.dispose);

    return router;
  }
}
