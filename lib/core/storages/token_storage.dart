import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mama_story_flutter/core/utils/error_logger.dart';
import 'package:mama_story_flutter/models/authentication/auth.dart';

/// Secure storage for authentication tokens
///
/// Handles persistence of auth tokens with proper error handling
/// and validation. Automatically clears corrupted data.
class TokenStorage {
  TokenStorage._();

  static const _storageKey = "auth_json";
  static const _context = 'TokenStorage';
  
  // Create storage with specific options for better compatibility
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  /// Get the stored auth token, or null if none exists
  ///
  /// Returns null if:
  /// - No token is stored
  /// - Stored data is corrupted
  /// - JSON parsing fails
  ///
  /// Automatically clears corrupted data to prevent future errors.
  static Future<Auth?> getAuth() async {
    try {
      final jsonString = await _storage.read(key: _storageKey);

      if (jsonString == null) {
        return null;
      }

      // Validate JSON before parsing
      if (jsonString.isEmpty || !jsonString.startsWith('{')) {
        ErrorLogger.logWarning('Invalid auth JSON format, clearing storage', context: _context);
        await clearAuth();
        return null;
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final auth = Auth.fromJson(json);

      return auth;
    } catch (e, stack) {
      ErrorLogger.logError(
        'Failed to retrieve auth token, clearing corrupted data',
        e,
        stack,
        _context,
      );
      await clearAuth();
      return null;
    }
  }

  /// Save a new auth token
  ///
  /// Validates the auth object before saving.
  /// Logs errors but does not throw to prevent app crashes.
  static Future<void> setAuth(Auth? auth) async {
    if (auth == null) {
      ErrorLogger.logWarning('Attempted to save null auth, skipping', context: _context);
      return;
    }

    try {
      final jsonString = jsonEncode(auth.toJson());

      // Validate JSON is not empty
      if (jsonString.isEmpty || jsonString == '{}') {
        ErrorLogger.logWarning(
          'Auth object serialized to empty JSON, skipping save',
          context: _context,
        );
        return;
      }

      await _storage.write(key: _storageKey, value: jsonString);
      ErrorLogger.logInfo('Auth token saved successfully', context: _context);
    } catch (e, stack) {
      ErrorLogger.logError('Failed to save auth token', e, stack, _context);
    }
  }

  /// Remove the stored auth token
  ///
  /// Safe to call even if no token exists.
  /// Logs errors but does not throw.
  static Future<void> clearAuth() async {
    try {
      await _storage.delete(key: _storageKey);
      ErrorLogger.logInfo('Auth token cleared', context: _context);
    } catch (e, stack) {
      ErrorLogger.logError('Failed to clear auth token', e, stack, _context);
    }
  }
}
