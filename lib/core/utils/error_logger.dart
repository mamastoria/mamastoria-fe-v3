import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:mama_story_flutter/core/constants/log_level.dart';

/// Centralized error logging utility with severity levels
///
/// Provides consistent error logging across the application with:
/// - Severity levels (info, warning, error, critical)
/// - Stack trace support
/// - Conditional logging based on build mode
/// - Structured log format for easier debugging
class ErrorLogger {
  ErrorLogger._();

  /// Log an error with stack trace
  ///
  /// Use this for caught exceptions that need to be tracked
  /// Example:
  /// ```dart
  /// try {
  ///   await riskyOperation();
  /// } catch (e, stack) {
  ///   ErrorLogger.logError('Failed to perform operation', e, stack);
  /// }
  /// ```
  static void logError(String message, dynamic error, [StackTrace? stackTrace, String? context]) {
    if (kDebugMode) {
      final contextStr = context != null ? '[$context] ' : '';
      developer.log(
        '❌ $contextStr$message\nError: $error',
        name: 'ErrorLogger',
        level: LogLevel.severe,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Log a warning message
  ///
  /// Use this for non-critical issues that should be investigated
  /// Example:
  /// ```dart
  /// if (token.willExpireSoon) {
  ///   ErrorLogger.logWarning('Token expiring soon', context: 'AuthInterceptor');
  /// }
  /// ```
  static void logWarning(String message, {String? context}) {
    if (kDebugMode) {
      final contextStr = context != null ? '[$context] ' : '';
      developer.log('⚠️ $contextStr$message', name: 'ErrorLogger', level: LogLevel.warning);
    }
  }

  /// Log an informational message
  ///
  /// Use this for important state changes or operations
  /// Example:
  /// ```dart
  /// ErrorLogger.logInfo('User logged in successfully', context: 'AuthProvider');
  /// ```
  static void logInfo(String message, {String? context}) {
    if (kDebugMode) {
      final contextStr = context != null ? '[$context] ' : '';
      developer.log('ℹ️ $contextStr$message', name: 'ErrorLogger', level: LogLevel.info);
    }
  }

  /// Log a critical error that requires immediate attention
  ///
  /// Use this for errors that could cause data loss or security issues
  /// Example:
  /// ```dart
  /// ErrorLogger.logCritical('Token storage corrupted', error, stack);
  /// ```
  static void logCritical(
    String message,
    dynamic error, [
    StackTrace? stackTrace,
    String? context,
  ]) {
    // Always log critical errors, even in release mode
    final contextStr = context != null ? '[$context] ' : '';
    developer.log(
      '🔴 CRITICAL: $contextStr$message\nError: $error',
      name: 'ErrorLogger',
      level: LogLevel.shout,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log a network error with request details
  ///
  /// Use this for HTTP/API errors
  /// Example:
  /// ```dart
  /// ErrorLogger.logNetworkError('API call failed', error,
  ///   endpoint: '/api/v1/comics', statusCode: 500);
  /// ```
  static void logNetworkError(
    String message,
    dynamic error, {
    String? endpoint,
    int? statusCode,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      final details = [
        if (endpoint != null) 'Endpoint: $endpoint',
        if (statusCode != null) 'Status: $statusCode',
      ].join(', ');

      developer.log(
        '🌐 Network Error: $message${details.isNotEmpty ? '\n$details' : ''}\nError: $error',
        name: 'ErrorLogger',
        level: LogLevel.severe,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
