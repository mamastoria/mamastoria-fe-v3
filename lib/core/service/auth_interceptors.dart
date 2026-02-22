import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:mama_story_flutter/core/constants/network_constants.dart';
import 'package:mama_story_flutter/core/storages/token_storage.dart';
import 'package:mama_story_flutter/core/utils/error_logger.dart';
import 'package:mama_story_flutter/models/authentication/auth.dart';
import 'package:mama_story_flutter/providers/authentication/logout_provider.dart';

/// Interceptor for handling authentication and token refresh
///
/// Features:
/// - Automatic token refresh before expiry
/// - Queue-based refresh to prevent duplicate calls (O(1) complexity)
/// - Rate limiting to prevent abuse (max 3 attempts per minute)
/// - Proper error handling with logging
/// - Automatic retry on 401 errors
class AuthInterceptor extends Interceptor {
  const AuthInterceptor(this.ref);

  final Ref ref;
  static const _context = 'AuthInterceptor';

  // Token refresh state management
  static Completer<void>? _refreshCompleter;
  static final List<DateTime> _refreshAttempts = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      // 1. Detect if this is an external request (e.g. Google Cloud Storage)
      // If the path is a full URL and doesn't point to our baseUrl, it's external.
      final isFullUrl = options.path.startsWith('http');
      final isOurApi =
          options.path.startsWith(Env.baseUrl) ||
          (!isFullUrl && (options.baseUrl.startsWith(Env.baseUrl) || options.path.startsWith('/')));

      if (!isOurApi) {
        // Strip app-specific headers that trigger CORS preflight on external domains
        options.headers.remove('Authorization');
        options.headers.remove('authorization');
        options.headers.remove('ngrok-skip-browser-warning');
        options.headers.remove('accept-language');
        options.headers.remove('Accept-Language');
        return handler.next(options);
      }

      // Wait for any ongoing refresh to complete
      if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
        ErrorLogger.logInfo('Waiting for ongoing token refresh to complete', context: _context);
        try {
          await _refreshCompleter!.future.timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              ErrorLogger.logWarning('Token refresh timeout, proceeding anyway', context: _context);
            },
          );
        } catch (e) {
          ErrorLogger.logWarning('Error waiting for refresh: $e', context: _context);
        }
      }

      final auth = await TokenStorage.getAuth();

      if (auth == null || auth.accessToken == null) {
        return handler.next(options);
      }

      // Check if token will expire soon
      final expiresAt = auth.expiresAt;
      final willExpireSoon =
          expiresAt != null &&
          expiresAt.difference(DateTime.now()) < NetworkConstants.tokenRefreshBuffer;

      if (willExpireSoon && auth.refreshToken != null) {
        ErrorLogger.logInfo('Token expiring soon, refreshing proactively', context: _context);

        try {
          await _refreshTokenWithQueue(auth.refreshToken!, ignoreRateLimit: false);

          // Get the new token after refresh
          final newAuth = await TokenStorage.getAuth();
          if (newAuth?.accessToken != null) {
            options.headers['Authorization'] = 'Bearer ${newAuth!.accessToken}';
          } else {
            // Fallback to old token if refresh somehow didn't produce new token
            options.headers['Authorization'] = 'Bearer ${auth.accessToken}';
          }
        } catch (e) {
          ErrorLogger.logWarning(
            'Proactive refresh failed, using existing token: $e',
            context: _context,
          );
          options.headers['Authorization'] = 'Bearer ${auth.accessToken}';
        }
      } else {
        options.headers['Authorization'] = 'Bearer ${auth.accessToken}';
      }
    } catch (e, stack) {
      ErrorLogger.logError('Error in request interceptor', e, stack, _context);
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final originalRequest = err.requestOptions;

    // If 401 and not already retried
    if (err.response?.statusCode == 401 &&
        originalRequest.extra['_retry'] != true &&
        (originalRequest.path.startsWith(Env.baseUrl) ||
            originalRequest.baseUrl.startsWith(Env.baseUrl))) {
      try {
        final auth = await TokenStorage.getAuth();

        if (auth?.refreshToken != null) {
          ErrorLogger.logInfo('Received 401, attempting token refresh', context: _context);

          // Attempt to refresh token (Ignore rate limit for reactive 401 refresh)
          await _refreshTokenWithQueue(auth!.refreshToken!, ignoreRateLimit: true);

          // Small delay to ensure token is fully saved
          await Future.delayed(const Duration(milliseconds: 100));

          // Get new token and retry original request
          final newAuth = await TokenStorage.getAuth();
          if (newAuth?.accessToken != null) {
            originalRequest.headers['Authorization'] = 'Bearer ${newAuth!.accessToken}';
            originalRequest.extra['_retry'] = true;

            // Retry the request with proper Dio instance
            try {
              final dio = Dio(
                BaseOptions(
                  baseUrl: Env.baseUrl,
                  connectTimeout: const Duration(seconds: 30),
                  receiveTimeout: const Duration(seconds: 30),
                ),
              );

              final response = await dio.fetch(originalRequest);
              ErrorLogger.logInfo('Retry after token refresh succeeded', context: _context);
              return handler.resolve(response);
            } catch (e, stack) {
              ErrorLogger.logError('Retry after token refresh failed', e, stack, _context);
              // Retry failed, continue to logout
            }
          } else {
            ErrorLogger.logWarning('No access token after refresh', context: _context);
          }
        } else {
          ErrorLogger.logWarning('No refresh token available for 401 retry', context: _context);
        }
      } catch (e, stack) {
        ErrorLogger.logError('Token refresh failed on 401', e, stack, _context);
        // Token refresh failed, continue to logout
      }

      // If refresh failed, logout
      ErrorLogger.logWarning('Token refresh failed, logging out user', context: _context);
      ref.read(logoutControllerProvider.notifier).triggerLogout();
    }

    return handler.next(err);
  }

  /// Refresh token with queue-based synchronization
  ///
  /// Prevents multiple simultaneous refresh requests by using a Completer.
  /// If a refresh is already in progress, subsequent calls wait for it.
  ///
  /// Complexity: O(1) - constant time, no recursive delays
  static Future<void> _refreshTokenWithQueue(
    String refreshToken, {
    bool ignoreRateLimit = false,
  }) async {
    // If refresh is already in progress, wait for it
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      ErrorLogger.logInfo('Token refresh already in progress, waiting...', context: _context);
      try {
        return await _refreshCompleter!.future.timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            ErrorLogger.logWarning('Waiting for refresh timed out', context: _context);
            throw TimeoutException('Token refresh wait timeout');
          },
        );
      } catch (e) {
        ErrorLogger.logWarning('Error while waiting for refresh: $e', context: _context);
        rethrow;
      }
    }

    // Check rate limiting (skip if forced)
    if (!ignoreRateLimit && !_checkRateLimit()) {
      ErrorLogger.logWarning('Token refresh rate limit exceeded, aborting', context: _context);
      throw Exception('Token refresh rate limit exceeded');
    }

    // Create new completer for this refresh operation
    _refreshCompleter = Completer<void>();

    try {
      ErrorLogger.logInfo('Starting token refresh', context: _context);

      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      final response = await dio
          .post('${Env.baseUrl}api/v1/auth/refresh', data: {'refresh_token': refreshToken})
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              ErrorLogger.logWarning('Token refresh request timed out', context: _context);
              throw TimeoutException('Token refresh timeout');
            },
          );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data['data'];
        final existingAuth = await TokenStorage.getAuth();

        final newAuth = (existingAuth ?? const Auth()).copyWith(
          accessToken: data['access_token'],
          refreshToken: data['refresh_token'],
          expiresAt: DateTime.now().add(Duration(seconds: data['expires_in'] ?? 3600)),
        );

        await TokenStorage.setAuth(newAuth);
        ErrorLogger.logInfo('Token refresh successful', context: _context);

        // Complete the future successfully
        if (!_refreshCompleter!.isCompleted) {
          _refreshCompleter!.complete();
        }
      } else {
        final errorMsg = 'Refresh token failed: ${response.data}';
        ErrorLogger.logError(errorMsg, response.data, null, _context);
        if (!_refreshCompleter!.isCompleted) {
          _refreshCompleter!.completeError(Exception(errorMsg));
        }
      }
    } catch (e, stack) {
      ErrorLogger.logError('Token refresh exception', e, stack, _context);
      if (!_refreshCompleter!.isCompleted) {
        _refreshCompleter!.completeError(e);
      }
      rethrow;
    } finally {
      // Clean up completer after a short delay to allow waiting calls to complete
      Future.delayed(const Duration(milliseconds: 200), () {
        _refreshCompleter = null;
      });
    }
  }

  /// Check if refresh rate limit is exceeded
  ///
  /// Allows max 3 refresh attempts per minute.
  /// Returns true if within limit, false if exceeded.
  static bool _checkRateLimit() {
    final now = DateTime.now();
    final windowStart = now.subtract(NetworkConstants.refreshRateLimitWindow);

    // Remove old attempts outside the time window
    _refreshAttempts.removeWhere((attempt) => attempt.isBefore(windowStart));

    // Check if we've exceeded the limit
    if (_refreshAttempts.length >= NetworkConstants.maxRefreshAttempts) {
      return false;
    }

    // Add current attempt
    _refreshAttempts.add(now);
    return true;
  }

  /// Reset rate limit (for testing purposes)
  static void resetRateLimit() {
    _refreshAttempts.clear();
  }
}
